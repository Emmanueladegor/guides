defmodule Guides.OpenAIProviderTest do
  use Guides.DataCase, async: true
  alias Guides.AI.OpenAIProvider

  test "missing API key is an honest configuration failure" do
    assert {:error, :not_configured} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: nil,
               model: "gpt-5.4-mini"
             )
  end

  test "provider parses structured content without persisting provider response metadata" do
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.body_params["max_completion_tokens"] == 2000
      assert conn.body_params["reasoning_effort"] == "none"
      schema = conn.body_params["response_format"]["json_schema"]["schema"]
      assert schema["properties"]["skills"]["maxItems"] == 20
      fields = schema["properties"]["skills"]["items"]["properties"]
      assert fields["name"]["maxLength"] == 120
      assert fields["original"]["maxLength"] == 80
      assert schema["properties"]["question"]["maxLength"] == 180
      assert nil in fields["skill_id"]["enum"]
      assert 999_999 not in fields["skill_id"]["enum"]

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
               model: "gpt-5.4-mini",
               plug: {Req.Test, __MODULE__}
             )
  end

  test "rate limit returns bounded retry category" do
    Req.Test.stub(__MODULE__, fn conn -> Plug.Conn.send_resp(conn, 429, "rate limited") end)

    assert {:error, :rate_limit} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "gpt-5.4-mini",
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
               model: "gpt-5.4-mini",
               plug: {Req.Test, __MODULE__}
             )
  end

  test "exhausted shared budget blocks transport" do
    for _ <- 1..100, do: assert(:ok = Guides.AI.Budget.reserve())

    assert {:error, :budget_exhausted} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "gpt-5.4-mini",
               plug: {Req.Test, __MODULE__}
             )
  end

  test "unpriced models cannot make a request" do
    assert {:error, :unsupported_model} =
             OpenAIProvider.generate("discover_skills", %{"text" => "SQL"},
               api_key: "test-only",
               model: "expensive-model"
             )
  end

  test "truncated output is rejected without saving a partial lesson" do
    Req.Test.stub(__MODULE__, fn conn ->
      Req.Test.json(conn, %{
        "choices" => [%{"finish_reason" => "length", "message" => %{"content" => "partial"}}]
      })
    end)

    assert {:error, :output_limit} =
             OpenAIProvider.generate("lesson", %{"text" => "synthetic lesson"},
               api_key: "test-only",
               model: "gpt-5.4-mini",
               plug: {Req.Test, __MODULE__}
             )
  end
end
