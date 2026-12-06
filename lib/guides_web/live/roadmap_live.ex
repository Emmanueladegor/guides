defmodule GuidesWeb.RoadmapLive do
  use GuidesWeb, :live_view
  import GuidesWeb.LearningComponents
  alias Guides.Learning

  def mount(_params, _session, socket),
    do: {:ok, assign(socket, page_title: "Your learning path", data: nil, unavailable: false)}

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
        {:noreply,
         socket
         |> assign(data: data, unavailable: false)
         |> stream(:steps, Enum.map(data.version.steps, &Map.put(&1, :id, &1["key"])),
           reset: true
         )}

      nil ->
        {:noreply, assign(socket, data: nil, unavailable: false)}

      _ ->
        {:noreply, assign(socket, data: nil, unavailable: true)}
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
        {:noreply,
         assign(socket, data: %{path: accepted, version: version})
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
                  <span>Sample path · AI disconnected</span><span>Version {@data.version.number}</span>
                </div><h1>{@data.path.title}</h1><p>{@data.path.goal}</p><div class="path-actions">
                  <span id="path-total"><.icon name="hero-clock" class="size-4" />
                  About {Learning.total_minutes(@data.version.steps)} minutes · {length(
                    @data.version.steps
                  )} steps</span>
                  <%= if @data.path.active_version do %>
                    <span id="accepted-path" class="status-label">Accepted</span>
                  <% else %>
                    <span class="status-label">Draft · review before accepting</span>
                  <% end %>
                </div>
              </header>
              <div class="roadmap-body">
                <section>
                  <h2>Your route</h2><p class="section-description">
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
                              do: "No earlier steps required",
                              else: "Complete the preceding step"}
                          </dd>
                        </dl>
                      </details>
                    </li>
                  </ol>
                </section><aside class="path-aside">
                  <h2>Make room for learning</h2><p>
                    Try one focused session at a time. If you miss a day, your place will still be here.
                  </p><p class="preview-notice">
                    This sample helps you test the screens. It does not evaluate your skills or claim that these are your gaps.
                  </p>
                  <%= if @data.path.active_version do %>
                    <p>Your accepted path is saved.</p><.link
                      navigate={~p"/learn/#{@data.path.id}/#{hd(@data.version.steps)["key"]}"}
                      class="learning-button"
                    >Open classroom <.icon name="hero-arrow-right" class="size-4" /></.link>
                  <% else %>
                    <button
                      id="accept-path"
                      phx-click="accept"
                      phx-disable-with="Saving…"
                      class="learning-button"
                    >Accept sample path</button><p class="fine-print">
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
