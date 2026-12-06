defmodule GuidesWeb.RoadmapLive do
  use GuidesWeb, :live_view
  import GuidesWeb.LearningComponents
  alias Guides.Learning

  def mount(_params, _session, socket),
    do:
      {:ok,
       assign(socket,
         page_title: "Your learning path",
         study_preference: Guides.StudyPreferences.get(socket.assigns.current_scope),
         data: nil,
         unavailable: false,
         revision_changes: nil,
         resume_key: nil
       )}

  def handle_params(params, _url, socket) do
    scope = socket.assigns.current_scope

    id =
      params["id"] ||
        case Learning.current_path(scope) do
          nil -> nil
          path -> path.id
        end

    case id && Learning.get_path(scope, id) do
      {:ok, data} ->
        active =
          case Learning.active_path(scope, id) do
            {:ok, a} -> a
            _ -> nil
          end

        changes =
          if active && active.version.number != data.version.number do
            old_keys = Enum.map(active.version.steps, & &1["key"])
            new_keys = Enum.map(data.version.steps, & &1["key"])

            %{
              removed: old_keys -- new_keys,
              added: new_keys -- old_keys,
              retained: Enum.count(new_keys, &(&1 in old_keys))
            }
          end

        resume_key =
          if active do
            {:ok, progress} = Learning.progress(scope, id)
            (progress.current || progress.next || hd(progress.steps))["key"]
          end

        {:noreply,
         socket
         |> assign(
           data: data,
           unavailable: false,
           revision_changes: changes,
           resume_key: resume_key
         )
         |> stream(:steps, Enum.map(data.version.steps, &Map.put(&1, :id, &1["key"])),
           reset: true
         )}

      nil ->
        {:noreply,
         assign(socket, data: nil, unavailable: false, revision_changes: nil, resume_key: nil)}

      _ ->
        {:noreply, assign(socket, data: nil, unavailable: true)}
    end
  end

  def handle_event("shorter", _, socket) do
    data = socket.assigns.data

    if data && data.path.source == "preview" && length(data.version.steps) > 1 do
      steps = Enum.drop(data.version.steps, -1)

      case Learning.draft_revision(
             socket.assigns.current_scope,
             data.path.id,
             steps,
             data.path.revision
           ) do
        {:ok, _} ->
          {:noreply, push_patch(socket, to: ~p"/roadmap/#{data.path.id}")}

        _ ->
          {:noreply,
           put_flash(socket, :error, "This path changed. Reload before making a revision.")}
      end
    else
      {:noreply, socket}
    end
  end

  def handle_event("preview", _, socket) do
    case Learning.create_preview(socket.assigns.current_scope) do
      {:ok, path} -> {:noreply, push_patch(socket, to: ~p"/roadmap/#{path.id}")}
      _ -> {:noreply, put_flash(socket, :error, "The sample could not be saved. Try again.")}
    end
  end

  def handle_event("accept", _, %{assigns: %{data: %{path: path, version: version}}} = socket) do
    case Learning.accept_path(socket.assigns.current_scope, path.id, version.id, path.revision) do
      {:ok, accepted} ->
        {:ok, progress} = Learning.progress(socket.assigns.current_scope, path.id)
        resume = (progress.current || progress.next || hd(progress.steps))["key"]

        {:noreply,
         assign(socket,
           data: %{path: accepted, version: version},
           revision_changes: nil,
           resume_key: resume
         )
         |> put_flash(:info, "Your path is saved. You can start whenever you're ready.")}

      _ ->
        {:noreply,
         socket
         |> put_flash(:error, "This path changed. Review the latest version before accepting.")
         |> push_patch(to: ~p"/roadmap/#{path.id}")}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="learning-shell" id="roadmap-shell" phx-hook="LearningMotion">
        <.navigation active="roadmap" />
        <section class="learning-main">
          <%= cond do %>
            <% @unavailable -> %>
              <div id="path-unavailable" class="learning-empty">
                <h1>Path unavailable</h1><p>This path doesn't exist or isn't part of your account.</p><.link
                  navigate={~p"/roadmap"}
                  class="learning-button"
                >Back to your path</.link>
              </div>
            <% is_nil(@data) -> %>
              <div class="learning-empty">
                <.icon name="hero-map" class="size-10" /><h1>A clear way forward.</h1><p>
                  Your learning path will turn your goal into small, achievable steps. Personalized generation is waiting for the AI connection.
                </p><div class="preview-notice">
                  <strong>Try the learning experience</strong><p>
                    Explore a three-step Elixir sample. It is authored preview content, not a personalized recommendation. Your profile stays unchanged.
                  </p>
                </div><button
                  id="preview-path"
                  phx-click="preview"
                  class="learning-button"
                  phx-disable-with="Saving sample…"
                >Explore sample path <.icon name="hero-arrow-right" class="size-4" /></button>
              </div>
            <% true -> %>
              <header class="path-heading">
                <div class="path-meta" id="path-source">
                  <span>{if @data.path.source == "preview",
                    do: "Sample path · AI disconnected",
                    else: "Manual path · AI disconnected"}</span><span>Version {@data.version.number}</span>
                </div><h1>{@data.path.title}</h1><p :if={@data.path.goal != @data.path.title}>
                  {@data.path.goal}
                </p><div class="path-actions">
                  <span id="path-total"><.icon name="hero-clock" class="size-4" />
                  About {Learning.total_minutes(@data.version.steps)} minutes · {length(
                    @data.version.steps
                  )} steps</span>
                  <%= if @data.path.active_version == @data.version.number do %>
                    <span id="accepted-path" class="status-label">Accepted</span>
                  <% else %>
                    <span class="status-label">Draft · review before accepting</span>
                  <% end %>
                </div>
              </header>
              <.pace_summary
                id="roadmap-pace"
                minutes={Learning.total_minutes(@data.version.steps)}
                preference={@study_preference}
              />
              <div class="roadmap-body">
                <section>
                  <div :if={@revision_changes} class="revision-preview" id="revision-preview">
                    <h2>Review this change</h2><p>
                      This manual sample revision keeps {@revision_changes.retained} steps and removes {length(
                        @revision_changes.removed
                      )}. Saved work is preserved. Completed work counts only when its step and criteria are unchanged.
                    </p><p :if={@revision_changes.removed != []}>
                      Removed: {Enum.join(@revision_changes.removed, ", ")}
                    </p><p>Your current path stays active until you accept this draft.</p><.link
                      navigate={~p"/progress"}
                      class="text-action"
                    >Keep learning on the current path</.link>
                  </div><h2>Your route</h2><p class="section-description">
                    Each step gives you something concrete to practice. Time estimates are a guide, not a deadline.
                  </p><ol id="roadmap-steps" phx-update="stream" class="roadmap-steps">
                    <li :for={{id, step} <- @streams.steps} id={id} data-path-step>
                      <div class="step-marker">
                        <.icon name="hero-arrow-small-down" class="size-5" />
                      </div><details open>
                        <summary>
                          <span>{step["title"]}</span><span>{step["minutes"]} min</span>
                        </summary><p>{step["outcome"]}</p><dl>
                          <dt>Why this step</dt><dd>{step["why"]}</dd><dt>You'll be done when</dt><dd>
                            {step["criteria"]}
                          </dd><dt>Before you start</dt><dd>
                            {if step["requires"] == [],
                              do:
                                if(@data.path.source == "preview",
                                  do: "No earlier steps required",
                                  else: "No prerequisites recorded; review before starting"
                                ),
                              else: "Complete the preceding step"}
                          </dd>
                        </dl>
                      </details>
                    </li>
                  </ol>
                </section><aside class="path-aside">
                  <figure class="study-photo">
                    <img
                      src={~p"/images/study-session.jpg"}
                      alt="A learner using a laptop beside an open planner"
                      width="500"
                      height="750"
                      loading="lazy"
                    /><figcaption>Photo: Vlada Karpovich / Pexels</figcaption>
                  </figure><h2>Make room for learning</h2><.link
                    navigate={~p"/gaps"}
                    class="text-action"
                  >Review goals & gaps</.link><p>
                    Try one focused session at a time. If you miss a day, your place will still be here.
                  </p><p class="preview-notice">
                    {if @data.path.source == "preview",
                      do:
                        "This sample helps you test the screens. It does not evaluate your skills or claim that these are your gaps.",
                      else:
                        "Built from requirements you chose and your confirmed skill levels. Effort and completion criteria are yours. AI has not validated this plan."}
                  </p>
                  <%= if @data.path.active_version == @data.version.number do %>
                    <p>Your accepted path is saved.</p><button
                      :if={@data.path.source == "preview" && length(@data.version.steps) > 1}
                      phx-click="shorter"
                      id="shorter-path"
                      class="text-action"
                    >Preview a shorter sample</button><p
                      :if={@data.path.source == "preview"}
                      class="fine-print"
                    >
                      Test a revision that removes the final step. This is a manual preview, not an AI suggestion.
                    </p><.link
                      navigate={
                        ~p"/learn/#{@data.path.id}/#{@resume_key || hd(@data.version.steps)["key"]}"
                      }
                      class="learning-button"
                    >{if @data.path.source == "preview",
                      do: "Continue to classroom",
                      else: "Open practice workspace"}
                    <.icon name="hero-arrow-right" class="size-4" /></.link>
                  <% else %>
                    <button
                      id="accept-path"
                      phx-click="accept"
                      phx-disable-with="Saving…"
                      class="learning-button"
                    >{if @revision_changes,
                      do: "Accept revised sample",
                      else:
                        if(@data.path.source == "preview",
                          do: "Accept sample path",
                          else: "Accept manual path"
                        )}</button><p class="fine-print">
                      Opening a roadmap never accepts it automatically.
                    </p>
                  <% end %>
                </aside>
              </div>
          <% end %>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
