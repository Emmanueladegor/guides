defmodule GuidesWeb.LandingLive do
  use GuidesWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, page_title: "Know your next step", demo: "conversation")}
  end

  def handle_event("tour", %{"screen" => screen}, socket)
      when screen in ["conversation", "roadmap", "classroom", "progress"] do
    {:noreply, assign(socket, demo: screen)}
  end
end
