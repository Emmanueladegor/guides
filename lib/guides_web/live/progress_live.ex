defmodule GuidesWeb.ProgressLive do
  use GuidesWeb, :live_view

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <h1>Your progress</h1><p>Progress tracking is being added in the next milestone.</p><.link navigate={
        ~p"/roadmap"
      }>Open your path</.link>
    </Layouts.app>
    """
  end
end
