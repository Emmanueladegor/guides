defmodule GuidesWeb.JourneyLive do
  use GuidesWeb, :live_view
  alias Guides.{Journey, Learning, AI}

  @defaults %{
    "detail" => "",
    "source_text" => "",
    "review_skills" => "",
    "skills" => "",
    "experience" => "",
    "level" => "unknown",
    "kind" => "stack",
    "goal" => "",
    "targets" => "",
    "minutes" => "20",
    "days" => "3"
  }

  def mount(_, _, socket) do
    if connected?(socket), do: AI.subscribe(socket.assigns.current_scope)
    draft = Journey.get(socket.assigns.current_scope)
    data = Map.merge(@defaults, if(draft, do: draft.data, else: %{}))

    {:ok,
     socket
     |> assign(
       page_title: "Find your learning path",
       stage: if(draft, do: draft.stage, else: 0),
       version: Journey.version(draft),
       data: data,
       error: nil,
       conflict: false,
       saved: not is_nil(draft),
       closed: false,
       path: nil,
       skill_comparison: [],
       ai_enabled: AI.enabled?(),
       ai_request: nil
     )
     |> put_form()
     |> restore_ai()
     |> load_path(draft && draft.path_id)}
  end

  def handle_event(
        "import_cv",
        %{"text" => text},
        %{assigns: %{stage: 0, ai_enabled: true}} = socket
      )
      when is_binary(text) and byte_size(text) <= 100_000 do
    clean = Guides.AI.SkillInput.redact(text)

    if byte_size(clean) <= 100_000 and String.trim(clean) != "" do
      {:noreply, saved} =
        persist(socket, %{"source_text" => clean, "review_skills" => "", "detail" => ""}, 0)

      {:noreply, result} =
        if saved.assigns.error,
          do: {:noreply, saved},
          else: handle_event("generate_ai", %{"operation" => "discover_skills"}, saved)

      {:reply, %{error: result.assigns.error}, result}
    else
      error = "Choose a readable CV with up to 100 KB of extracted text, or paste your skills."
      {:reply, %{error: error}, assign(socket, error: error)}
    end
  end

  def handle_event("import_cv", _, socket) do
    error = "Choose a readable CV while on the skills step, with up to 100 KB of extracted text."
    {:reply, %{error: error}, assign(socket, error: error)}
  end

  def handle_event("remove_skill", %{"name" => name}, %{assigns: %{stage: 0}} = socket) do
    names = review_names(socket) |> Enum.reject(&(&1 == name))
    persist(socket, %{"review_skills" => Enum.join(names, ", ")}, 0)
  end

  def handle_event("add_skill", %{"skill" => name}, %{assigns: %{stage: 0}} = socket) do
    names =
      Journey.skills(Enum.join(review_names(socket) ++ [String.trim(name)], ", "))
      |> Enum.map(& &1["name"])

    if valid_names?(names) do
      {:noreply, saved} = persist(socket, %{"review_skills" => Enum.join(names, ", ")}, 0)

      {:noreply,
       if(saved.assigns.error,
         do: saved,
         else: push_event(saved, "reset-saved-form", %{id: "add-skill"})
       )}
    else
      {:noreply,
       assign(socket,
         error: "Add up to 20 skill names, each under 120 characters. Leave contact details out."
       )}
    end
  end

  def handle_event("confirm_skills", _, %{assigns: %{stage: 0}} = socket) do
    names = review_names(socket)

    if names != [] and valid_names?(names) do
      {:noreply, saved} =
        persist(
          socket,
          %{"skills" => Enum.join(names, ", "), "source_text" => "", "detail" => ""},
          1
        )

      {:noreply, assign(saved, ai_request: nil)}
    else
      {:noreply,
       assign(socket, error: "Add at least one skill, or go back and choose ‘Just starting’.")}
    end
  end

  def handle_event("edit_skill_input", _, socket),
    do: persist(assign(socket, ai_request: nil), %{"detail" => "", "source_text" => ""}, 0)

  def handle_event("start_beginner", _, %{assigns: %{stage: 0}} = socket),
    do:
      persist(
        assign(socket, ai_request: nil),
        %{
          "skills" => "Just starting",
          "source_text" => "",
          "review_skills" => "",
          "level" => "beginner",
          "detail" => "experience"
        },
        1
      )

  def handle_event("review_manual", _, %{assigns: %{stage: 0}} = socket) do
    names = Journey.skills(socket.assigns.data["skills"]) |> Enum.map(& &1["name"])

    if valid_names?(names),
      do:
        persist(
          assign(socket, ai_request: nil),
          %{"review_skills" => Enum.join(names, ", "), "detail" => "review"},
          0
        ),
      else:
        {:noreply,
         assign(socket,
           error: "Use short skill names separated by commas, or ask AI to read your experience."
         )}
  end

  def handle_event("generate_ai", %{"operation" => operation}, socket)
      when operation in ["discover_skills", "plan_path"] do
    allowed =
      (operation == "discover_skills" and socket.assigns.stage == 0) or
        (operation == "plan_path" and socket.assigns.stage in [3, 6])

    if socket.assigns.ai_enabled and allowed do
      context = Journey.ai_context(socket.assigns.data, operation)

      case AI.generate_cached(socket.assigns.current_scope, operation, context) do
        {:ok, request} ->
          {:noreply, assign(socket, ai_request: request, error: nil) |> prepare_review()}

        _ ->
          {:noreply,
           assign(socket, error: "Your guide is already working. Wait, or continue manually.")}
      end
    else
      {:noreply,
       assign(socket, error: "AI is unavailable. Your answers are saved; continue manually.")}
    end
  end

  def handle_event("use_ai", _, %{assigns: %{stage: 0, data: %{"detail" => "review"}}} = socket),
    do: handle_event("confirm_skills", %{}, socket)

  def handle_event("use_ai", _, socket) do
    case socket.assigns.ai_request &&
           Journey.apply_ai(
             socket.assigns.current_scope,
             socket.assigns.ai_request.id,
             socket.assigns.version
           ) do
      {:ok, draft} ->
        updated =
          socket
          |> assign(
            data: draft.data,
            version: draft.version,
            stage: draft.stage,
            saved: true,
            ai_request: nil,
            error: nil
          )
          |> put_form()

        if draft.stage == 3, do: persist(updated, %{}, 4), else: {:noreply, updated}

      _ ->
        {:noreply,
         assign(socket,
           error:
             "Your answers changed or need clarification. Review the suggestions and request an updated proposal."
         )}
    end
  end

  def handle_event("choose", %{"field" => field, "choice" => value}, socket) do
    allowed =
      case {socket.assigns.stage, field} do
        {1, "level"} -> value in ~w(unknown beginner intermediate advanced)
        {2, "kind"} -> value in ~w(role project stack)
        {4, "minutes"} -> value in ~w(10 20 30 60)
        {5, "days"} -> value in ~w(2 3 5 7)
        _ -> false
      end

    if allowed do
      detail =
        case field do
          "level" -> "experience"
          "kind" -> "goal"
          _ -> ""
        end

      stage =
        if field in ~w(minutes days), do: socket.assigns.stage + 1, else: socket.assigns.stage

      persist(socket, %{field => value, "detail" => detail}, stage)
    else
      {:noreply, socket}
    end
  end

  def handle_event("save", %{"journey" => values}, socket) do
    values =
      if Map.has_key?(values, "goal") and values["goal"] != socket.assigns.data["goal"],
        do: Map.put(values, "targets", ""),
        else: values

    persist(socket, values, socket.assigns.stage)
  end

  def handle_event(
        "next",
        %{"journey" => values},
        %{assigns: %{stage: 0, ai_enabled: true}} = socket
      ) do
    text = String.trim(values["skills"] || socket.assigns.data["skills"])

    if text == "" do
      {:noreply,
       assign(socket, error: "Tell me about your current skills or upload your CV first.")}
    else
      {:noreply, saved} =
        persist(socket, Map.merge(values, %{"source_text" => "", "detail" => ""}), 0)

      if saved.assigns.saved and is_nil(saved.assigns.error) do
        handle_event("generate_ai", %{"operation" => "discover_skills"}, saved)
      else
        {:noreply, saved}
      end
    end
  end

  def handle_event("manual", _, socket) do
    case Journey.validate_stage(socket.assigns.data, socket.assigns.stage) do
      :ok -> persist(socket, %{"detail" => ""}, min(socket.assigns.stage + 1, 6))
      {:error, message} -> {:noreply, assign(socket, error: message)}
    end
  end

  def handle_event("next", %{"journey" => values}, socket) do
    values =
      if socket.assigns.stage == 2 and values["goal"] != socket.assigns.data["goal"],
        do: Map.put(values, "targets", ""),
        else: values

    data = Map.merge(socket.assigns.data, values)

    case Journey.validate_stage(data, socket.assigns.stage) do
      :ok ->
        {:noreply, saved} =
          persist(socket, Map.put(values, "detail", ""), min(socket.assigns.stage + 1, 6))

        if socket.assigns.stage == 2 and saved.assigns.ai_enabled and is_nil(saved.assigns.error),
          do: handle_event("generate_ai", %{"operation" => "plan_path"}, saved),
          else: {:noreply, saved}

      {:error, message} ->
        {:noreply, socket |> assign(data: data, error: message) |> put_form()}
    end
  end

  def handle_event("back", _, %{assigns: %{stage: stage, data: %{"detail" => detail}}} = socket)
      when stage in [1, 2] and detail != "",
      do: persist(socket, %{"detail" => ""}, stage)

  def handle_event("back", _, %{assigns: %{stage: 1}} = socket), do: reopen_skills(socket)

  def handle_event("back", _, socket),
    do:
      persist(
        assign(socket, ai_request: nil),
        %{"detail" => ""},
        max(0, socket.assigns.stage - 1)
      )

  def handle_event("edit", %{"stage" => "0"}, socket), do: reopen_skills(socket)

  def handle_event("edit", %{"stage" => stage}, socket) when stage in ~w(0 1 2 3 4 5),
    do: persist(socket, %{"detail" => ""}, String.to_integer(stage))

  def handle_event("close", _, socket), do: {:noreply, assign(socket, closed: true)}
  def handle_event("open", _, socket), do: {:noreply, assign(socket, closed: false)}
  def handle_event("reload", _, socket), do: {:noreply, push_navigate(socket, to: ~p"/start")}

  def handle_event(event, _, socket) when event in ["plan", "replace_settings"] do
    case Journey.plan(
           socket.assigns.current_scope,
           socket.assigns.version,
           event == "replace_settings" and socket.assigns.conflict
         ) do
      {:ok, %{path: path, draft: draft}} ->
        {:noreply,
         socket
         |> assign(
           stage: 7,
           version: draft.version,
           data: draft.data,
           error: nil,
           conflict: false,
           saved: true
         )
         |> load_path(path.id)}

      {:error, :profile_changed} ->
        {:noreply,
         assign(socket,
           conflict: true,
           error:
             "Your profile, goal or study pace changed since this setup began. Review your answers before replacing the newer settings."
         )}

      {:error, :no_gaps} ->
        {:noreply,
         assign(socket,
           error:
             "Your selected skills already cover this target level. Edit the target skills or review your familiarity to choose a useful next challenge."
         )}

      {:error, :stale} ->
        {:noreply,
         assign(socket,
           error: "Your setup changed in another tab. Reload the saved version before continuing."
         )}

      {:error, message} ->
        {:noreply,
         assign(socket,
           error:
             if(is_binary(message),
               do: message,
               else:
                 "Check your skills and goal before continuing. Keep each skill under 120 characters."
             )
         )}
    end
  end

  def handle_event("accept", _, socket) do
    %{path: path, version: version} = socket.assigns.path

    case Learning.accept_path(socket.assigns.current_scope, path.id, version.id, path.revision) do
      {:ok, _} ->
        {:noreply, push_navigate(socket, to: ~p"/learn/#{path.id}/#{hd(version.steps)["key"]}")}

      _ ->
        {:noreply,
         assign(socket, error: "This path changed. Reload and review the latest version.")}
    end
  end

  def handle_info({:agent_request_updated, id}, socket) do
    if socket.assigns.ai_request && socket.assigns.ai_request.id == id do
      {:ok, request} = AI.get_request(socket.assigns.current_scope, id)
      {:noreply, assign(socket, ai_request: request) |> prepare_review()}
    else
      {:noreply, socket}
    end
  end

  defp restore_ai(socket) do
    op = if socket.assigns.stage < 2, do: "discover_skills", else: "plan_path"

    assign(socket,
      ai_request:
        AI.latest(socket.assigns.current_scope, op, Journey.ai_context(socket.assigns.data, op))
    )
    |> prepare_review()
  end

  defp prepare_review(
         %{
           assigns: %{
             stage: 0,
             ai_request:
               %{status: "ready", operation: "discover_skills", result: result} = request
           }
         } = socket
       ) do
    if socket.assigns.data["detail"] == "review" or
         request.context != Journey.ai_context(socket.assigns.data, "discover_skills") do
      socket
    else
      names =
        result["skills"]
        |> Enum.reject(
          &(Guides.AI.SkillInput.contact?(&1["name"]) or
              Guides.AI.SkillInput.contact?(&1["original"]))
        )
        |> Enum.map_join(", ", & &1["name"])

      {:noreply, updated} =
        persist(
          socket,
          %{
            "review_skills" => names,
            "detail" => "review",
            "inferred_skills" =>
              result["skills"]
              |> Enum.filter(&(&1["basis"] == "inferred"))
              |> Enum.map_join(", ", & &1["name"])
          },
          0
        )

      updated
    end
  end

  defp prepare_review(socket), do: socket

  defp reopen_skills(socket) do
    review = socket.assigns.data["review_skills"]
    detail = if is_binary(review) and review != "", do: "review", else: ""
    persist(assign(socket, ai_request: nil), %{"detail" => detail}, 0)
  end

  defp review_names(socket),
    do: Journey.skills(socket.assigns.data["review_skills"] || "") |> Enum.map(& &1["name"])

  defp valid_names?(names),
    do:
      length(names) <= 20 and
        Enum.all?(names, &(String.length(&1) <= 120 and not Guides.AI.SkillInput.contact?(&1)))

  defp persist(socket, values, stage) do
    data = Map.merge(socket.assigns.data, values)

    case Journey.save(socket.assigns.current_scope, data, stage, socket.assigns.version) do
      {:ok, draft} ->
        {:noreply,
         socket
         |> assign(
           data: draft.data,
           stage: stage,
           version: draft.version,
           saved: true,
           error: nil
         )
         |> put_form()
         |> push_event("journey-saved", %{values: values})}

      {:error, _} ->
        {:noreply,
         socket
         |> assign(
           saved: false,
           error:
             "Not saved. Another tab may have changed your setup. Reload saved answers before continuing."
         )
         |> push_event("journey-save-failed", %{})}
    end
  end

  defp put_form(socket), do: assign(socket, form: to_form(socket.assigns.data, as: :journey))
  defp load_path(socket, nil), do: socket

  defp load_path(socket, id) do
    case Learning.get_path(socket.assigns.current_scope, id) do
      {:ok, data} ->
        assign(socket,
          path: data,
          skill_comparison: Guides.Goals.gaps_for_path(socket.assigns.current_scope, data.path.id)
        )

      _ ->
        assign(socket, stage: 6)
    end
  end
end
