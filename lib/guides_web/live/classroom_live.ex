defmodule GuidesWeb.ClassroomLive do
  use GuidesWeb, :live_view

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <h1>Your classroom</h1><p>Lesson screens are being added in the next milestone.</p><.link navigate={
        ~p"/roadmap"
      }>Back to your path</.link>
    </Layouts.app>
    """
  end
end
