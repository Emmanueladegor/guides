defmodule Guides.LessonVideosTest do
  use ExUnit.Case, async: true

  test "matches curated resources to a lesson without inventing unknown videos" do
    assert Guides.LessonVideos.for_topic("RAG").id == "T-D1OfcDW1M"
    assert Guides.LessonVideos.for_topic("OpenAI API").id == "Yjy837dDvOY"
    assert Guides.LessonVideos.for_topic("AI Engineering").publisher == "freeCodeCamp.org"
    assert Guides.LessonVideos.for_topic("Elixir pattern matching") == nil
    assert Guides.LessonVideos.for_topic("Storage") == nil
  end
end
