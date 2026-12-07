defmodule GuidesWeb.JourneyLive do
  use GuidesWeb, :live_view
  alias Guides.{Journey, Learning, AI}

  @defaults %{
    "detail" => "",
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
       ai_enabled: AI.enabled?(),
       ai_request: nil
     )
     |> put_form()
     |> restore_ai()
     |> load_path(draft && draft.path_id)}
  end

  def handle_event("generate_ai", %{"operation" => operation}, socket)
      when operation in ["discover_skills", "plan_path"] do
    if socket.assigns.ai_enabled do
      context = Journey.ai_context(socket.assigns.data, operation)

      case AI.generate_cached(socket.assigns.current_scope, operation, context) do
        {:ok, request} ->
          {:noreply, assign(socket, ai_request: request, error: nil)}

        _ ->
          {:noreply,
           assign(socket, error: "Your guide is already working. Wait, or continue manually.")}
      end
    else
      {:noreply,
       assign(socket, error: "AI is unavailable. Your answers are saved; continue manually.")}
    end
  end

  def handle_event("use_ai", _, socket) do
    case socket.assigns.ai_request &&
           Journey.apply_ai(
             socket.assigns.current_scope,
             socket.assigns.ai_request.id,
             socket.assigns.version
           ) do
      {:ok, draft} ->
        {:noreply,
         socket
         |> assign(
           data: draft.data,
           version: draft.version,
           stage: draft.stage,
           saved: true,
           ai_request: nil,
           error: nil
         )
         |> put_form()}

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

  def handle_event("save", %{"journey" => values}, socket),
    do: persist(socket, values, socket.assigns.stage)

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
      {:noreply, saved} = persist(socket, values, 0)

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
    data = Map.merge(socket.assigns.data, values)

    case Journey.validate_stage(data, socket.assigns.stage) do
      :ok -> persist(socket, Map.put(values, "detail", ""), min(socket.assigns.stage + 1, 6))
      {:error, message} -> {:noreply, socket |> assign(data: data, error: message) |> put_form()}
    end
  end

  def handle_event("back", _, %{assigns: %{stage: stage, data: %{"detail" => detail}}} = socket)
      when stage in [1, 2] and detail != "",
      do: persist(socket, %{"detail" => ""}, stage)

  def handle_event("back", _, socket),
    do: persist(socket, %{"detail" => ""}, max(0, socket.assigns.stage - 1))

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
      {:noreply, assign(socket, ai_request: request)}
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
  end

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
         |> put_form()}

      {:error, _} ->
        {:noreply,
         assign(socket,
           saved: false,
           error:
             "Not saved. Another tab may have changed your setup. Reload saved answers before continuing."
         )}
    end
  end

  defp put_form(socket), do: assign(socket, form: to_form(socket.assigns.data, as: :journey))
  defp load_path(socket, nil), do: socket

  defp load_path(socket, id) do
    case Learning.get_path(socket.assigns.current_scope, id) do
      {:ok, data} -> assign(socket, path: data)
      _ -> assign(socket, stage: 6)
    end
  end
end
