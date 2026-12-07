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
         editing: false,
         edit_form: to_form(%{}, as: :revision),
         progress: nil,
         skill_comparison: [],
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
              retained: Enum.count(new_keys, &(&1 in old_keys)),
              changed:
                Enum.count(data.version.steps, fn step ->
                  old = Enum.find(active.version.steps, &(&1["key"] == step["key"]))
                  old && Learning.fingerprint(old) != Learning.fingerprint(step)
                end),
              before_minutes: Learning.total_minutes(active.version.steps)
            }
          end

        progress =
          if active do
            {:ok, result} = Learning.progress(scope, id)
            result
          end

        resume_key = progress && (progress.current || progress.next || hd(progress.steps))["key"]
        display_progress = if active && active.version.number == data.version.number, do: progress

        steps =
          Enum.map(data.version.steps, fn step ->
            done =
              display_progress &&
                Enum.any?(display_progress.steps, &(&1["key"] == step["key"] && &1["done"]))

            step |> Map.put(:id, step["key"]) |> Map.put(:done, done || false)
          end)

        {:noreply,
         socket
         |> assign(
           data: data,
           skill_comparison: Guides.Goals.gaps_for_path(scope, data.path.id),
           editing: false,
           unavailable: false,
           revision_changes: changes,
           progress: display_progress,
           resume_key: resume_key
         )
         |> stream(:steps, steps, reset: true)}

      nil ->
        {:noreply,
         assign(socket, data: nil, unavailable: false, revision_changes: nil, resume_key: nil)}

      _ ->
        {:noreply, assign(socket, data: nil, unavailable: true)}
    end
  end

  def handle_event("edit_path", _, %{assigns: %{data: %{path: %{source: source}}}} = socket)
      when source in ["manual", "ai"],
      do: {:noreply, assign(socket, editing: true, edit_form: to_form(%{}, as: :revision))}

  def handle_event("cancel_edit", _, socket), do: {:noreply, assign(socket, editing: false)}

  def handle_event(
        "save_revision",
        %{"revision" => params},
        %{assigns: %{data: %{path: %{source: source}} = data}} = socket
      )
      when source in ["manual", "ai"] do
    steps =
      Enum.map(data.version.steps, fn step ->
        fields = Map.get(params, step["key"], %{})

        minutes =
          case Integer.parse(to_string(Map.get(fields, "minutes", step["minutes"]))) do
            {value, ""} -> value
            _ -> 0
          end

        step
        |> Map.put("minutes", minutes)
        |> Map.put("criteria", Map.get(fields, "criteria", step["criteria"]))
      end)

    cond do
      steps == data.version.steps ->
        {:noreply, put_flash(socket, :info, "No changes to review yet.")}

      Learning.validate_steps(steps) != :ok ->
        {:noreply,
         socket
         |> assign(:edit_form, to_form(params, as: :revision))
         |> put_flash(
           :error,
           "Use 1–600 minutes and nonempty completion criteria (up to 3,000 characters) for each step."
         )}

      true ->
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
             put_flash(
               socket,
               :error,
               "This path changed in another session. Reload before revising it."
             )}
        end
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
                    else:
                      if(@data.path.source == "ai",
                        do: "AI-assisted roadmap · reviewed requirements",
                        else: "Manual path · AI disconnected"
                      )}</span><span>Version {@data.version.number}</span>
                </div><h1>Your learning path</h1><p class="goal-summary">{@data.path.title}</p><p
                  :if={@data.path.goal != @data.path.title}
                  class="goal-summary"
                >
                  {@data.path.goal}
                </p><div class="path-actions">
                  <span id="path-total"><.icon name="hero-clock" class="size-4" />
                  About {Learning.total_minutes(@data.version.steps)} minutes · {length(
                    @data.version.steps
                  )} {if length(@data.version.steps) == 1, do: "step", else: "steps"}</span>
                  <%= if @data.path.active_version == @data.version.number do %>
                    <span id="accepted-path" class="status-label">Accepted</span>
                  <% else %>
                    <span class="status-label">Draft · review before accepting</span>
                  <% end %>
                </div>
              </header>
              <section :if={@progress} id="roadmap-resume" class="roadmap-resume">
                <div>
                  <h2>
                    {if @progress.current,
                      do: "Next: #{@progress.current["title"]}",
                      else: "Your path is complete"}
                  </h2>
                  <p>{@progress.completed} of {@progress.total} steps complete · Self-reported</p>
                  <p :if={@progress.current}>
                    About {@progress.current["minutes"]} minutes for this step. Pick up where you left off.
                  </p>
                </div>
                <.link navigate={~p"/learn/#{@data.path.id}/#{@resume_key}"} class="learning-button">
                  {if @progress.current, do: "Continue learning", else: "Review your learning"}<.icon
                    name="hero-arrow-right"
                    class="size-4"
                  />
                </.link>
              </section>
              <.pace_summary
                id="roadmap-pace"
                minutes={Learning.total_minutes(@data.version.steps)}
                preference={@study_preference}
              />
              <GuidesWeb.PathVisuals.comparison
                id="roadmap-skill-comparison"
                gaps={@skill_comparison}
              />
              <GuidesWeb.PathVisuals.route
                id="roadmap-route"
                steps={if @progress, do: @progress.steps, else: @data.version.steps}
                current={@progress && @progress.current && @progress.current["key"]}
                proposed={is_nil(@progress)}
              />
              <div class="roadmap-body">
                <section>
                  <div :if={@revision_changes} class="revision-preview" id="revision-preview">
                    <h2>Review this change</h2><p>
                      This revision keeps {@revision_changes.retained} steps and removes {length(
                        @revision_changes.removed
                      )}. {@revision_changes.changed} steps have criteria changed. Saved work is preserved. Completed work counts only when its step and criteria are unchanged.
                    </p><p :if={@revision_changes.removed != []}>
                      Removed: {Enum.join(@revision_changes.removed, ", ")}
                    </p><p>
                      Effort: {@revision_changes.before_minutes} → {Learning.total_minutes(
                        @data.version.steps
                      )} minutes. After acceptance, progress is measured against {length(
                        @data.version.steps
                      )} steps.
                    </p><p>Your current path stays active until you accept this draft.</p><.link
                      navigate={~p"/progress"}
                      class="text-action"
                    >Keep learning on the current path</.link>
                  </div><h2>Your route</h2><p class="section-description">
                    Each step gives you something concrete to practice. Time estimates are a guide, not a deadline.
                  </p><ol id="roadmap-steps" phx-update="stream" class="roadmap-steps">
                    <li
                      :for={{id, step} <- @streams.steps}
                      id={id}
                      data-path-step
                      data-done={to_string(step.done)}
                    >
                      <div class="step-marker">
                        <.icon
                          name={if step.done, do: "hero-check", else: "hero-arrow-small-down"}
                          class="size-5"
                        />
                      </div><details open>
                        <summary>
                          <span>{step["title"]}</span><span>{step["minutes"]} min</span>
                        </summary><p :if={@progress} class="step-status">
                          {cond do
                            step.done -> "Completed · self-reported"
                            step["key"] == @resume_key -> "Your next step"
                            true -> "Upcoming"
                          end}
                        </p><p>{step["outcome"]}</p><dl>
                          <dt class="gap-label">GAP · Why this step</dt><dd>{step["why"]}</dd><dt class="done-criterion">
                            <.icon name="hero-check-circle" class="size-5" /> You'll be done when
                          </dt><dd>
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
                  <section
                    :if={@editing}
                    class="path-editor"
                    id="path-editor"
                    phx-mounted={JS.focus(to: "#path-editor-title")}
                  >
                    <h2 id="path-editor-title" tabindex="-1">Adjust your practice plan</h2>
                    <p>
                      Change effort or completion criteria, then review before accepting. Changed criteria require fresh completion; earlier evidence stays in history.
                    </p>
                    <.form for={@edit_form} id="path-edit-form" phx-submit="save_revision">
                      <fieldset :for={step <- @data.version.steps}>
                        <legend>{step["title"]}</legend>
                        <.input
                          type="number"
                          name={"revision[#{step["key"]}][minutes]"}
                          id={"edit-minutes-#{step["key"]}"}
                          label="Estimated minutes"
                          value={
                            get_in(@edit_form.params, [step["key"], "minutes"]) || step["minutes"]
                          }
                          min="1"
                          max="600"
                          required
                        />
                        <.input
                          type="textarea"
                          name={"revision[#{step["key"]}][criteria]"}
                          id={"edit-criteria-#{step["key"]}"}
                          label="You'll be done when"
                          value={
                            get_in(@edit_form.params, [step["key"], "criteria"]) || step["criteria"]
                          }
                          maxlength="3000"
                          required
                        />
                      </fieldset>
                      <div class="path-actions">
                        <button class="learning-button" phx-disable-with="Saving draft…">Review changes</button><button
                          type="button"
                          id="cancel-path-edit"
                          phx-click="cancel_edit"
                          class="learning-button secondary"
                        >Cancel</button>
                      </div>
                    </.form>
                  </section>
                </section><aside class="path-aside">
                  <figure class="study-photo">
                    <img
                      src={~p"/images/study-session.jpg"}
                      alt="A learner using a laptop beside an open planner"
                      width="500"
                      height="750"
                      loading="lazy"
                    /><figcaption>Photo: Vlada Karpovich / Pexels</figcaption>
                  </figure><h2>Review your plan</h2><.link
                    navigate={~p"/gaps"}
                    class="text-action"
                  >Review goals & gaps</.link><p>
                    Adjust the goal, requirements or pace as your needs change. Your saved work stays available.
                  </p><p class="preview-notice">
                    {if @data.path.source == "preview",
                      do:
                        "This sample helps you test the screens. It does not evaluate your skills or claim that these are your gaps.",
                      else:
                        "Built from requirements you chose and your confirmed skill levels. Effort and completion criteria are yours. AI has not validated this plan."}
                  </p>
                  <button
                    :if={@data.path.source in ["manual", "ai"] && !@editing}
                    id="edit-path"
                    phx-click="edit_path"
                    class="learning-button secondary"
                  >Adjust this path</button>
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
                      do:
                        if(@data.path.source == "preview",
                          do: "Accept revised sample",
                          else: "Accept revised path"
                        ),
                      else:
                        if(@data.path.source == "preview",
                          do: "Accept sample path",
                          else: "Accept this path"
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
