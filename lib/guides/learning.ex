defmodule Guides.Learning do
  @moduledoc "Owned, versioned learning paths. Preview content is explicitly authored, never AI output."
  import Ecto.Query
  alias Guides.{Repo, Accounts.Scope}
  alias Guides.Learning.{Path, PathVersion, Lesson, Entry, PreviewContent}

  def list_paths(%Scope{user: user}),
    do: Repo.all(from p in Path, where: p.user_id == ^user.id, order_by: [desc: p.inserted_at])

  def has_accepted_path?(nil), do: false

  def has_accepted_path?(%Scope{user: user}) do
    Repo.exists?(
      from p in Path,
        where: p.user_id == ^user.id and p.selected and not is_nil(p.active_version)
    )
  end

  def current_path(%Scope{user: user}) do
    Repo.one(
      from p in Path,
        where: p.user_id == ^user.id,
        order_by: [desc: p.selected, desc: p.inserted_at, desc: p.id],
        limit: 1
    )
  end

  def create_preview(%Scope{user: user}) do
    Repo.transaction(fn ->
      lock_user(user.id)

      Repo.one(from p in Path, where: p.user_id == ^user.id and p.source == "preview", limit: 1) ||
        create_preview_path(user.id)
    end)
  end

  defp create_preview_path(user_id) do
    path =
      Repo.insert!(%Path{
        user_id: user_id,
        title: "Your first steps in Elixir",
        goal: "Write and test a small Elixir function using pattern matching and pipelines.",
        source: "preview"
      })

    Repo.insert!(%PathVersion{path_id: path.id, number: 1, steps: preview_steps()})
    path
  end

  def get_path(%Scope{user: user}, id) do
    with {:ok, id} <- Ecto.UUID.cast(id),
         %Path{} = path <- Repo.get_by(Path, id: id, user_id: user.id),
         %PathVersion{} = version <-
           Repo.one(
             from v in PathVersion, where: v.path_id == ^id, order_by: [desc: v.number], limit: 1
           ) do
      {:ok, %{path: path, version: version}}
    else
      _ -> {:error, :not_found}
    end
  end

  def accept_path(%Scope{user: user} = scope, path_id, version_id, expected_revision) do
    Repo.transaction(fn ->
      lock_user(user.id)

      case get_path(scope, path_id) do
        {:ok, %{path: path, version: version}} ->
          if path.revision != expected_revision or version.id != version_id,
            do: Repo.rollback(:stale)

          if validate_steps(version.steps) != :ok, do: Repo.rollback(:invalid_steps)

          Repo.update_all(
            from(p in Path, where: p.user_id == ^user.id and p.selected and p.id != ^path.id),
            set: [selected: false]
          )

          path
          |> Ecto.Changeset.change(
            selected: true,
            active_version: version.number,
            revision: path.revision + 1
          )
          |> Repo.update!()

        _ ->
          Repo.rollback(:not_found)
      end
    end)
  end

  def active_path(scope, path_id) do
    with {:ok, %{path: path}} <- get_path(scope, path_id),
         number when is_integer(number) <- path.active_version,
         %PathVersion{} = version <- Repo.get_by(PathVersion, path_id: path.id, number: number) do
      {:ok, %{path: path, version: version}}
    else
      nil -> {:error, :not_accepted}
      error -> error
    end
  end

  def fingerprint(step),
    do:
      :crypto.hash(
        :sha256,
        :erlang.term_to_binary({step["key"], step["outcome"], step["criteria"]})
      )
      |> Base.encode16(case: :lower)

  def open_lesson(%Scope{user: user} = scope, path_id, step_key) do
    Repo.transaction(fn ->
      lock_user(user.id)

      with {:ok, %{path: path, version: version}} <- active_path(scope, path_id),
           step when not is_nil(step) <- Enum.find(version.steps, &(&1["key"] == step_key)) do
        hash = fingerprint(step)

        lesson =
          Repo.get_by(Lesson, path_id: path.id, step_key: step_key, fingerprint: hash) ||
            case lesson_content(path, step, step_key) do
              {content, key} ->
                Repo.insert!(%Lesson{
                  user_id: user.id,
                  path_id: path.id,
                  step_key: step_key,
                  fingerprint: hash,
                  content: content,
                  quiz_key: key
                })

              _ ->
                Repo.rollback(:generation_unavailable)
            end

        Repo.update!(Ecto.Changeset.change(path, last_step_key: step_key))
        %{path: path, version: version, step: step, lesson: lesson}
      else
        {:error, reason} -> Repo.rollback(reason)
        _ -> Repo.rollback(:not_found)
      end
    end)
  end

  defp lesson_content(%{source: "preview"}, _, key), do: PreviewContent.lesson(key)

  defp lesson_content(%{source: source}, step, _) when source in ["manual", "ai"] do
    {%{
       "explanation" =>
         "This is your saved practice brief. You can work from these criteria while an AI lesson is unavailable. Use your own resources and save your evidence.",
       "code" => "",
       "walkthrough" => step["why"],
       "exercise" => step["criteria"],
       "quiz" => []
     }, %{}}
  end

  defp lesson_content(_, _, _), do: nil

  def lesson_context(scope, data) do
    profile = Guides.Profiles.get(scope)
    preference = Guides.StudyPreferences.get(scope)

    %{
      "text" =>
        Jason.encode!(%{
          lesson_id: data.lesson.id,
          fingerprint: data.lesson.fingerprint,
          goal: data.path.goal,
          session_minutes: if(preference, do: preference.session_minutes, else: 20),
          step: data.step,
          skills: if(profile, do: profile.skills, else: []),
          experience: if(profile, do: profile.experience, else: "")
        })
    }
  end

  def apply_ai_lesson(%Scope{user: user} = scope, lesson_id, request_id) do
    Repo.transaction(fn ->
      lock_user(user.id)

      with {:ok, lesson} <- owned_lesson(scope, lesson_id),
           {:ok, %{status: "ready", operation: "lesson"} = request} <-
             Guides.AI.get_request(scope, request_id),
           {:ok, context} <- Jason.decode(request.context["text"]),
           true <-
             context["lesson_id"] == lesson.id and context["fingerprint"] == lesson.fingerprint,
           {:ok, %{version: version}} <- active_path(scope, lesson.path_id),
           step when not is_nil(step) <- Enum.find(version.steps, &(&1["key"] == lesson.step_key)),
           true <- fingerprint(step) == lesson.fingerprint do
        if lesson.content["ai_generated"] do
          lesson
        else
          quiz = request.result["quiz"]
          key = Map.new(quiz, &{&1["id"], Map.take(&1, ["answer", "explanation"])})

          content =
            request.result
            |> Map.put("quiz", Enum.map(quiz, &Map.take(&1, ["id", "question", "options"])))
            |> Map.put("ai_generated", true)

          Repo.update!(Ecto.Changeset.change(lesson, content: content, quiz_key: key))
        end
      else
        _ -> Repo.rollback(:stale_or_unavailable)
      end
    end)
  end

  defp owned_lesson(%Scope{user: user}, lesson_id) do
    with {:ok, id} <- Ecto.UUID.cast(lesson_id),
         %Lesson{} = lesson <- Repo.get_by(Lesson, id: id, user_id: user.id) do
      {:ok, lesson}
    else
      _ -> {:error, :not_found}
    end
  end

  def lesson_entries(scope, lesson_id) do
    case owned_lesson(scope, lesson_id) do
      {:ok, lesson} ->
        Repo.all(
          from e in Entry,
            where: e.lesson_id == ^lesson.id and e.user_id == ^scope.user.id,
            order_by: [asc: e.inserted_at, asc: e.id]
        )

      _ ->
        []
    end
  end

  def score_quiz(scope, lesson_id, answers, client_id) do
    with {:ok, lesson} <- owned_lesson(scope, lesson_id),
         true <-
           is_map(answers) and map_size(answers) == length(lesson.content["quiz"]) and
             Enum.all?(lesson.content["quiz"], fn q ->
               Enum.any?(q["options"], &(&1["id"] == answers[q["id"]]))
             end) do
      score = Enum.count(lesson.quiz_key, fn {id, key} -> answers[id] == key["answer"] end)

      save_entry(
        scope,
        lesson,
        %{kind: "quiz", answers: answers, score: score, total: map_size(lesson.quiz_key)},
        client_id
      )
    else
      false -> {:error, :invalid_answers}
      error -> error
    end
  end

  def submit_evidence(scope, lesson_id, text, client_id),
    do: save_text(scope, lesson_id, text, client_id, "evidence")

  def save_question(scope, lesson_id, text, client_id),
    do: save_text(scope, lesson_id, text, client_id, "question")

  defp save_text(scope, lesson_id, text, client_id, kind) do
    with {:ok, lesson} <- owned_lesson(scope, lesson_id),
         true <- is_binary(text) and String.trim(text) != "" and byte_size(text) <= 20000 do
      save_entry(scope, lesson, %{kind: kind, text: String.trim(text)}, client_id)
    else
      false -> {:error, :invalid_text}
      error -> error
    end
  end

  defp save_entry(%Scope{user: user}, lesson, attrs, client_id)
       when is_binary(client_id) and byte_size(client_id) in 1..100 do
    Repo.transaction(fn ->
      lock_user(user.id)

      Repo.get_by(Entry,
        user_id: user.id,
        lesson_id: lesson.id,
        kind: attrs.kind,
        client_id: client_id
      ) ||
        Repo.insert!(
          struct(
            Entry,
            Map.merge(attrs, %{
              user_id: user.id,
              path_id: lesson.path_id,
              lesson_id: lesson.id,
              client_id: client_id
            })
          )
        )
    end)
  end

  defp save_entry(_, _, _, _), do: {:error, :invalid_key}

  def draft_revision(%Scope{user: user} = scope, path_id, steps, expected_revision) do
    Repo.transaction(fn ->
      lock_user(user.id)

      with {:ok, %{path: path, version: latest}} <- get_path(scope, path_id),
           true <- path.revision == expected_revision,
           :ok <- validate_steps(steps) do
        version =
          Repo.insert!(%PathVersion{path_id: path.id, number: latest.number + 1, steps: steps})

        Repo.update!(Ecto.Changeset.change(path, revision: path.revision + 1))
        version
      else
        false -> Repo.rollback(:stale)
        {:error, reason} -> Repo.rollback(reason)
      end
    end)
  end

  def complete_step(scope, path_id, key, attrs),
    do: record_completion(scope, path_id, key, attrs, "completion")

  def reopen_step(scope, path_id, key, attrs),
    do: record_completion(scope, path_id, key, attrs, "reopened")

  defp record_completion(%Scope{user: user} = scope, path_id, key, attrs, kind) do
    Repo.transaction(fn ->
      lock_user(user.id)

      with {:ok, data} <- active_path(scope, path_id),
           true <- data.path.active_version == attrs[:expected_version],
           {:ok, %{lesson: lesson}} <- open_lesson(scope, path_id, key),
           {:ok, entry} <-
             save_entry(
               scope,
               lesson,
               %{kind: kind, text: "Self-reported; not an AI assessment."},
               attrs[:client_id]
             ) do
        entry
      else
        false -> Repo.rollback(:stale)
        {:error, reason} -> Repo.rollback(reason)
      end
    end)
  end

  def progress(scope, path_id) do
    with {:ok, %{path: path, version: version}} <- active_path(scope, path_id) do
      history =
        Repo.all(
          from e in Entry,
            join: l in Lesson,
            on: e.lesson_id == l.id,
            where: e.path_id == ^path.id and e.user_id == ^scope.user.id,
            order_by: [asc: e.inserted_at, asc: e.id],
            select: %{
              id: e.id,
              kind: e.kind,
              text: e.text,
              score: e.score,
              total: e.total,
              inserted_at: e.inserted_at,
              step_key: l.step_key,
              fingerprint: l.fingerprint
            }
        )

      titles =
        Repo.all(from v in PathVersion, where: v.path_id == ^path.id, order_by: v.number)
        |> Enum.flat_map(& &1.steps)
        |> Map.new(fn step -> {{step["key"], fingerprint(step)}, step["title"]} end)

      history =
        Enum.map(history, fn entry ->
          Map.put(
            entry,
            :step_title,
            Map.get(titles, {entry.step_key, entry.fingerprint}, "Earlier lesson")
          )
        end)

      states =
        history
        |> Enum.filter(&(&1.kind in ["completion", "reopened"]))
        |> Enum.reduce(%{}, fn e, acc -> Map.put(acc, {e.step_key, e.fingerprint}, e.kind) end)

      steps =
        Enum.map(version.steps, fn s ->
          Map.put(s, "done", states[{s["key"], fingerprint(s)}] == "completion")
        end)

      next = Enum.find(steps, &(not &1["done"]))
      current = Enum.find(steps, &(&1["key"] == path.last_step_key and not &1["done"])) || next
      valid = MapSet.new(steps, &{&1["key"], fingerprint(&1)})

      archived =
        Enum.count(states, fn {identity, state} ->
          state == "completion" and not MapSet.member?(valid, identity)
        end)

      {:ok,
       %{
         path: path,
         version: version,
         steps: steps,
         completed: Enum.count(steps, & &1["done"]),
         total: length(steps),
         next: next,
         current: current,
         remaining_minutes: steps |> Enum.reject(& &1["done"]) |> total_minutes(),
         archived_completions: archived,
         history: Enum.reverse(history)
       }}
    end
  end

  @doc "Portable account-scoped summary, without raw saved answers or account identifiers."
  def progress_report(scope, path_id) do
    with {:ok, summary} <- progress(scope, path_id) do
      {:ok, Guides.Learning.ProgressReport.render(summary)}
    end
  end

  def total_minutes(steps), do: Enum.sum(Enum.map(steps, & &1["minutes"]))

  def validate_steps(steps) when is_list(steps) and length(steps) in 1..40 do
    result =
      Enum.reduce_while(steps, MapSet.new(), fn step, seen ->
        if valid_step?(step, seen),
          do: {:cont, MapSet.put(seen, step["key"])},
          else: {:halt, :invalid}
      end)

    if result == :invalid, do: {:error, :invalid_steps}, else: :ok
  end

  def validate_steps(_), do: {:error, :invalid_steps}

  defp valid_step?(s, seen) when is_map(s) do
    key = s["key"]

    is_binary(key) and Regex.match?(~r/\A[a-z0-9-]{1,80}\z/, key) and
      not MapSet.member?(seen, key) and
      Enum.all?(
        ["title", "outcome", "why", "criteria"],
        &(is_binary(s[&1]) and String.trim(s[&1]) != "" and String.length(s[&1]) <= 3000)
      ) and
      is_integer(s["minutes"]) and s["minutes"] in 1..600 and is_list(s["requires"]) and
      Enum.all?(s["requires"], &MapSet.member?(seen, &1))
  end

  defp valid_step?(_, _), do: false

  defp lock_user(id),
    do: Repo.one!(from u in Guides.Accounts.User, where: u.id == ^id, lock: "FOR UPDATE")

  def preview_steps do
    [
      %{
        "key" => "values-and-functions",
        "title" => "Think in values and functions",
        "minutes" => 20,
        "requires" => [],
        "outcome" => "Write a pure function that transforms a value.",
        "why" =>
          "A small function gives you a concrete starting point for functional programming.",
        "criteria" =>
          "Write a function that doubles a number and explain why its input is unchanged."
      },
      %{
        "key" => "pattern-matching",
        "title" => "Let the shape guide the code",
        "minutes" => 25,
        "requires" => ["values-and-functions"],
        "outcome" => "Handle success and error tuples with pattern matching.",
        "why" =>
          "Pattern matching makes different outcomes explicit without hidden control flow.",
        "criteria" =>
          "Handle both {:ok, value} and {:error, reason} and explain what each clause returns."
      },
      %{
        "key" => "pipelines-and-tests",
        "title" => "Connect the pieces, prove the result",
        "minutes" => 25,
        "requires" => ["pattern-matching"],
        "outcome" => "Compose a small pipeline and check it with ExUnit.",
        "why" => "Tests make your progress observable and protect the behavior you intended.",
        "criteria" =>
          "Build a pipeline that transforms a list and write an assertion for its output."
      }
    ]
  end
end
