defmodule Guides.Learning.ProgressReport do
  @moduledoc "Plain-text learning evidence summary. Completion and assessment remain distinct."

  def render(summary) do
    next = summary.current || summary.next
    evidence = Enum.count(summary.history, &(&1.kind == "evidence"))
    quizzes = Enum.count(summary.history, &(&1.kind == "quiz"))

    steps =
      Enum.map_join(summary.steps, "\n", fn step ->
        state = if step["done"], do: "Done (self-reported)", else: "To practice"

        "- #{step["title"]}: #{state}; #{step["minutes"]} min\n  Completion criterion: #{step["criteria"]}"
      end)

    """
    Gu!des learning progress
    Goal: #{summary.path.goal}
    Path version: #{summary.version.number}
    Source: #{source(summary.path.source)}
    Progress: #{summary.completed} of #{summary.total} steps complete
    Self-reported completion, not certification or AI-verified mastery.
    Estimated remaining practice: #{summary.remaining_minutes} minutes
    Next: #{if next, do: next["title"], else: "Review your completed work"}

    #{steps}

    Saved exercises: #{evidence} (not automatically reviewed)
    Quiz attempts: #{quizzes} (attempts, not a completion count)
    Earlier completions excluded from this version: #{summary.archived_completions}
    Saved work stays in your account when steps or completion criteria change.
    """
  end

  def source("ai"), do: "AI-assisted"
  def source("preview"), do: "Sample"
  def source(_), do: "Manual"
end
