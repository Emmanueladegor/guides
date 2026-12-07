defmodule Guides.LessonVideos do
  @moduledoc "Curated supplementary videos, verified against publisher pages. No generated URLs."
  def for_topic(topic) when is_binary(topic) do
    cond do
      Regex.match?(~r/\brag\b|retrieval.augmented/i, topic) ->
        %{
          id: "T-D1OfcDW1M",
          title: "What is Retrieval-Augmented Generation (RAG)?",
          publisher: "IBM Technology",
          note: "A conceptual introduction to retrieval and grounded answers."
        }

      Regex.match?(~r/\bopenai\b|\bai engineering\b/i, topic) ->
        %{
          id: "Yjy837dDvOY",
          title: "AI Engineering with OpenAI and JavaScript",
          publisher: "freeCodeCamp.org",
          note:
            "Optional extended course from 2024. API examples may differ from current documentation; video time is additional to your practice estimate."
        }

      true ->
        nil
    end
  end
end
