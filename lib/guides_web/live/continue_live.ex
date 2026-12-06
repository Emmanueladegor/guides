defmodule GuidesWeb.ContinueLive do
  use GuidesWeb, :live_view

  def mount(_, _, socket) do
    scope = socket.assigns.current_scope

    target =
      case Guides.Learning.current_path(scope) do
        %{selected: true} = path ->
          case Guides.Learning.progress(scope, path.id) do
            {:ok, progress} ->
              step = progress.current || progress.next
              if step, do: ~p"/learn/#{path.id}/#{step["key"]}", else: ~p"/progress"

            _ ->
              ~p"/roadmap"
          end

        _ ->
          ~p"/start"
      end

    {:ok, push_navigate(socket, to: target)}
  end

  def render(assigns), do: ~H"<Layouts.app flash={@flash} current_scope={@current_scope}>
  <p>Opening your learning…</p>
</Layouts.app>"
end
