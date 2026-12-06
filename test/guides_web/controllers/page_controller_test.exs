defmodule GuidesWeb.PageControllerTest do
  use GuidesWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Know your next step."
  end
end
