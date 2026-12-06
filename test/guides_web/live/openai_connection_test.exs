defmodule GuidesWeb.OpenAIConnectionTest do
  use GuidesWeb.ConnCase, async: false
  import Phoenix.LiveViewTest
  setup :register_and_log_in_user

  test "enabled discovery identifies its scope and can retry previously disabled messages", %{
    conn: conn,
    user: user
  } do
    previous = Application.get_env(:guides, :ai_provider)
    Application.put_env(:guides, :ai_provider, Guides.AI.OpenAIProvider)
    on_exit(fn -> Application.put_env(:guides, :ai_provider, previous) end)

    {:ok, request} =
      Guides.AI.request(
        Guides.Accounts.Scope.for_user(user),
        "discover_skills",
        %{"text" => "I know SQL"},
        "connection-test"
      )

    request
    |> Ecto.Changeset.change(status: "failed", error_category: "disabled")
    |> Guides.Repo.update!()

    {:ok, view, _} = live(conn, "/workspace")
    assert has_element?(view, "#conversation-title + p", "OpenAI skill discovery enabled")
    assert has_element?(view, "button[phx-click=retry]:not([disabled])", "Try again")
  end
end
