defmodule Guides.SkillInputTest do
  use ExUnit.Case, async: true
  alias Guides.AI.{SkillInput, Validator}

  test "contact details are removed without losing numbered platforms or later CV sections" do
    input = "QA qa@example.test +2348012345678 https://example.test/cv Microsoft 365 Dynamics 365"
    result = SkillInput.redact(input)
    refute result =~ "qa@example.test"
    refute result =~ "2348012345678"
    refute result =~ "https://"
    assert result =~ "Microsoft 365 Dynamics 365"
  end

  test "model output containing contact details never becomes a skill" do
    skills =
      for name <- ["+2348012345678", "qa@example.test", "Microsoft 365", "Microsoft 365"] do
        %{"name" => name, "original" => name, "skill_id" => nil, "level" => "unknown"}
      end

    assert {:ok, result} =
             Validator.validate(
               "discover_skills",
               %{"question" => "Your skills", "skills" => skills},
               %{"text" => "Microsoft 365"}
             )

    assert Enum.map(result["skills"], & &1["name"]) == ["Microsoft 365"]
  end
end
