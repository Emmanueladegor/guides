defmodule GuidesWeb.ClassroomLive do
  use GuidesWeb, :live_view
  alias Guides.{Learning, AI}

  def mount(_, _, socket) do
    if connected?(socket), do: AI.subscribe(socket.assigns.current_scope)

    {:ok,
     assign(socket,
       data: nil,
       page_title: "Classroom",
       error: nil,
       drafts: %{},
       ai_request: nil,
       ai_enabled: AI.enabled?()
     )}
  end

  def handle_params(%{"path_id" => id, "step_key" => key}, _, socket) do
    case Learning.open_lesson(socket.assigns.current_scope, id, key) do
      {:ok, data} ->
        {:ok, progress} = Learning.progress(socket.assigns.current_scope, id)
        done = Enum.find(progress.steps, &(&1["key"] == key))["done"]
        index = Enum.find_index(data.version.steps, &(&1["key"] == key))
        entries = Learning.lesson_entries(socket.assigns.current_scope, data.lesson.id)
        draft = Map.get(socket.assigns.drafts, data.lesson.id, %{})
        attempt = entries |> Enum.filter(&(&1.kind == "quiz")) |> List.last()

        {:noreply,
         socket
         |> assign(
           data: data,
           completed: done,
           progress: progress,
           lesson_number: index + 1,
           error: nil,
           history_empty: entries == [],
           history_filter: "all",
           page_title: data.step["title"],
           previous: if(index > 0, do: Enum.at(data.version.steps, index - 1)),
           next: Enum.at(data.version.steps, index + 1),
           attempt: attempt,
           quiz_answers: if(attempt, do: attempt.answers, else: %{}),
           quiz_form: to_form(%{}, as: :answers),
           evidence_form: to_form(%{"text" => Map.get(draft, :evidence, "")}, as: :evidence),
           coach_form: to_form(%{"text" => Map.get(draft, :coach, "")}, as: :coach),
           entry_key: Ecto.UUID.generate()
         )
         |> stream(:outline, Enum.map(progress.steps, &Map.put(&1, :id, &1["key"])), reset: true)
         |> stream(:history, entries, reset: true)
         |> prepare_ai_lesson()}

      {:error, reason} ->
        {:noreply, assign(socket, data: nil, error: reason)}
    end
  end

  def handle_event("generate_lesson", _, socket), do: {:noreply, request_lesson(socket)}

  def handle_event("filter_history", %{"filter" => filter}, socket)
      when filter in ["all", "evidence", "question", "activity"] do
    {:noreply, socket |> assign(:history_filter, filter) |> refresh_history()}
  end

  def handle_event("filter_history", _, socket), do: {:noreply, socket}

  def handle_event("draft_evidence", %{"evidence" => %{"text" => text}}, socket),
    do: {:noreply, put_draft(socket, :evidence, text)}

  def handle_event("draft_coach", %{"coach" => %{"text" => text}}, socket),
    do: {:noreply, put_draft(socket, :coach, text)}

  def handle_event("restore_exercise", %{"id" => id}, socket) do
    text = socket.assigns.evidence_form[:text].value || ""

    entry =
      Learning.lesson_entries(socket.assigns.current_scope, socket.assigns.data.lesson.id)
      |> Enum.find(&(&1.id == id and &1.kind == "evidence"))

    cond do
      text != "" ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Save or clear your current draft before restoring earlier work."
         )}

      is_nil(entry) ->
        {:noreply,
         put_flash(socket, :error, "That saved exercise is unavailable in this lesson.")}

      true ->
        {:noreply,
         socket
         |> put_draft(:evidence, entry.text)
         |> push_event("exercise-restored", %{})
         |> put_flash(
           :info,
           "Exercise copied to your draft. Save when you're ready to record a new submission."
         )}
    end
  end

  def handle_event(action, params, socket) when action in ["complete", "reopen"] do
    data = socket.assigns.data
    fun = if action == "complete", do: &Learning.complete_step/4, else: &Learning.reopen_step/4

    case fun.(socket.assigns.current_scope, data.path.id, data.step["key"], %{
           client_id: params["operation_token"],
           expected_version: data.version.number
         }) do
      {:ok, _entry} ->
        {:ok, progress} = Learning.progress(socket.assigns.current_scope, data.path.id)

        {:noreply,
         socket
         |> assign(
           completed: action == "complete",
           entry_key: Ecto.UUID.generate(),
           progress: progress
         )
         |> stream(:outline, Enum.map(progress.steps, &Map.put(&1, :id, &1["key"])), reset: true)
         |> refresh_history()
         |> push_event("learning-completed", %{completed: action == "complete"})}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "The active path changed. Reopen the roadmap before updating progress."
         )}
    end
  end

  def handle_event("edit_quiz", %{"answers" => answers}, socket) do
    {:noreply, assign(socket, quiz_answers: answers, attempt: nil)}
  end

  def handle_event("quiz", params, socket) do
    case Learning.score_quiz(
           socket.assigns.current_scope,
           socket.assigns.data.lesson.id,
           params["answers"] || %{},
           params["operation_token"]
         ) do
      {:ok, entry} ->
        {:noreply,
         socket
         |> assign(attempt: entry, quiz_answers: entry.answers, entry_key: Ecto.UUID.generate())
         |> refresh_history()
         |> push_event("quiz-checked", %{})}

      _ ->
        {:noreply,
         put_flash(socket, :error, "Choose an answer for every question before checking.")}
    end
  end

  def handle_event("evidence", %{"evidence" => %{"text" => text}} = params, socket),
    do: save_text(socket, text, :evidence, params["operation_token"])

  def handle_event("coach", %{"coach" => %{"text" => text}} = params, socket),
    do: save_text(socket, text, :coach, params["operation_token"])

  defp quiz_explanation(text), do: String.replace(text, ~r/^\s*Correct[.!:]\s*/i, "")

  defp quiz_result(nil, _, _, _), do: nil

  defp quiz_result(attempt, key, question_id, option_id) do
    if attempt.answers[question_id] == option_id do
      if key[question_id]["answer"] == option_id, do: "is-correct", else: "is-incorrect"
    end
  end

  defp refresh_history(socket) do
    entries = Learning.lesson_entries(socket.assigns.current_scope, socket.assigns.data.lesson.id)

    filtered =
      Enum.filter(entries, fn entry ->
        case socket.assigns.history_filter do
          "all" -> true
          "activity" -> entry.kind in ["quiz", "completion", "reopened"]
          kind -> entry.kind == kind
        end
      end)

    socket
    |> assign(:history_empty, filtered == [])
    |> stream(:history, filtered, reset: true)
  end

  defp history_empty_message("all"),
    do:
      "Your saved exercises, questions and attempts will appear here. Drafts aren't submissions."

  defp history_empty_message("evidence"),
    do: "No exercises saved yet. Save your code or explanation after practicing."

  defp history_empty_message("question"),
    do: "No questions saved yet. Capture a question for later in your lesson companion."

  defp history_empty_message("activity"),
    do: "No activity yet. Quiz attempts and completion changes will appear here."

  defp put_draft(socket, kind, text) do
    if byte_size(text) > 20_000 do
      put_flash(socket, :error, "Keep your draft within 20,000 bytes.")
    else
      lesson_id = socket.assigns.data.lesson.id
      draft = socket.assigns.drafts |> Map.get(lesson_id, %{}) |> Map.put(kind, text)

      socket
      |> assign(:drafts, Map.put(socket.assigns.drafts, lesson_id, draft))
      |> assign(
        if(kind == :evidence, do: :evidence_form, else: :coach_form),
        to_form(%{"text" => text}, as: kind)
      )
    end
  end

  defp save_text(socket, text, kind, token) do
    fun = if kind == :evidence, do: &Learning.submit_evidence/4, else: &Learning.save_question/4

    case fun.(
           socket.assigns.current_scope,
           socket.assigns.data.lesson.id,
           text,
           token
         ) do
      {:ok, _entry} ->
        {:noreply,
         socket
         |> refresh_history()
         |> assign(entry_key: Ecto.UUID.generate())
         |> put_draft(kind, "")
         |> push_event("reset-saved-form", %{id: "#{kind}-form"})
         |> put_flash(
           :info,
           if(kind == :evidence,
             do: "Exercise saved. AI review is not connected.",
             else: "Question saved. It has not been sent to AI."
           )
         )}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Not saved. Enter some text, up to 20,000 bytes, and try again."
         )}
    end
  end

  def handle_info({:agent_request_updated, id}, socket) do
    if socket.assigns.ai_request && socket.assigns.ai_request.id == id do
      {:ok, request} = AI.get_request(socket.assigns.current_scope, id)
      {:noreply, socket |> assign(ai_request: request) |> apply_ready_lesson()}
    else
      {:noreply, socket}
    end
  end

  defp prepare_ai_lesson(socket) do
    if socket.assigns.data.path.source == "ai" and socket.assigns.ai_enabled and
         connected?(socket) and !socket.assigns.data.lesson.content["ai_generated"] do
      context = Learning.lesson_context(socket.assigns.current_scope, socket.assigns.data)

      case AI.latest(socket.assigns.current_scope, "lesson", context) do
        %{status: "failed"} = request -> assign(socket, ai_request: request)
        _ -> request_lesson(socket)
      end
    else
      assign(socket, ai_request: nil)
    end
  end

  defp request_lesson(socket) do
    if socket.assigns.ai_enabled and !socket.assigns.data.lesson.content["ai_generated"] do
      case AI.generate_cached(
             socket.assigns.current_scope,
             "lesson",
             Learning.lesson_context(socket.assigns.current_scope, socket.assigns.data)
           ) do
        {:ok, request} ->
          socket |> assign(ai_request: request) |> apply_ready_lesson()

        _ ->
          put_flash(
            socket,
            :error,
            "Your guide is busy. Your practice brief is still available; try again shortly."
          )
      end
    else
      socket
    end
  end

  defp apply_ready_lesson(%{assigns: %{ai_request: %{status: "ready"} = request}} = socket) do
    case Learning.apply_ai_lesson(
           socket.assigns.current_scope,
           socket.assigns.data.lesson.id,
           request.id
         ) do
      {:ok, lesson} ->
        assign(socket, data: %{socket.assigns.data | lesson: lesson})

      _ ->
        put_flash(
          socket,
          :error,
          "Your path changed. Open the current lesson before generating again."
        )
    end
  end

  defp apply_ready_lesson(socket), do: socket

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <%= if @data do %>
        <div class="classroom-shell" id="classroom" phx-hook="LearningMotion">
          <aside
            class="lesson-outline workspace-nav"
            id="classroom-navigation"
            phx-hook="WorkspaceNavigation"
            data-lenis-prevent
          >
            <GuidesWeb.LearningComponents.sidebar_toggle />
            <.link navigate={~p"/workspace"} class="back-link"><.icon
              name="hero-arrow-left"
              class="size-4"
            /> Back to conversation</.link>
            <div class="sidebar-goal">
              <span class="sidebar-goal-label">Your goal</span>
              <details :if={String.length(@data.path.title) > 140}>
                <summary>
                  <span class="sidebar-goal-preview">{String.slice(@data.path.title, 0, 140)}…</span><span class="goal-expand">Read full goal</span>
                </summary>
                <p>{@data.path.title}</p>
              </details>
              <p :if={String.length(@data.path.title) <= 140}>{@data.path.title}</p>
            </div><p>
              {if @data.path.source == "preview",
                do: "Sample Elixir classroom",
                else:
                  if(@data.path.source == "ai",
                    do: "Your AI-assisted learning path",
                    else: "Your manual practice path"
                  )}
            </p><div id="classroom-progress" class="classroom-progress">
              <strong>{@progress.completed} of {@progress.total} complete</strong>
              <progress
                value={@progress.completed}
                max={@progress.total}
                aria-label="Path completion"
              />
              <small>Self-reported progress</small>
            </div><ol
              id="lesson-outline"
              phx-update="stream"
            >
              <li :for={{id, step} <- @streams.outline} id={id}>
                <.link
                  patch={~p"/learn/#{@data.path.id}/#{step["key"]}"}
                  aria-current={step["key"] == @data.step["key"] && "step"}
                ><.icon
                  name={if step["done"], do: "hero-check-circle", else: "hero-book-open"}
                  class="size-4"
                /><span>{step["title"]}<em :if={step["done"]} class="outline-status">Completed</em></span><small>{step[
                  "minutes"
                ]} min</small></.link>
              </li>
            </ol><.link navigate={~p"/roadmap/#{@data.path.id}"} class="back-link">View roadmap
            <.icon name="hero-map" class="size-4" /></.link><.link
              navigate={~p"/progress?path_id=#{@data.path.id}"}
              class="back-link"
            >View progress <.icon name="hero-chart-bar" class="size-4" /></.link>
          </aside>
          <article
            class="lesson-content"
            id="lesson-content"
            phx-hook="LessonPosition"
            data-lesson-key={@data.lesson.id}
          >
            <header>
              <div id="lesson-position" class="lesson-position">
                Lesson {@lesson_number} of {length(@data.version.steps)}
              </div>
              <div class="path-meta">
                <span>{if @data.path.source == "preview",
                  do: "Authored sample · AI disconnected",
                  else:
                    if(@data.lesson.content["ai_generated"],
                      do: "AI-generated lesson · check examples as you practice",
                      else: "Saved practice brief"
                    )}</span><span>About {@data.step[
                  "minutes"
                ]} min</span>
              </div><h1 tabindex="-1">{@data.step["title"]}</h1><p class="lesson-objective">
                {@data.step["outcome"]}
              </p>
            </header>
            <div
              :if={@ai_enabled && !@data.lesson.content["ai_generated"]}
              class="journey-path"
              id="lesson-generation"
              role="status"
            >
              <p :if={@ai_request && @ai_request.status in ["queued", "running"]}>
                Your guide is preparing this lesson. You can keep working below; the result will be saved.
              </p>
              <p :if={@ai_request && @ai_request.status == "failed"}>
                {Guides.AI.Failure.message(@ai_request.error_category)} Your practice brief and saved work are safe.
              </p>
              <button
                phx-click="generate_lesson"
                class="learning-button secondary"
                disabled={@ai_request && @ai_request.status in ["queued", "running"]}
              >Generate lesson with AI</button>
            </div>
            <nav class="lesson-jumps" aria-label="In this lesson">
              <a href="#lesson-explanation">Learn</a>
              <a :if={@data.lesson.content["session_activity"]} href="#session-activity">Short activity</a>
              <a href="#lesson-practice">Practice</a>
              <a :if={@data.lesson.content["quiz"] != []} href="#lesson-check">Knowledge check</a>
              <a href="#lesson-completion">Finish</a>
            </nav>
            <section
              :if={(@data.lesson.content["transfers"] || []) != []}
              id="lesson-transfers"
              class="lesson-personalization"
            >
              <h2>What carries over</h2>
              <div :for={transfer <- @data.lesson.content["transfers"]}>
                <h3>{transfer["source_skill"]}</h3>
                <p>{transfer["carries_over"]}</p>
                <p><strong>What to learn next:</strong> {transfer["new_learning"]}</p>
              </div>
            </section>
            <section id="lesson-explanation" tabindex="-1">
              <h2>The idea</h2><p>{@data.lesson.content["explanation"]}</p><pre
                :if={@data.lesson.content["code"] != ""}
                id="lesson-code"
              ><code>{@data.lesson.content["code"]}</code></pre><p>
                {@data.lesson.content["walkthrough"]}
              </p>
            </section>
            <section
              :if={@data.lesson.content["session_activity"]}
              id="session-activity"
              class="lesson-personalization"
              tabindex="-1"
            >
              <h2>
                Your {Enum.sum(
                  Enum.map(@data.lesson.content["session_activity"]["steps"], & &1["minutes"])
                )}-minute activity
              </h2>
              <h3>{@data.lesson.content["session_activity"]["title"]}</h3>
              <ol>
                <li :for={action <- @data.lesson.content["session_activity"]["steps"]}>
                  <strong>{action["minutes"]} min:</strong> {action["instruction"]}
                </li>
              </ol>
              <p>
                <strong>Stop when:</strong> {@data.lesson.content["session_activity"]["done_when"]}
              </p>
              <p>
                <strong>When you return:</strong> {@data.lesson.content["session_activity"]["resume"]}
              </p>
              <p class="fine-print">
                A practice timebox, not the whole lesson. Save your result and next action below. If you miss a day, resume from your saved work. This saved activity keeps its original timing if you change your pace.
              </p>
              <a href="#evidence-form" class="learning-button secondary">Save your activity notes</a>
            </section>
            <section id="lesson-practice" tabindex="-1">
              <h2>Make it your own</h2><p>{@data.lesson.content["exercise"]}</p><p class="fine-print">
                Work in your own environment. Gu!des stores your work but does not execute code.
              </p><.form
                for={@evidence_form}
                id="evidence-form"
                phx-submit="evidence"
                phx-change="draft_evidence"
                phx-hook="SavedForm"
              >
                <input type="hidden" name="operation_token" value={@entry_key} />
                <.input
                  field={@evidence_form[:text]}
                  type="textarea"
                  label="Your code or explanation"
                  maxlength="20000"
                  required
                /><div class="form-actions">
                  <span>Draft kept while this classroom stays open. Save before leaving or refreshing.</span><button
                    class="learning-button"
                    phx-disable-with="Saving…"
                  >Save exercise</button>
                </div>
              </.form>
            </section>
            <section :if={@data.lesson.content["quiz"] != []} id="lesson-check" tabindex="-1">
              <h2>Check your understanding</h2><.form
                for={@quiz_form}
                id="quiz-form"
                phx-submit="quiz"
                phx-change="edit_quiz"
              >
                <input type="hidden" name="operation_token" value={@entry_key} />
                <fieldset :for={question <- @data.lesson.content["quiz"]}>
                  <legend>{question["question"]}</legend><label
                    :for={option <- question["options"]}
                    class={[
                      "quiz-option",
                      quiz_result(@attempt, @data.lesson.quiz_key, question["id"], option["id"])
                    ]}
                  >
                    <input
                      type="radio"
                      name={"answers[#{question["id"]}]"}
                      value={option["id"]}
                      checked={@quiz_answers[question["id"]] == option["id"]}
                      required
                    /><span>{option["label"]}</span>
                    <span
                      :if={quiz_result(@attempt, @data.lesson.quiz_key, question["id"], option["id"])}
                      class="quiz-verdict"
                    >
                      <.icon
                        name={
                          if quiz_result(
                               @attempt,
                               @data.lesson.quiz_key,
                               question["id"],
                               option["id"]
                             ) == "is-correct", do: "hero-check-circle", else: "hero-x-circle"
                        }
                        class="size-6"
                      />
                      {if quiz_result(@attempt, @data.lesson.quiz_key, question["id"], option["id"]) ==
                            "is-correct", do: "Correct", else: "Incorrect"}
                    </span>
                  </label>
                  <p :if={@attempt} class="quiz-explanation">
                    {quiz_explanation(@data.lesson.quiz_key[question["id"]]["explanation"])}
                  </p>
                </fieldset><button class="learning-button secondary" phx-disable-with="Checking…">Check answer</button>
              </.form><div :if={@attempt} id="quiz-feedback" class="quiz-feedback" role="status">
                <strong>{@attempt.score} / {@attempt.total} correct · attempt saved</strong><p class="fine-print">
                  A quiz score does not complete this step automatically. Choose another answer to save a new attempt.
                </p>
              </div>
            </section>
            <section class="lesson-completion" id="lesson-completion" tabindex="-1">
              <h2>Before you move on</h2><p>{@data.step["criteria"]}</p><p class="fine-print">
                Mark completion only when you have worked through the criteria. This is your own assessment, not AI-reviewed mastery.
              </p>
              <div :if={@completed} id="completion-status" role="status" class="completion-saved">
                <.icon name="hero-check-circle" class="size-5" /> Self-reported completion saved
              </div>
              <button
                :if={!@completed}
                id="complete-step"
                phx-click="complete"
                phx-value-operation_token={@entry_key}
                phx-disable-with="Saving…"
                class="learning-button"
              >Mark complete · self-reported</button>
              <button
                :if={@completed}
                id="reopen-step"
                phx-click="reopen"
                phx-value-operation_token={@entry_key}
                class="learning-button secondary"
              >Reopen this step</button>
            </section>
            <footer class="lesson-footer">
              <p :if={!@next} id="path-end-note" class="path-end-note">
                {if length(@progress.steps) == 1,
                  do: "This path has one focused lesson.",
                  else: "This is the last lesson in your current path."} Review the completion criteria, then check your progress. You can revisit any lesson from the outline.
              </p>
              <a :if={!@next && !@completed} href="#lesson-completion" class="learning-button">Review completion
              <.icon name="hero-arrow-up" class="size-4" /></a>
              <.link
                :if={@previous}
                patch={~p"/learn/#{@data.path.id}/#{@previous["key"]}"}
                class="learning-button secondary"
              ><.icon name="hero-arrow-left" class="size-4" /> Previous lesson</.link><.link
                :if={@next}
                patch={~p"/learn/#{@data.path.id}/#{@next["key"]}"}
                class="learning-button"
              >Next lesson <.icon name="hero-arrow-right" class="size-4" /></.link><.link
                :if={!@next}
                navigate={~p"/progress?path_id=#{@data.path.id}"}
                class={["learning-button", !@completed && "secondary"]}
              >View progress</.link>
            </footer>
          </article>
          <aside class="lesson-coach">
            <GuidesWeb.PathVisuals.route
              id="classroom-route"
              steps={@progress.steps}
              current={@data.step["key"]}
            />
            <h2>Your lesson companion</h2><p id="coach-status">
              Live tutoring is not connected yet. Save a question here for later; nothing is sent or answered automatically.
            </p><.form
              for={@coach_form}
              id="coach-form"
              phx-submit="coach"
              phx-change="draft_coach"
              phx-hook="SavedForm"
            >
              <input type="hidden" name="operation_token" value={@entry_key} />
              <.input
                field={@coach_form[:text]}
                type="textarea"
                label="Question about this lesson"
                required
                maxlength="20000"
              /><button class="learning-button secondary" phx-disable-with="Saving…">Save question</button>
            </.form><details class="lesson-resources" open>
              <summary>Lesson resources</summary>
              <GuidesWeb.PathVisuals.video topic={@data.step["title"]} />
            </details><h3>Your saved work</h3>
            <div class="history-filters" role="group" aria-label="Filter saved work">
              <button
                :for={
                  {value, label} <- [
                    {"all", "All"},
                    {"evidence", "Exercises"},
                    {"question", "Questions"},
                    {"activity", "Activity"}
                  ]
                }
                id={"history-filter-#{value}"}
                type="button"
                phx-click="filter_history"
                phx-value-filter={value}
                aria-pressed={to_string(@history_filter == value)}
              >{label}</button>
            </div><p
              :if={@history_empty}
              id="history-empty"
              class="history-empty"
            >
              {history_empty_message(@history_filter)}
            </p><div id="lesson-history" phx-update="stream">
              <div :for={{id, entry} <- @streams.history} id={id} class="history-entry">
                <strong>{entry_label(entry.kind)}</strong><details
                  :if={entry.text}
                  class="saved-work-detail"
                >
                  <summary>Read saved work</summary><pre>{entry.text}</pre>
                </details>
                <button
                  :if={entry.kind == "evidence"}
                  type="button"
                  phx-click="restore_exercise"
                  phx-value-id={entry.id}
                  class="restore-exercise"
                >Use as a new draft <.icon name="hero-arrow-up-left" class="size-4" /></button><p :if={
                  entry.kind == "quiz"
                }>
                  {entry.score} / {entry.total} correct
                </p><time>{Calendar.strftime(entry.inserted_at, "%d %b · %H:%M UTC")}</time>
              </div>
            </div>
          </aside>
        </div>
      <% else %>
        <div class="learning-empty" id="lesson-unavailable">
          <h1>Lesson unavailable</h1><p>
            {if @error == :not_accepted,
              do: "Review and accept your path before opening the classroom.",
              else: "This lesson isn't available in your account. Your saved work is unchanged."}
          </p><.link navigate={~p"/roadmap"} class="learning-button">Back to your path</.link>
        </div>
      <% end %>
    </Layouts.app>
    """
  end

  defp entry_label("evidence"), do: "Saved exercise · not reviewed"
  defp entry_label("question"), do: "Saved question · not sent to AI"
  defp entry_label("quiz"), do: "Quiz attempt"
  defp entry_label("reopened"), do: "Step reopened · history retained"
  defp entry_label("completion"), do: "Completed · self-reported"
end
