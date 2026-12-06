defmodule GuidesWeb.PageController do
  use GuidesWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
