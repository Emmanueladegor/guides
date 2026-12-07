defmodule Guides.AI.SkillInput do
  @moduledoc "Contact-data filtering for skill discovery; professional tool names remain intact."
  @email ~r/[\w.+-]+@[\w.-]+\.[a-z]{2,}/iu
  @phone ~r/(?<![\p{L}\d])\+?\d[\d\s().-]{7,}\d(?![\p{L}\d])/u
  @url ~r/(?:https?:\/\/|www\.)\S+/iu

  def redact(text) do
    text
    |> String.replace(@email, "")
    |> String.replace(@phone, "")
    |> String.replace(@url, "")
    |> String.trim()
  end

  def contact?(text),
    do: Regex.match?(@email, text) or Regex.match?(@phone, text) or Regex.match?(@url, text)
end
