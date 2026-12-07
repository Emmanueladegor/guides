defmodule Guides.AITest do
  use Guides.DataCase, async: false
  alias Guides.{AI, Accounts.Scope}
  import Guides.AccountsFixtures

  setup do
    prior = Application.get_env(:guides, :ai_provider)
    Application.put_env(:guides, :ai_provider, Guides.FakeProvider)
    on_exit(fn -> Application.put_env(:guides, :ai_provider, prior) end)
    %{scope: Scope.for_user(user_fixture())}
  end

  test "planning derives catalogue names from valid IDs and rejects invented IDs" do
    requirement = %{
      "name" => "Azure OpenAI",
      "skill_id" => 558,
      "level" => "intermediate",
      "minutes" => 120,
      "criteria" => "Deploy a client assistant",
      "why" => "Bridge from SPFx and Shopify dashboards to AI delivery",
      "outcome" => "Integrate a model API"
    }

    plan = %{
      "summary" => "Build on React and Microsoft platform experience",
      "requirements" => [requirement]
    }

    assert {:ok, %{"requirements" => [%{"name" => "OpenAI API", "skill_id" => 558}]}} =
             Guides.AI.Validator.validate("plan_path", plan, %{})

    assert {:ok, %{"requirements" => [%{"name" => "Elixir", "skill_id" => nil}]}} =
             Guides.AI.Validator.validate(
               "plan_path",
               %{
                 plan
                 | "requirements" => [%{requirement | "name" => "Elixir", "skill_id" => 52}]
               },
               %{}
             )

    assert {:ok, %{"requirements" => [%{"name" => "OpenAI API", "skill_id" => 558}]}} =
             Guides.AI.Validator.validate(
               "plan_path",
               %{
                 plan
                 | "requirements" => [%{requirement | "name" => "OpenAI API", "skill_id" => 52}]
               },
               %{}
             )

    assert {:error, :invalid_output} =
             Guides.AI.Validator.validate(
               "plan_path",
               %{plan | "requirements" => [%{requirement | "skill_id" => 999_999}]},
               %{}
             )

    assert {:ok, %{"requirements" => [%{"name" => "Client discovery"}]}} =
             Guides.AI.Validator.validate(
               "plan_path",
               %{
                 plan
                 | "requirements" => [
                     %{requirement | "name" => "Client discovery", "skill_id" => nil}
                   ]
               },
               %{}
             )
  end

  test "explicit rediscovery replaces an obsolete prompt result", %{scope: scope} do
    context = %{"text" => "Built React and Supabase ecommerce"}
    {:ok, old} = AI.request(scope, "discover_skills", context, "old")
    old |> Ecto.Changeset.change(status: "ready", prompt_version: "6") |> Guides.Repo.update!()
    {:ok, fresh} = AI.generate_cached(scope, "discover_skills", context)
    refute fresh.id == old.id
    assert fresh.prompt_version == "7"
    {:ok, cached} = AI.generate_cached(scope, "discover_skills", context)
    assert cached.id == fresh.id
  end

  test "unexpected provider failures terminate requests and unblock later work", %{scope: scope} do
    for input <- ["crash", "unexpected"] do
      {:ok, req} = AI.request(scope, "discover_skills", %{"text" => input}, input)

      assert :ok =
               Guides.AI.GenerateWorker.perform(%Oban.Job{
                 args: %{"request_id" => req.id},
                 attempt: 2
               })

      {:ok, stored} = AI.get_request(scope, req.id)
      assert stored.status == "failed"
      assert stored.error_category == "provider_error"
      assert stored.result == nil
      refute inspect(stored) =~ "private provider exception"
    end

    assert {:ok, _} = AI.request(scope, "discover_skills", %{"text" => "SQL"}, "after-crash")
  end

  test "duplicate key reuses durable request", %{scope: scope} do
    assert {:ok, first} = AI.request(scope, "discover_skills", %{"text" => "SQL"}, "one")
    assert {:ok, second} = AI.request(scope, "discover_skills", %{"text" => "SQL"}, "one")
    assert first.id == second.id
    assert {:ok, stored} = AI.get_request(scope, first.id)
    assert stored.status == "queued"
    assert Guides.Repo.aggregate(Oban.Job, :count) == 1
  end

  test "foreign request is hidden", %{scope: scope} do
    {:ok, req} = AI.request(scope, "discover_skills", %{"text" => "SQL"}, "one")
    other = Scope.for_user(user_fixture())
    assert {:error, :not_found} = AI.get_request(other, req.id)
  end

  test "worker can finish after initiating process exits", %{scope: scope} do
    {:ok, req} =
      Task.async(fn -> AI.request(scope, "discover_skills", %{"text" => "SQL"}, "one") end)
      |> Task.await()

    assert :ok =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 1
             })

    assert {:ok, stored} = AI.get_request(scope, req.id)
    assert stored.status == "ready"
    assert stored.result["question"] == "How have you used SQL?"
  end

  test "invalid output never becomes ready", %{scope: scope} do
    {:ok, req} = AI.request(scope, "discover_skills", %{"text" => "invalid"}, "one")

    assert {:error, :invalid_output} =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 1
             })

    assert :ok =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 2
             })

    {:ok, stored} = AI.get_request(scope, req.id)
    assert stored.status == "failed"
    assert stored.result == nil
  end

  test "transient retry is bounded and terminal requests are not repeated", %{scope: scope} do
    {:ok, req} = AI.request(scope, "discover_skills", %{"text" => "timeout"}, "one")

    assert {:error, :timeout} =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 1
             })

    assert :ok =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 2
             })

    assert :ok =
             Guides.AI.GenerateWorker.perform(%Oban.Job{
               args: %{"request_id" => req.id},
               attempt: 3
             })

    {:ok, stored} = AI.get_request(scope, req.id)
    assert stored.attempts == 2
    assert stored.status == "failed"
  end

  test "new active request is refused while prior generation is pending", %{scope: scope} do
    assert {:ok, _} = AI.request(scope, "discover_skills", %{"text" => "SQL"}, "one")
    assert {:error, :busy} = AI.request(scope, "discover_skills", %{"text" => "Python"}, "two")
  end
end
