defmodule GuidesWeb.WorkspaceLive do
  use GuidesWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "Your workspace")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div
        id="workspace"
        class="grid min-h-[70vh] overflow-hidden rounded-2xl border border-stone-200 bg-white md:grid-cols-[220px_1fr]"
      >
        <aside
          class="flex flex-col border-r border-stone-200 bg-stone-50 p-6"
          aria-label="Workspace navigation"
        >
          <.link navigate={~p"/workspace"} class="text-2xl font-bold tracking-tight text-stone-900">Gu!des</.link>
          <p class="mt-1 text-xs text-stone-500">Your learning workspace</p>
          <nav class="mt-10 space-y-2">
            <.link
              navigate={~p"/workspace"}
              aria-current="page"
              class="block rounded-lg bg-stone-200/60 px-3 py-2 text-sm font-medium text-stone-900"
            >Workspace</.link>
            <.link
              navigate={~p"/users/settings"}
              class="block rounded-lg px-3 py-2 text-sm text-stone-600 hover:bg-stone-200/60"
            >Account settings</.link>
          </nav>
          <.link
            href={~p"/users/log-out"}
            method="delete"
            class="mt-auto pt-10 text-sm text-stone-600"
          >Log out</.link>
        </aside>
        <section
          class="flex flex-col justify-center px-8 py-16 md:px-16"
          aria-labelledby="workspace-title"
        >
          <p class="text-xs font-semibold uppercase tracking-widest text-stone-500">
            Welcome to Gu!des
          </p>
          <h1
            id="workspace-title"
            class="mt-4 max-w-lg text-4xl leading-tight font-medium tracking-tight text-stone-900"
          >
            A clear next step.<br />Built around you.
          </h1>
          <p class="mt-5 max-w-lg text-base leading-7 text-stone-600">
            Your account is ready. This first preview lets you test sign-in, account settings and logout. Skill discovery and your learning conversation are being built next.
          </p>
          <div class="mt-8 border-t border-stone-200 pt-6 text-sm text-stone-500">
            Foundation preview · No learning path has been created yet.
          </div>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
