defmodule GuidesWeb.HealthController do
  use GuidesWeb, :controller

  def show(conn, _params), do: json(conn, %{status: "ok"})
end
