defmodule GuidesWeb.GoalsLive do
  use GuidesWeb, :live_view
  import GuidesWeb.LearningComponents
  alias Guides.{Goals, Skills}

  def mount(_, _, socket), do: {:ok, refresh(socket)}

  defp refresh(socket) do
    goal = Goals.get(socket.assigns.current_scope)
    profile = Guides.Profiles.get(socket.assigns.current_scope)

    assign(socket,
      page_title: "Goals & gaps",
      profile_version: if(profile, do: profile.version, else: 0),
      goal: goal,
      gaps: if(goal, do: Goals.gaps(socket.assigns.current_scope, goal), else: []),
      goal_form:
        to_form(
          %{
            "kind" => if(goal, do: goal.kind, else: "project"),
            "title" => if(goal, do: goal.title, else: "")
          },
          as: :goal
        ),
      requirement_form:
        to_form(%{"name" => "", "level" => "beginner", "minutes" => "20", "criteria" => ""},
          as: :requirement
        ),
      paths: Guides.Learning.list_paths(socket.assigns.current_scope),
      matches: []
    )
  end

  def handle_event("save_goal", %{"goal" => attrs}, socket) do
    goal = socket.assigns.goal

    attrs =
      if goal && (attrs["title"] != goal.title || attrs["kind"] != goal.kind),
        do: Map.put(attrs, "requirements", []),
        else: attrs

    case Goals.save(socket.assigns.current_scope, attrs, if(goal, do: goal.version, else: 0)) do
      {:ok, _} ->
        {:noreply, socket |> refresh() |> push_navigate(to: ~p"/gaps")}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Goal not saved. Use 3–500 characters; reload if another tab changed it."
         )}
    end
  end

  def handle_event("search_requirement", %{"requirement" => attrs}, socket) do
    {:noreply,
     assign(socket,
       matches: Skills.search(attrs["name"] || ""),
       requirement_form: to_form(attrs, as: :requirement)
     )}
  end

  def handle_event("choose_skill", %{"id" => id}, socket) do
    with {id, ""} <- Integer.parse(id), %{} = skill <- Skills.get(id) do
      params = Map.put(socket.assigns.requirement_form.params, "name", skill["name"])
      {:noreply, assign(socket, requirement_form: to_form(params, as: :requirement), matches: [])}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("add_requirement", %{"requirement" => attrs}, socket) do
    name = String.trim(attrs["name"] || "")

    skill =
      Enum.find(Skills.search(name), &(String.downcase(&1["name"]) == String.downcase(name)))

    minutes =
      case Integer.parse(attrs["minutes"] || "") do
        {n, ""} -> n
        _ -> nil
      end

    requirement = %{
      "name" => if(skill, do: skill["name"], else: name),
      "skill_id" => skill && skill["id"],
      "level" => attrs["level"],
      "minutes" => minutes,
      "criteria" => String.trim(attrs["criteria"] || "")
    }

    save_requirements(socket, socket.assigns.goal.requirements ++ [requirement])
  end

  def handle_event("remove_requirement", %{"index" => index}, socket) do
    with {i, ""} when i >= 0 <- Integer.parse(index),
         true <- i < length(socket.assigns.goal.requirements) do
      save_requirements(socket, List.delete_at(socket.assigns.goal.requirements, i))
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("build_path", _, socket) do
    case Goals.build_path(
           socket.assigns.current_scope,
           socket.assigns.goal.version,
           socket.assigns.profile_version
         ) do
      {:ok, path} ->
        {:noreply, push_navigate(socket, to: ~p"/roadmap/#{path.id}")}

      {:error, :no_gaps} ->
        {:noreply,
         put_flash(
           socket,
           :info,
           "No missing requirements to plan. Review unconfirmed levels or add another requirement."
         )}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Requirements changed. Reload and review before creating a roadmap."
         )}
    end
  end

  defp save_requirements(socket, requirements) do
    case Goals.save(
           socket.assigns.current_scope,
           %{"requirements" => requirements},
           socket.assigns.goal.version
         ) do
      {:ok, _} ->
        {:noreply, refresh(socket)}

      _ ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Requirement not saved. Use a unique skill, a target level, 1–600 minutes and completion criteria. Reload if another tab changed it."
         )}
    end
  end

  defp label(:missing), do: "Missing from profile"
  defp label(:develop), do: "Below target level"
  defp label(:confirm), do: "Level needs confirmation"
  defp label(:covered), do: "Covered by self-report"

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="learning-shell" id="goals-shell" phx-hook="LearningMotion">
        <.navigation active="goals" />
        <section class="learning-main">
          <header class="path-heading">
            <h1>
              {if @live_action == :gaps,
                do: "Your learning gaps",
                else: "Choose a direction."}
            </h1><p>Start with a role, a project or a new stack. Your choices stay editable.</p>
          </header>
          <div class="goal-content">
            <p class="offline-note">
              <.icon name="hero-information-circle" class="size-5" />AI is disconnected. This is the manual fallback: requirements, levels and effort estimates are chosen by you, not recommended by a model.
            </p>
            <%= if @live_action == :goal || is_nil(@goal) do %>
              <.form for={@goal_form} id="goal-form" phx-submit="save_goal" class="goal-form">
                <fieldset>
                  <legend>What are you working toward?</legend><div class="goal-kinds">
                    <label :for={
                      {value, title, icon} <- [
                        {"role", "A role", "hero-briefcase"},
                        {"project", "A project", "hero-cube"},
                        {"stack", "A new stack", "hero-code-bracket"}
                      ]
                    }><input
                      type="radio"
                      name="goal[kind]"
                      value={value}
                      checked={@goal_form[:kind].value == value}
                      required
                    /><.icon name={icon} class="size-5" /><span>{title}</span></label>
                  </div>
                </fieldset>
                <.input
                  field={@goal_form[:title]}
                  label="Describe your goal"
                  placeholder="For example: build a small API with PostgreSQL"
                  minlength="3"
                  maxlength="500"
                  required
                />
                <p :if={@goal} class="fine-print">
                  Changing the goal clears its requirement list for a fresh review. Previous roadmaps and evidence stay saved.
                </p>
                <button class="learning-button" phx-disable-with="Saving…">Save goal & review gaps
                <.icon name="hero-arrow-right" class="size-4" /></button>
              </.form>
            <% else %>
              <section class="goal-summary">
                <div>
                  <h2>Your goal</h2><p class="goal-summary">{@goal.title}</p><p>
                    {@goal.kind} goal · saved by you
                  </p>
                </div><.link navigate={~p"/goals"} class="text-action">Edit goal</.link>
              </section>
              <GuidesWeb.PathVisuals.comparison id="goal-skill-comparison" gaps={@gaps} />
              <div class="gap-layout">
                <section>
                  <h2>Edit requirements and completion criteria</h2><p class="section-description">
                    Choose skills from the starter graph or add your own. Comparison uses only your confirmed profile; matching a level is not proof of mastery.
                  </p>
                  <p :if={@gaps == []} id="no-requirements" class="preview-notice">
                    No requirements yet. Add the first skill to see where you stand.
                  </p>
                  <ol id="gap-list" class="gap-list">
                    <li :for={{gap, i} <- Enum.with_index(@gaps)}>
                      <div class="gap-title">
                        <h3>{gap.requirement["name"]}</h3><button
                          type="button"
                          phx-click="remove_requirement"
                          phx-value-index={i}
                          aria-label={"Remove requirement #{gap.requirement["name"]}"}
                        ><.icon name="hero-x-mark" class="size-5" /></button>
                      </div><span class={"gap-status gap-#{gap.status}"}>{label(gap.status)}</span><p>
                        Current: {gap.current || "not listed"} → Target: {gap.requirement["level"]}
                      </p><p>{gap.requirement["criteria"]}</p><small>{gap.requirement["minutes"]} min · {if gap.requirement[
                                                                                                              "skill_id"
                                                                                                            ],
                                                                                                            do:
                                                                                                              "Starter skill graph",
                                                                                                            else:
                                                                                                              "Custom skill"}</small>
                    </li>
                  </ol>
                  <.link navigate={~p"/workspace?panel=profile"} class="text-action">Update confirmed skill levels</.link>
                  <div class="gap-next">
                    <button
                      id="build-gap-path"
                      phx-click="build_path"
                      class="learning-button"
                      disabled={@gaps == [] || Enum.all?(@gaps, &(&1.status == :covered))}
                    >Review manual roadmap <.icon name="hero-arrow-right" class="size-4" /></button><p class="fine-print">
                      Uses uncovered requirements in the order shown. No prerequisites are inferred. Covered skills are omitted; uncertain levels remain for review. Your current path stays selected until you accept this draft.
                    </p>
                  </div>
                </section>
                <aside>
                  <h2>Add a requirement</h2><.form
                    for={@requirement_form}
                    id="requirement-form"
                    phx-change="search_requirement"
                    phx-submit="add_requirement"
                  >
                    <.input
                      field={@requirement_form[:name]}
                      label="Skill"
                      maxlength="120"
                      required
                      phx-debounce="250"
                    />
                    <div class="skill-suggestions">
                      <button
                        :for={skill <- @matches}
                        type="button"
                        phx-click="choose_skill"
                        phx-value-id={skill["id"]}
                      >{skill["name"]}</button>
                    </div>
                    <.input
                      field={@requirement_form[:level]}
                      type="select"
                      label="Target level"
                      options={[
                        {"Beginner", "beginner"},
                        {"Intermediate", "intermediate"},
                        {"Advanced", "advanced"}
                      ]}
                    />
                    <.input
                      field={@requirement_form[:criteria]}
                      type="textarea"
                      label="What will demonstrate progress?"
                      placeholder="Describe something you can build, explain or test."
                      maxlength="1000"
                      required
                    />
                    <.input
                      field={@requirement_form[:minutes]}
                      type="number"
                      label="Your practice estimate (minutes)"
                      min="1"
                      max="600"
                      required
                    />
                    <button class="learning-button secondary" phx-disable-with="Saving…">Add requirement</button>
                  </.form>
                </aside>
              </div>
            <% end %>
            <section :if={@paths != []} class="saved-paths">
              <h2>Saved roadmaps</h2><p class="fine-print">
                Previous paths and evidence remain available.
              </p><ul>
                <li :for={path <- @paths}>
                  <.link navigate={~p"/roadmap/#{path.id}"}>{path.title}</.link><span>{if path.selected,
                    do: "Selected",
                    else: if(path.active_version, do: "Previously accepted", else: "Draft")}</span><.link
                    :if={path.active_version}
                    navigate={~p"/progress?path_id=#{path.id}"}
                  >View progress</.link>
                </li>
              </ul>
            </section>
          </div>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
