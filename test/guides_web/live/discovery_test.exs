defmodule GuidesWeb.DiscoveryTest do
  use GuidesWeb.ConnCase, async: false
  import Phoenix.LiveViewTest
  alias Guides.{AI, Profiles, Accounts.Scope}
  setup :register_and_log_in_user

  test "conversation survives refresh and failed AI exposes manual fallback", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/workspace")
    view |> form("#discovery-form", discovery: %{text: "I use Postgres"}) |> render_submit()
    [request] = AI.list_requests(Scope.for_user(user))

    request
    |> Ecto.Changeset.change(status: "failed", error_category: "not_configured")
    |> Guides.Repo.update!()

    send(view.pid, {:agent_request_updated, request.id})
    assert render(view) =~ "Your message is saved"
    {:ok, resumed, _} = live(conn, "/workspace")
    assert has_element?(resumed, "#requests", "I use Postgres")
    assert has_element?(resumed, "#profile-form")
  end

  test "manual custom skill confirmation persists and remains owner scoped", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, "/workspace")

    view
    |> form("#skill-form", skill: %{name: "Custom workflow tool", level: "beginner"})
    |> render_submit()

    view
    |> form("#profile-form",
      profile: %{experience: "Learning my first stack", goal: "Build a tool"}
    )
    |> render_submit()

    assert Profiles.get(Scope.for_user(user)).goal == "Build a tool"
    {:ok, resumed, _} = live(conn, "/workspace")
    assert has_element?(resumed, "#profile-skills", "Custom workflow tool")
  end

  test "AI suggestions require explicit profile confirmation", %{conn: conn, user: user} do
    scope = Scope.for_user(user)

    {:ok, request} =
      AI.request(scope, "discover_skills", %{"text" => "I use SQL"}, "suggestion-test")

    request
    |> Ecto.Changeset.change(
      status: "ready",
      result: %{
        "question" => "How have you used SQL?",
        "skills" => [
          %{"name" => "SQL", "original" => "SQL", "skill_id" => 92, "level" => "advanced"}
        ]
      }
    )
    |> Guides.Repo.update!()

    {:ok, view, _} = live(conn, "/workspace")
    view |> element("button[phx-click=use_suggestion]") |> render_click()
    assert Profiles.get(scope) == nil
    assert has_element?(view, "#profile-skills", "unknown")

    view
    |> form("#profile-form", profile: %{experience: "Still learning", goal: "An API"})
    |> render_submit()

    assert hd(Profiles.get(scope).skills)["level"] == "unknown"
  end

  test "confirmed skill level can be corrected", %{conn: conn, user: user} do
    {:ok, view, _} = live(conn, "/workspace")
    view |> form("#skill-form", skill: %{name: "SQL", level: "unknown"}) |> render_submit()
    view |> form("#level-form-0", level: "intermediate") |> render_change()
    view |> form("#profile-form", profile: %{experience: "", goal: ""}) |> render_submit()
    assert hd(Profiles.get(Scope.for_user(user)).skills)["level"] == "intermediate"
  end
end
