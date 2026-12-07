defmodule GuidesWeb.PathVisualsTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest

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
