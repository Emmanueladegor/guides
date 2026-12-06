defmodule Guides.OpenAIProviderTest do
  use ExUnit.Case, async: true
  alias Guides.AI.OpenAIProvider

  test "missing API key is an honest configuration failure" do
    assert {:error, :not_configured} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: nil,
               model: "test-model"
             )
  end

  test "provider parses structured content without persisting provider response metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{
        "choices" => [
          %{
            "finish_reason" => "stop",
            "message" => %{
              "content" => Jason.encode!(%{"question" => "What have you built?", "skills" => []})
            }
          }
        ],
        "usage" => %{"total_tokens" => 12}
      })
    end)

    assert {:ok, %{"skills" => []}, %{"total_tokens" => 12}} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "test-model",
               plug: {Req.Test, __MODULE__}
             )
  end

  test "rate limit returns bounded retry category" do
    Req.Test.stub(__MODULE__, fn conn -> Plug.Conn.send_resp(conn, 429, "rate limited") end)

    assert {:error, :rate_limit} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "test-model",
               plug: {Req.Test, __MODULE__}
             )
  end

  test "refusal is not treated as valid content" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{"choices" => [%{"message" => %{"refusal" => "Cannot comply"}}]})
    end)

    assert {:error, :refusal} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "test-model",
               plug: {Req.Test, __MODULE__}
             )
  end
end
