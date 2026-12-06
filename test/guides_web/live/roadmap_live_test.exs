defmodule GuidesWeb.RoadmapLiveTest do
  use GuidesWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Guides.{Learning, Accounts.Scope}
  setup :register_and_log_in_user

  test "preview is opt-in, opens as draft, then accepts explicitly", %{conn: conn, user: user} do
    {:ok, view, _} = live(conn, "/roadmap")
    assert has_element?(view, "#preview-path", "Explore sample path")
    assert Learning.current_path(Scope.for_user(user)) == nil
    view |> element("#preview-path") |> render_click()
    path = Learning.current_path(Scope.for_user(user))
    {:ok, roadmap, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(roadmap, "#path-source", "Sample path")
    assert has_element?(roadmap, "#path-total", "70")
    assert path.active_version == nil
    roadmap |> element("#accept-path") |> render_click()
    assert Learning.current_path(Scope.for_user(user)).active_version == 1
    assert has_element?(roadmap, "#accepted-path")
  end

  test "accepted roadmap shows the next lesson and honest completion status", %{
    conn: conn,
    user: user
  } do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, data} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, data.version.id, 0)

    {:ok, _} =
      Learning.complete_step(scope, path.id, "values-and-functions", %{
        client_id: "orientation",
        expected_version: 1
      })

    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(view, "#roadmap-resume", "1 of 3 steps complete")
    assert has_element?(view, "#steps-values-and-functions", "Completed · self-reported")

    assert has_element?(
             view,
             "#learning-navigation a[href='/workspace?panel=board']",
             "Learning board"
           )

    assert has_element?(view, "#roadmap-resume a", "Continue learning")
  end

  test "manual revision is reviewed before activation and changed criteria reset completion", %{
    conn: conn,
    user: user
  } do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    path = Guides.Repo.update!(Ecto.Changeset.change(path, source: "manual"))
    {:ok, %{version: version}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, version.id, 0)

    {:ok, _} =
      Learning.complete_step(scope, path.id, "values-and-functions", %{
        client_id: "done",
        expected_version: 1
      })

    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    view |> element("#edit-path") |> render_click()
    view |> element("#cancel-path-edit") |> render_click()
    refute has_element?(view, "#path-edit-form")
    view |> element("#edit-path") |> render_click()

    view
    |> form("#path-edit-form",
      revision: %{
        "values-and-functions" => %{
          "minutes" => "35",
          "criteria" => "Explain and demonstrate immutable bindings"
        }
      }
    )
    |> render_submit()

    assert has_element?(view, "#revision-preview", "criteria changed")
    refute has_element?(view, "#roadmap-resume")
    {:ok, active} = Learning.active_path(scope, path.id)
    assert active.version.number == 1
    view |> element("#accept-path") |> render_click()
    {:ok, progress} = Learning.progress(scope, path.id)
    assert progress.completed == 0
    assert progress.total == 3
  end

  test "manual editor rejects invalid estimates and stale revisions", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    Guides.Repo.update!(Ecto.Changeset.change(path, source: "manual"))
    {:ok, data} = Learning.get_path(scope, path.id)
    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    view |> element("#edit-path") |> render_click()

    view
    |> form("#path-edit-form", revision: %{"values-and-functions" => %{"minutes" => "0"}})
    |> render_submit()

    assert render(view) =~ "Use 1–600 minutes"
    {:ok, unchanged} = Learning.get_path(scope, path.id)
    assert unchanged.version.number == 1
    {:ok, _} = Learning.draft_revision(scope, path.id, data.version.steps, data.path.revision)

    view
    |> form("#path-edit-form", revision: %{"values-and-functions" => %{"minutes" => "35"}})
    |> render_submit()

    assert render(view) =~ "changed in another session"
  end

  test "foreign roadmap is unavailable", %{conn: conn} do
    {:ok, path} = Learning.create_preview(Guides.AccountsFixtures.user_scope_fixture())
    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    assert has_element?(view, "#path-unavailable")
    refute render(view) =~ path.title
  end

  test "accepting a revision resumes the first unfinished step", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)

    {:ok, _} =
      Learning.complete_step(scope, path.id, "values-and-functions", %{
        client_id: "first",
        expected_version: 1
      })

    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")
    view |> element("#shorter-path") |> render_click()
    assert has_element?(view, "#revision-preview", "removes 1")
    view |> element("#accept-path") |> render_click()

    assert has_element?(
             view,
             "a[href='/learn/#{path.id}/pattern-matching']",
             "Continue to classroom"
           )
  end

  test "resume preserves an unfinished lesson opened out of order", %{conn: conn, user: user} do
    scope = Scope.for_user(user)
    {:ok, path} = Learning.create_preview(scope)
    {:ok, %{version: v}} = Learning.get_path(scope, path.id)
    {:ok, _} = Learning.accept_path(scope, path.id, v.id, 0)
    {:ok, _} = Learning.open_lesson(scope, path.id, "pattern-matching")
    {:ok, view, _} = live(conn, "/roadmap/#{path.id}")

    assert has_element?(
             view,
             "a[href='/learn/#{path.id}/pattern-matching']",
             "Continue to classroom"
           )
  end
end
