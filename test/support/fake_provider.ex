defmodule Guides.FakeProvider do
  def generate("discover_skills", %{"text" => "timeout"}, _opts), do: {:error, :timeout}

  def generate("discover_skills", %{"text" => "invalid"}, _opts),
    do: {:ok, %{"unexpected" => true}, %{}}

  def generate("discover_skills", _context, _opts) do
    {:ok,
     %{
       "question" => "How have you used SQL?",
       "skills" => [
         %{"name" => "SQL", "original" => "SQL", "skill_id" => 92, "level" => "unknown"}
       ]
     }, %{}}
  end
end
