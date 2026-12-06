defmodule GuidesWeb.HealthControllerTest do
  use GuidesWeb.ConnCase, async: true

  test "health endpoint is public and reveals only availability", %{conn: conn} do
    conn = get(conn, "/health")
    assert json_response(conn, 200) == %{"status" => "ok"}
  end
end
