defmodule Guides.Learning.PreviewContent do
  @moduledoc "Authored demonstration lessons; never substituted for personalized generation."
  def lesson("values-and-functions") do
    {%{
       "explanation" =>
         "In Elixir, a function takes values and returns a value. Data is immutable: computing a new value does not modify the original one. You can rebind a variable name, but that is different from changing the value itself. A pure function returns the same result for the same input and has no observable side effects.",
       "code" =>
         "defmodule Practice do\n  def double(number), do: number * 2\nend\n\noriginal = 4\nresult = Practice.double(original)\n# result is 8; original is still 4",
       "walkthrough" =>
         "Practice.double/1 accepts one argument. The multiplication expression becomes the return value; no explicit return keyword is needed. The original binding still refers to 4 after the function call.",
       "exercise" =>
         "In your own editor or IEx, write triple/1. Try it with 0, a positive number and a negative number. Paste your function and explain whether the original input changes.",
       "quiz" => [
         %{
           "id" => "q1",
           "question" => "After Practice.double(original), what happens to original?",
           "options" => [
             %{"id" => "a", "label" => "It becomes 8"},
             %{"id" => "b", "label" => "It remains 4"},
             %{"id" => "c", "label" => "It is deleted"}
           ]
         }
       ]
     },
     %{
       "q1" => %{
         "answer" => "b",
         "explanation" =>
           "The function returns a new value. Calling it does not change the value bound to original."
       }
     }}
  end

  def lesson("pattern-matching") do
    {%{
       "explanation" =>
         "Pattern matching checks whether a value has an expected shape and binds names to parts of it. A tuple such as {:ok, 42} communicates both the outcome and its value. Separate function clauses can describe how to handle each shape. Clause order matters: Elixir uses the first matching clause.",
       "code" =>
         "defmodule Result do\n  def describe({:ok, value}), do: \"Value: \#{inspect(value)}\"\n  def describe({:error, reason}), do: \"Error: \#{inspect(reason)}\"\nend\n\nResult.describe({:ok, 42})\nResult.describe({:error, :missing})",
       "walkthrough" =>
         "The atom in the first tuple position selects a clause. Only the matching clause runs. A value that matches neither clause raises a function-clause error, so the shapes you promise to handle should be explicit.",
       "exercise" =>
         "Write unwrap/1 that returns the value from {:ok, value} and returns :unavailable for {:error, reason}. Try both shapes. Explain what would happen with an unsupported input.",
       "quiz" => [
         %{
           "id" => "q1",
           "question" => "Which clause matches {:error, :missing}?",
           "options" => [
             %{"id" => "a", "label" => "The {:ok, value} clause"},
             %{"id" => "b", "label" => "The {:error, reason} clause"},
             %{"id" => "c", "label" => "Both clauses run"}
           ]
         }
       ]
     },
     %{
       "q1" => %{
         "answer" => "b",
         "explanation" =>
           "The :error atom matches the second clause; reason is bound to :missing."
       }
     }}
  end

  def lesson("pipelines-and-tests") do
    {%{
       "explanation" =>
         "The pipe operator sends the result on its left into the first argument of the call on its right. A pipeline makes a sequence of transformations readable from top to bottom. ExUnit assertions let you check the result you expect; seeing a passing test is evidence about that behavior, not proof that every case is correct.",
       "code" =>
         "[1, 2, 3]\n|> Enum.map(fn number -> number * 2 end)\n|> Enum.sum()\n# 12\n\n# In a Mix project's test file:\ndefmodule PipelineTest do\n  use ExUnit.Case\n  test \"doubles then sums\" do\n    result = [1, 2, 3] |> Enum.map(&(&1 * 2)) |> Enum.sum()\n    assert result == 12\n  end\nend",
       "walkthrough" =>
         "Enum.map creates [2, 4, 6]. Enum.sum consumes that list and returns 12. The assertion compares the actual result with the expected result. Run mix test in the project to execute it.",
       "exercise" =>
         "Build a pipeline that keeps positive numbers, doubles them, then sums the result. Add tests for a mixed list and an empty list. Paste your code and describe what you actually ran.",
       "quiz" => [
         %{
           "id" => "q1",
           "question" => "Where does the pipe operator insert its left-hand value?",
           "options" => [
             %{"id" => "a", "label" => "As the final argument"},
             %{"id" => "b", "label" => "As the first argument"},
             %{"id" => "c", "label" => "It replaces the entire function"}
           ]
         }
       ]
     },
     %{
       "q1" => %{
         "answer" => "b",
         "explanation" => "value |> function(other) is equivalent to function(value, other)."
       }
     }}
  end

  def lesson(_), do: nil
end
