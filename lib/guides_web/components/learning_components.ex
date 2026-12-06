defmodule GuidesWeb.LearningComponents do
  use GuidesWeb, :html
  attr :active, :string, required: true

  def navigation(assigns) do
    ~H"""
    <nav class="workspace-nav" aria-label="Learning workspace">
      <.link navigate={~p"/workspace"} aria-current={@active == "conversation" && "page"}><.icon
        name="hero-chat-bubble-left-right"
        class="size-4"
      /> Conversation</.link>
      <.link navigate={~p"/gaps"} aria-current={@active == "goals" && "page"}><.icon
        name="hero-adjustments-horizontal"
        class="size-4"
      /> Goals & gaps</.link>
      <.link navigate={~p"/roadmap"} aria-current={@active == "roadmap" && "page"}><.icon
        name="hero-map"
        class="size-4"
      /> Learning path</.link>
      <.link navigate={~p"/progress"} aria-current={@active == "progress" && "page"}><.icon
        name="hero-chart-bar"
        class="size-4"
      /> Progress</.link>
      <.link navigate={~p"/workspace?panel=profile"}><.icon name="hero-user-circle" class="size-4" />
      Skill profile</.link>
      <.link navigate={~p"/users/settings"}><.icon name="hero-cog-6-tooth" class="size-4" /> Settings</.link>
      <p class="workspace-nav-note">One next step.<br />At your own pace.</p>
    </nav>
    """
  end
end
