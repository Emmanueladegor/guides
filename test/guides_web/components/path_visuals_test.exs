defmodule GuidesWeb.PathVisualsTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest

  test "foundation is checked and reopening a lesson removes its completion check" do
    for done <- [true, false] do
      html =
        render_component(&GuidesWeb.PathVisuals.route/1,
          id: "route",
          steps: [%{"key" => "a", "title" => "RAG", "minutes" => 30, "done" => done}]
        )

      assert html =~ "Foundation confirmed"
      assert html =~ "route-origin is-done"
      assert html =~ "route-stop is-done" == done
    end
  end

  test "comparison distinguishes taxonomy provenance and unknown proficiency" do
    html =
      render_component(&GuidesWeb.PathVisuals.comparison/1,
        id: "comparison",
        gaps: [
          %{
            requirement: %{"name" => "RAG", "skill_id" => 1319, "level" => "intermediate"},
            current: "unknown",
            status: :confirm
          },
          %{
            requirement: %{"name" => "My framework", "skill_id" => nil, "level" => "beginner"},
            current: nil,
            status: :missing
          }
        ]
      )

    assert html =~ "Starter graph · #1319"
    assert html =~ "Custom skill"
    assert html =~ "Confirm your level"
    assert html =~ "Not listed"
  end

  test "route distinguishes completion, current work, upcoming work and destination" do
    html =
      render_component(&GuidesWeb.PathVisuals.route/1,
        id: "test-route",
        current: "b",
        steps: [
          %{"key" => "a", "title" => "Foundation", "minutes" => 20, "done" => true},
          %{"key" => "b", "title" => "RAG", "minutes" => 30, "done" => false},
          %{"key" => "c", "title" => "Evaluation", "minutes" => 40, "done" => false}
        ]
      )

    assert html =~ "Done"
    assert html =~ "You are here"
    assert html =~ "Upcoming"
    assert html =~ "hero-flag"
    assert html =~ "Self" or html =~ "self-reported"
  end

  test "proposals never claim completed work and videos have safe curated embeds" do
    html =
      render_component(&GuidesWeb.PathVisuals.route/1,
        id: "proposal",
        proposed: true,
        steps: [%{"name" => "RAG", "minutes" => 30}]
      )

    assert html =~ "GAPS TO BRIDGE"
    assert html =~ "Proposed gap"
    refute html =~ "You are here"
    video = render_component(&GuidesWeb.PathVisuals.video/1, topic: "RAG")
    assert video =~ "https://www.youtube-nocookie.com/embed/T-D1OfcDW1M"
    assert video =~ "IBM Technology"
    assert video =~ "Watch on YouTube"
    refute render_component(&GuidesWeb.PathVisuals.video/1, topic: "Unknown") =~ "iframe"
  end
end
