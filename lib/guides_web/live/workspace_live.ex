defmodule GuidesWeb.WorkspaceLive do
  use GuidesWeb, :live_view
  alias Guides.{AI, Profiles, Skills, Learning}

  def mount(_params, _session, socket) do
    scope = socket.assigns.current_scope
    if connected?(socket), do: AI.subscribe(scope)
    profile = Profiles.get(scope)
    requests = AI.list_requests(scope)
    path = Learning.current_path(scope)

    progress =
      case path && Learning.progress(scope, path.id) do
        {:ok, progress} -> progress
        _ -> nil
      end

    {:ok,
     socket
     |> assign(
       page_title: "Your workspace",
       profile: profile,
       selected_goal: Guides.Goals.get(scope),
       learning_path: path,
       learning_progress: progress,
       panel: "conversation",
       skills: if(profile, do: profile.skills, else: []),
       dirty: false,
       busy: Enum.any?(requests, &(&1.status in ["queued", "running"])),
       request_key: Ecto.UUID.generate(),
       skill_query: "",
       matches: [],
       discovery_form: to_form(%{"text" => ""}, as: :discovery),
       skill_form: to_form(%{"name" => "", "level" => "unknown"}, as: :skill),
       profile_form:
         to_form(
           %{
             "experience" => if(profile, do: profile.experience, else: ""),
             "goal" => if(profile, do: profile.goal, else: "")
           },
           as: :profile
         )
     )
     |> stream(:requests, requests)}
  end

  def handle_params(params, _url, socket) do
    panel = if params["panel"] in ["board", "profile"], do: params["panel"], else: "conversation"
    {:noreply, assign(socket, panel: panel)}
  end

  def handle_event("show_panel", %{"panel" => panel}, socket)
      when panel in ["board", "profile", "conversation"] do
    {:noreply, assign(socket, panel: panel)}
  end

  def handle_event("send", %{"discovery" => %{"text" => text}}, socket) do
    text = String.trim(text)

    if text == "" do
      {:noreply, put_flash(socket, :error, "Tell your guide a little about what you know first.")}
    else
      case AI.request(
             socket.assigns.current_scope,
             "discover_skills",
             %{"text" => text},
             socket.assigns.request_key
           ) do
        {:ok, request} ->
          {:noreply,
           socket
           |> stream_insert(:requests, request)
           |> push_event("reset-saved-form", %{id: "discovery-form"})
           |> push_event("conversation-saved", %{})
           |> assign(
             busy: true,
             request_key: Ecto.UUID.generate(),
             discovery_form: to_form(%{"text" => ""}, as: :discovery)
           )}

        {:error, :busy} ->
          {:noreply,
           put_flash(socket, :error, "Your guide is still working on the previous message.")}

        {:error, _} ->
          {:noreply,
           put_flash(
             socket,
             :error,
             "Message not sent. Keep it under 20,000 bytes and try again."
           )}
      end
    end
  end

  def handle_event("retry", %{"id" => id}, socket) do
    with {:ok, %{status: "failed"} = request} <- AI.get_request(socket.assigns.current_scope, id) do
      handle_event("send", %{"discovery" => %{"text" => request.context["text"]}}, socket)
    else
      _ -> {:noreply, put_flash(socket, :error, "That request is no longer available to retry.")}
    end
  end

  def handle_event("use_suggestion", %{"request" => id, "index" => index}, socket) do
    with {:ok, %{status: "ready", result: %{"skills" => skills}}} <-
           AI.get_request(socket.assigns.current_scope, id),
         {i, ""} when i >= 0 <- Integer.parse(index),
         %{} = skill <- Enum.at(skills, i) do
      canonical = Skills.get(skill["skill_id"])

      draft = %{
        "name" => if(canonical, do: canonical["name"], else: skill["name"]),
        "skill_id" => skill["skill_id"],
        "original_text" => skill["original"],
        "level" => "unknown"
      }

      add_skill(socket, draft)
    else
      _ ->
        {:noreply,
         put_flash(socket, :error, "Suggestion unavailable. Add or search for the skill below.")}
    end
  end

  def handle_event("search", %{"skill" => %{"name" => name}}, socket) do
    {:noreply, assign(socket, skill_query: name, matches: Skills.search(name))}
  end

  def handle_event("add_skill", %{"skill" => %{"name" => name, "level" => level}}, socket) do
    name = String.trim(name)

    canonical =
      Enum.find(Skills.search(name), &(String.downcase(&1["name"]) == String.downcase(name)))

    add_skill(socket, %{
      "name" => if(canonical, do: canonical["name"], else: name),
      "original_text" => name,
      "skill_id" => canonical && canonical["id"],
      "level" => level
    })
  end

  def handle_event("add_taxonomy", %{"id" => id}, socket) do
    with {id, ""} <- Integer.parse(id), %{} = skill <- Skills.get(id) do
      add_skill(socket, %{
        "name" => skill["name"],
        "original_text" => socket.assigns.skill_query,
        "skill_id" => id,
        "level" => "unknown"
      })
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("change_level", %{"index" => index, "level" => level}, socket) do
    with {i, ""} when i >= 0 <- Integer.parse(index),
         true <- level in ["unknown", "beginner", "intermediate", "advanced"],
         %{} <- Enum.at(socket.assigns.skills, i) do
      skills = List.update_at(socket.assigns.skills, i, &Map.put(&1, "level", level))
      {:noreply, assign(socket, skills: skills, dirty: true)}
    else
      _ -> {:noreply, put_flash(socket, :error, "Choose a valid skill level.")}
    end
  end

  def handle_event("remove_skill", %{"index" => index}, socket) do
    case Integer.parse(index) do
      {i, ""} when i >= 0 ->
        {:noreply, assign(socket, skills: List.delete_at(socket.assigns.skills, i), dirty: true)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event("profile_changed", %{"profile" => attrs}, socket),
    do: {:noreply, assign(socket, profile_form: to_form(attrs, as: :profile), dirty: true)}

  def handle_event("confirm_profile", %{"profile" => attrs}, socket) do
    version = if socket.assigns.profile, do: socket.assigns.profile.version, else: 0
    attrs = Map.put(attrs, "skills", socket.assigns.skills)

    case Profiles.confirm(socket.assigns.current_scope, attrs, version) do
      {:ok, profile} ->
        {:noreply,
         socket
         |> assign(profile: profile, dirty: false)
         |> put_flash(:info, "Your profile is saved.")}

      {:error, :stale} ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Your profile changed in another tab. Reload before saving again."
         )}

      {:error, _} ->
        {:noreply,
         put_flash(
           socket,
           :error,
           "Check your profile: up to 40 skills, 3,000 experience characters and 2,000 goal characters."
         )}
    end
  end

  def handle_info({:agent_request_updated, id}, socket) do
    case AI.get_request(socket.assigns.current_scope, id) do
      {:ok, request} ->
        busy =
          Enum.any?(
            AI.list_requests(socket.assigns.current_scope),
            &(&1.status in ["queued", "running"])
          )

        {:noreply, socket |> stream_insert(:requests, request) |> assign(:busy, busy)}

      _ ->
        {:noreply, socket}
    end
  end

  defp add_skill(socket, skill) do
    skills = socket.assigns.skills

    cond do
      !Skills.valid_profile_skill?(skill) ->
        {:noreply, put_flash(socket, :error, "Enter a skill name and choose a valid level.")}

      length(skills) >= 40 ->
        {:noreply, put_flash(socket, :error, "You can add up to 40 skills.")}

      Enum.any?(skills, &(String.downcase(&1["name"]) == String.downcase(skill["name"]))) ->
        {:noreply, put_flash(socket, :info, "That skill is already in your profile draft.")}

      true ->
        {:noreply,
         assign(push_event(socket, "reset-saved-form", %{id: "skill-form"}),
           skills: skills ++ [skill],
           dirty: true,
           matches: [],
           skill_query: "",
           skill_form: to_form(%{"name" => "", "level" => "unknown"}, as: :skill)
         )}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div
        id="workspace"
        phx-hook="LearningMotion"
        class="learning-workspace conversation-workspace"
        data-panel={@panel}
      >
        <aside
          class="workspace-nav"
          aria-label="Workspace navigation"
          id="workspace-navigation"
          phx-hook="WorkspaceNavigation"
        >
          <GuidesWeb.LearningComponents.sidebar_toggle />
          <h2>Your space</h2>
          <button
            type="button"
            phx-click="show_panel"
            phx-value-panel="conversation"
            aria-label="Show conversation"
            aria-pressed={@panel == "conversation"}
          ><.icon
            name="hero-chat-bubble-left-right"
            class="size-5"
          />Conversation</button>
          <button
            type="button"
            id="show-board"
            phx-click="show_panel"
            phx-value-panel="board"
            aria-pressed={@panel == "board"}
          ><.icon name="hero-squares-2x2" class="size-5" />Learning board</button>
          <button
            type="button"
            id="show-profile"
            phx-click="show_panel"
            phx-value-panel="profile"
            aria-pressed={@panel == "profile"}
          ><.icon name="hero-user" class="size-5" />Skill profile</button>
          <.link navigate={~p"/gaps"}><.icon name="hero-adjustments-horizontal" class="size-4" />Goals & gaps</.link>
          <.link navigate={~p"/roadmap"}><.icon name="hero-map" class="size-4" /> Learning path</.link>
          <.link navigate={~p"/progress"}><.icon name="hero-chart-bar" class="size-4" /> Progress</.link>
          <.link navigate={~p"/learning-settings"}><.icon name="hero-clock" class="size-4" />Learning pace</.link>
          <.link navigate={~p"/users/settings"}><.icon name="hero-cog-6-tooth" class="size-5" />Account settings</.link>
          <p class="workspace-nav-note">Start with what you know.<br />Build from there.</p>
        </aside>
        <section id="conversation" class="conversation-pane" aria-labelledby="conversation-title">
          <header class="conversation-header">
            <h1 id="conversation-title">Your learning conversation</h1><p>
              Saved to your workspace · AI disconnected
            </p>
          </header>
          <div
            id="conversation-thread"
            phx-hook="ConversationThread"
            class="conversation-thread"
            tabindex="0"
            aria-label="Conversation messages"
            data-lenis-prevent
          >
            <div class="guide-message">
              <span class="guide-avatar" aria-hidden="true">G!</span><div>
                <strong>Your guide</strong><p>
                  What have you worked with so far? Tell me about your skills, a project, or something you're just starting to learn.
                </p><p class="message-note">
                  Use your own words. You can review every suggested skill before saving it.
                </p>
              </div>
            </div>
            <.link navigate={~p"/roadmap"} class="workspace-artifact" id="roadmap-artifact"><span class="artifact-icon"><.icon
              name="hero-map"
              class="size-6"
            /></span><span><strong>{if @learning_path,
              do: @learning_path.title,
              else: "Explore your learning workspace"}</strong><small>{if @learning_path,
              do: "Open saved roadmap",
              else: "Try the sample roadmap and classroom · AI disconnected"}</small></span><.icon
              name="hero-arrow-up-right"
              class="size-5"
            /></.link>
            <div id="requests" phx-update="stream">
              <article
                :for={{dom_id, request} <- @streams.requests}
                id={dom_id}
                class="conversation-turn"
              >
                <div class="learner-message">
                  <strong>You</strong><p>{request.context["text"]}</p>
                </div>
                <div class="guide-message">
                  <span class="guide-avatar" aria-hidden="true">G!</span><div>
                    <strong>Your guide</strong>
                    <%= case request.status do %>
                      <% "ready" -> %>
                        <p class="agent-content">{request.result["question"]}</p>
                        <div class="skill-suggestions">
                          <button
                            :for={{skill, i} <- Enum.with_index(request.result["skills"])}
                            type="button"
                            phx-click="use_suggestion"
                            phx-value-request={request.id}
                            phx-value-index={i}
                          >{skill["name"]}<.icon name="hero-plus-small" class="size-4" /></button>
                        </div>
                        <p class="message-note">
                          Suggested skills · select to add to your draft. Level stays unconfirmed.
                        </p>
                      <% "failed" -> %>
                        <p role="status">
                          <%= if request.error_category == "disabled" do %>
                            Your message is saved. Live AI is not connected in this preview. You can add and confirm your skills in the profile panel.
                          <% else %>
                            Your message is saved, but your guide couldn't respond. Add your skills manually in the profile panel, or try again.
                          <% end %>
                        </p>
                        <button
                          class="text-action"
                          type="button"
                          phx-click="retry"
                          phx-value-id={request.id}
                          disabled={@busy || request.error_category == "disabled"}
                        >{if request.error_category == "disabled",
                          do: "AI connection pending",
                          else: "Try again"}</button>
                      <% _ -> %>
                        <p role="status">Your message is saved. Your guide is working…</p>
                    <% end %>
                  </div>
                </div>
              </article>
            </div>
          </div>
          <.form
            for={@discovery_form}
            id="discovery-form"
            phx-hook="SavedForm"
            phx-submit="send"
            class="conversation-composer"
          >
            <.input
              field={@discovery_form[:text]}
              type="textarea"
              label="Message your guide"
              placeholder="For example: I've built a few projects with Postgres…"
              maxlength="20000"
              required
            />
            <div>
              <span>Only sent messages are saved.</span><.button
                disabled={@busy}
                phx-disable-with="Sending…"
              >Send message <.icon name="hero-arrow-up" class="size-4" /></.button>
            </div>
          </.form>
        </section>
        <aside
          id="learning-board"
          class="profile-pane learning-board"
          aria-labelledby="board-title"
          hidden={@panel == "profile"}
          data-lenis-prevent
        >
          <header>
            <h2 id="board-title">Learning board</h2><span>Saved items</span>
          </header>
          <section
            :if={@learning_progress && (@learning_progress.current || @learning_progress.next)}
            class="board-resume"
          >
            <.icon name="hero-play-circle" class="size-7" />
            <h3>Pick up where you left off.</h3>
            <p>{(@learning_progress.current || @learning_progress.next)["title"]}</p>
            <.link
              id="board-resume"
              navigate={
                ~p"/learn/#{@learning_path.id}/#{(@learning_progress.current || @learning_progress.next)["key"]}"
              }
              class="learning-button"
            >Resume learning <.icon name="hero-arrow-right" class="size-4" /></.link>
          </section>
          <section
            :if={@learning_progress && @learning_progress.completed == @learning_progress.total}
            class="board-resume"
            id="board-finished"
          >
            <.icon name="hero-check-circle" class="size-7" /><h3>Every step, accounted for.</h3>
            <p>
              You've marked this path complete. Revisit your evidence or choose what to learn next.
            </p>
            <.link navigate={~p"/progress?path_id=#{@learning_path.id}"} class="learning-button">Review your work</.link>
          </section>
          <section class="board-section">
            <h3>Your goal</h3><.link navigate={~p"/gaps"} class="text-action">Choose goal & review gaps</.link><p>
              {cond do
                @selected_goal -> @selected_goal.title
                @profile && @profile.goal != "" -> @profile.goal
                true -> "No confirmed goal yet"
              end}
            </p><p class="message-note">
              Your confirmed intent. AI goal suggestions will come when connected.
            </p>
          </section>
          <section class="board-section">
            <h3>Skill profile</h3><p>
              {if @profile,
                do:
                  "#{length(@profile.skills)} confirmed #{if length(@profile.skills) == 1, do: "skill", else: "skills"}",
                else: "No confirmed profile yet"}
            </p><ul class="board-skills">
              <li :for={skill <- if(@profile, do: @profile.skills, else: [])}>
                {skill["name"]}<span>{skill["level"]}</span>
              </li>
            </ul><button class="text-action" phx-click="show_panel" phx-value-panel="profile">Review your profile</button>
          </section>
          <section class="board-section">
            <h3>Learning path</h3>
            <%= if @learning_path do %>
              <.link navigate={~p"/roadmap/#{@learning_path.id}"} class="board-path"><.icon
                name="hero-map"
                class="size-5"
              /><span>{@learning_path.title}<small>{if @learning_path.source == "preview",
                do: "Authored sample · AI disconnected",
                else: "Manual path · AI disconnected"}</small></span><.icon
                name="hero-arrow-up-right"
                class="size-4"
              /></.link>
              <%= if @learning_progress do %>
                <p id="board-progress">
                  {@learning_progress.completed} of {@learning_progress.total} steps complete
                </p>
                <.link navigate={~p"/progress"} class="text-action">View progress</.link>
              <% else %>
                <p class="message-note">Draft · review and accept before learning.</p>
              <% end %>
            <% else %>
              <p class="message-note">
                Add your goal and requirements to build a manual path, or explore the labelled sample. AI personalization remains disconnected.
              </p><.link navigate={~p"/goals"} class="text-action">Set your goal</.link><.link
                navigate={~p"/roadmap"}
                class="text-action"
              >Explore sample path</.link>
            <% end %>
          </section>
        </aside>
        <aside
          id="profile-panel"
          class="profile-pane"
          aria-labelledby="profile-title"
          hidden={@panel != "profile"}
          data-lenis-prevent
        >
          <header>
            <h2 id="profile-title">Your skill profile</h2><span role="status">{if @dirty,
              do: "Unsaved changes",
              else: if(@profile, do: "Saved", else: "Draft")}</span>
          </header>
          <p>
            Review suggestions here, or add a skill yourself. You can keep working here if AI is unavailable.
          </p>
          <ul id="profile-skills" class="profile-skill-list">
            <li :for={{skill, i} <- Enum.with_index(@skills)}>
              <div>
                <strong>{skill["name"]}</strong>
                <.form
                  for={%{}}
                  id={"level-form-#{i}"}
                  phx-change="change_level"
                  class="skill-level-form"
                >
                  <input type="hidden" name="index" value={i} />
                  <.input
                    id={"skill-level-#{i}"}
                    name="level"
                    value={skill["level"]}
                    type="select"
                    label={"Level for #{skill["name"]}"}
                    options={[
                      {"Not sure yet", "unknown"},
                      {"Beginner", "beginner"},
                      {"Intermediate", "intermediate"},
                      {"Advanced", "advanced"}
                    ]}
                  />
                </.form><small>{skill["level"]} · {if skill["skill_id"],
                  do: "taxonomy",
                  else: "custom"}</small>
              </div><button
                type="button"
                phx-click="remove_skill"
                phx-value-index={i}
                aria-label={"Remove #{skill["name"]}"}
              ><.icon name="hero-x-mark" class="size-4" /></button>
            </li>
          </ul>
          <p :if={@skills == []} class="profile-empty">No skills added yet.</p>
          <.form
            for={@skill_form}
            id="skill-form"
            phx-hook="SavedForm"
            phx-submit="add_skill"
            phx-change="search"
          >
            <.input
              field={@skill_form[:name]}
              label="Add or search skills"
              required
              maxlength="120"
              phx-debounce="250"
            />
            <div class="skill-suggestions">
              <button
                :for={skill <- @matches}
                type="button"
                phx-click="add_taxonomy"
                phx-value-id={skill["id"]}
              >{skill["name"]}</button>
            </div>
            <.input
              field={@skill_form[:level]}
              type="select"
              label="Your level"
              options={[
                {"Not sure yet", "unknown"},
                {"Beginner", "beginner"},
                {"Intermediate", "intermediate"},
                {"Advanced", "advanced"}
              ]}
            />
            <.button class="secondary-action">Add skill</.button>
          </.form>
          <.form
            for={@profile_form}
            id="profile-form"
            phx-submit="confirm_profile"
            phx-change="profile_changed"
          >
            <.input
              field={@profile_form[:experience]}
              type="textarea"
              label="Your experience"
              maxlength="3000"
              placeholder="What have you tried or built?"
            />
            <.input
              field={@profile_form[:goal]}
              type="textarea"
              label="Your goal or interests"
              maxlength="2000"
              placeholder="A role, a project, a new stack—or still exploring."
            />
            <.button phx-disable-with="Saving…">Confirm profile</.button>
          </.form>
          <p class="message-note">Your profile stays available when your guide is offline.</p>
        </aside>
      </div>
    </Layouts.app>
    """
  end
end
