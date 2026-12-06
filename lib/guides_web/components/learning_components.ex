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
      <.link navigate={~p"/continue"} aria-current={@active == "learn" && "page"}><.icon
        name="hero-book-open"
        class="size-5"
      />Learn</.link>
      <.link navigate={~p"/roadmap"} aria-current={@active == "roadmap" && "page"}><.icon
        name="hero-map"
        class="size-5"
      />My path</.link>
      <.link navigate={~p"/progress"} aria-current={@active == "progress" && "page"}><.icon
        name="hero-chart-bar"
        class="size-5"
      />Progress</.link>
      <details class="plan-tools">
        <summary>
          <.icon name="hero-adjustments-horizontal" class="size-5" /><span>Edit my plan</span>
        </summary>
        <.link navigate={~p"/start"}>Guided setup</.link>
        <%= for {panel, label} <- [{"conversation", "Ask your guide"}, {"profile", "Skill profile"}, {"board", "Saved learning"}] do %>
          <button
            :if={@workspace}
            type="button"
            id={"show-#{panel}"}
            phx-click="show_panel"
            phx-value-panel={panel}
            aria-pressed={@active == panel}
          >{label}</button>
          <.link :if={!@workspace} navigate={~p"/workspace?panel=#{panel}"}>{label}</.link>
        <% end %>
        <.link navigate={~p"/gaps"}>Goals & gaps</.link>
        <.link navigate={~p"/learning-settings"}>Learning pace</.link>
      </details>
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
