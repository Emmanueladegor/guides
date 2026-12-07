defmodule Guides.AI.Failure do
  @moduledoc "User-facing recovery explanations without exposing provider errors or credentials."
  def message("not_configured"),
    do: "AI is not configured. The app owner needs to set the API key and model."

  def message("authentication"),
    do:
      "The AI service rejected the configured credentials. The app owner needs to check the API key."

  def message("budget_exhausted"),
    do: "The shared AI testing allowance has been reached. Saved learning remains available."

  def message("timeout"), do: "The AI service took too long to respond. You can try again."
  def message("rate_limit"), do: "The AI service is busy. Wait a moment, then try again."

  def message("invalid_output"),
    do: "The AI response did not pass our checks. Nothing from that response was applied."

  def message("output_limit"),
    do: "The AI response was cut short. Try a more focused description."

  def message("disabled"),
    do: "Live AI is switched off. You can continue with your saved learning."

  def message(_), do: "The AI service could not finish this request. You can try again."
end
