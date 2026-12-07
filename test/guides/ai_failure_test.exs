defmodule Guides.AIFailureTest do
  use ExUnit.Case, async: true
  alias Guides.AI.Failure

  test "configuration and provider failures give actionable explanations without raw errors" do
    assert Failure.message("not_configured") =~ "set the API key and model"
    assert Failure.message("authentication") =~ "check the API key"
    assert Failure.message("invalid_output") =~ "Nothing from that response was applied"
    assert Failure.message("budget_exhausted") =~ "Saved learning remains available"
    refute Failure.message("secret-provider-detail") =~ "secret-provider-detail"
  end
end
