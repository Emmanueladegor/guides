defmodule GuidesWeb.LearningComponents do
  use GuidesWeb, :html
  attr :active, :string, required: true
  attr :workspace, :boolean, default: false

  def navigation(assigns) do
    ~H"""
    <nav
      class="workspace-nav"
      aria-label="Learning workspace"
      id={if @workspace, do: "workspace-navigation", else: "learning-navigation"}
      phx-hook="WorkspaceNavigation"
    >
      <.sidebar_toggle />
      <span class="nav-group-label">Your workspace</span>
      <%= for {panel, label, icon} <- [{"conversation", "Conversation", "hero-chat-bubble-left-right"}, {"board", "Learning board", "hero-squares-2x2"}] do %>
        <button
          :if={@workspace}
          type="button"
          id={"show-#{panel}"}
          phx-click="show_panel"
          phx-value-panel={panel}
          aria-label={if panel == "conversation", do: "Show conversation", else: label}
          aria-pressed={@active == panel}
        ><.icon name={icon} class="size-5" />{label}</button>
        <.link
          :if={!@workspace}
          navigate={~p"/workspace?panel=#{panel}"}
          aria-current={@active == panel && "page"}
        >
          <.icon name={icon} class="size-5" />{label}
        </.link>
      <% end %>
      <span class="nav-group-label">Your learning</span>
      <button
        :if={@workspace}
        type="button"
        id="show-profile"
        phx-click="show_panel"
        phx-value-panel="profile"
        aria-pressed={@active == "profile"}
      ><.icon name="hero-user-circle" class="size-5" />Skill profile</button>
      <.link :if={!@workspace} navigate={~p"/workspace?panel=profile"}><.icon
        name="hero-user-circle"
        class="size-5"
      />Skill profile</.link>
      <.link navigate={~p"/gaps"} aria-current={@active == "goals" && "page"}><.icon
        name="hero-adjustments-horizontal"
        class="size-5"
      />Goals & gaps</.link>
      <.link navigate={~p"/roadmap"} aria-current={@active == "roadmap" && "page"}><.icon
        name="hero-map"
        class="size-5"
      />Learning path</.link>
      <.link navigate={~p"/progress"} aria-current={@active == "progress" && "page"}><.icon
        name="hero-chart-bar"
        class="size-5"
      />Progress</.link>
      <span class="nav-group-label nav-preferences">Preferences</span>
      <.link navigate={~p"/learning-settings"} aria-current={@active == "pace" && "page"}><.icon
        name="hero-clock"
        class="size-5"
      />Learning pace</.link>
      <.link navigate={~p"/users/settings"}><.icon name="hero-cog-6-tooth" class="size-5" />Account settings</.link>
    </nav>
    """
  end

  def sidebar_toggle(assigns) do
    ~H"""
    <button
      type="button"
      data-sidebar-toggle
      aria-label="Collapse sidebar"
      aria-expanded="true"
      class="sidebar-toggle"
    ><.icon name="hero-bars-3" class="size-5" /><span>Workspace</span></button>
    """
  end

  attr :id, :string, required: true
  attr :minutes, :integer, required: true
  attr :preference, :any, required: true

  def pace_summary(assigns) do
    assigns =
      assign(
        assigns,
        :estimate,
        Guides.StudyPreferences.estimate(assigns.minutes, assigns.preference)
      )

    ~H"""
    <div id={@id} class="pace-summary">
      <%= if @estimate do %>
        <strong :if={@minutes > 0}>About {@estimate.sessions} {if @estimate.sessions == 1,
          do: "session",
          else: "sessions"} · {@estimate.weeks} {if @estimate.weeks == 1, do: "week", else: "weeks"} at your pace</strong>
        <strong :if={@minutes == 0}>No remaining study time on this path</strong>
        <p>
          {@preference.session_minutes} min per session · {@preference.days_per_week} study days per week
        </p>
        <small>Approximate effort, not a finish date. Longer steps may span sessions.</small>
        <.link navigate={~p"/learning-settings"} class="text-action">Adjust learning pace</.link>
      <% else %>
        <strong>What fits your week?</strong>
        <p>Save your study time to see an approximate session plan.</p>
        <.link navigate={~p"/learning-settings"} class="text-action">Set learning pace</.link>
      <% end %>
    </div>
    """
  end
end
