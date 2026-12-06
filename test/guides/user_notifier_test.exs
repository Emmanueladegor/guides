defmodule Guides.UserNotifierTest do
  use ExUnit.Case, async: false
  import Swoosh.TestAssertions

  test "login mail uses the configured sender" do
    previous = Application.get_env(:guides, :mail_from)
    Application.put_env(:guides, :mail_from, {"Gu!des", "learning@example.test"})

    on_exit(fn ->
      if previous,
        do: Application.put_env(:guides, :mail_from, previous),
        else: Application.delete_env(:guides, :mail_from)
    end)

    user = %Guides.Accounts.User{email: "learner@example.test", confirmed_at: DateTime.utc_now()}

    {:ok, email} =
      Guides.Accounts.UserNotifier.deliver_login_instructions(user, "https://example.test/login")

    assert email.from == {"Gu!des", "learning@example.test"}
    assert_email_sent(email)
  end
end
