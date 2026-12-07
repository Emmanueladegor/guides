defmodule GuidesWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use GuidesWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://phoenix.hexdocs.pm/scopes.html)"

  slot :inner_block, required: true

  attr :landing, :boolean, default: false

  def app(assigns) do
    assigns =
      assign(assigns, :can_resume, Guides.Learning.has_accepted_path?(assigns.current_scope))

    ~H"""
    <div
      id="guides-app"
      class={["guides-app", @landing && "landing-page"]}
      phx-hook="DisplayPreferences"
    >
      <header class="app-header">
        <.link href={~p"/"} class="text-xl font-bold tracking-tight">Gu!des</.link>
        <div class="display-toolbar">
          <div class="theme-icons" role="group" aria-label="Display color mode">
            <button
              :for={
                {mode, label, icon} <- [
                  {"light", "Light mode", "hero-sun"},
                  {"dark", "Dark mode", "hero-moon"}
                ]
              }
              type="button"
              data-display-mode={mode}
              aria-label={label}
              title={label}
              aria-pressed="false"
            ><.icon name={icon} class="size-5" /></button>
          </div>
        </div>
        <nav class="flex items-center gap-5 text-sm" aria-label="Account">
          <%= if @current_scope do %>
            <details class="account-menu">
              <summary aria-label="Account">
                <.icon name="hero-user-circle" class="size-5" /><span>Account</span><.icon
                  name="hero-chevron-down"
                  class="size-4"
                />
              </summary>
              <div class="account-menu-content">
                <span class="account-identity">{@current_scope.user.email}</span>
                <.link :if={@can_resume} id="account-continue" navigate={~p"/continue"}>Continue my learning</.link>
                <.link navigate={~p"/workspace"}>Your workspace</.link>
                <.link navigate={~p"/users/settings"}>Account settings</.link>
                <.link href={~p"/users/log-out"} method="delete">Log out</.link>
              </div>
            </details>
          <% else %>
            <.link navigate={~p"/users/register"}>Create account</.link>
            <.link navigate={~p"/users/log-in"}>Log in</.link>
          <% end %>
        </nav>
      </header>
      <main class="app-main">
        {render_slot(@inner_block)}
      </main>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil
  slot :inner_block, required: true

  def auth(assigns) do
    ~H"""
    <main id="auth-workspace" class="auth-shell" phx-hook="AuthMotion">
      <section class="auth-story" aria-label="About Gu!des">
        <.link href={~p"/"} class="auth-wordmark">Gu!des<span class="auth-wordmark-dot">.</span></.link>
        <div class="auth-story-body">
          <h1>Your next<br />chapter starts<br /><em>with you.</em></h1>
          <p>
            A learning path shaped around what you know<br class="auth-wide-break" />
            and where you want to go.
          </p>
          <div class="auth-route" aria-label="Illustration: from current skills to your goal">
            <svg viewBox="0 0 600 220" fill="none" aria-hidden="true">
              <path
                class="route-track"
                d="M30 170 H150 Q185 170 185 135 V85 Q185 50 220 50 H350 Q385 50 385 85 V135 Q385 170 420 170 H565"
              />
              <path
                class="route-ink"
                d="M30 170 H150 Q185 170 185 135 V85 Q185 50 220 50 H350 Q385 50 385 85 V135 Q385 170 420 170 H565"
              />
              <circle cx="30" cy="170" r="9" /><circle cx="285" cy="50" r="9" /><circle
                cx="565"
                cy="170"
                r="9"
              />
            </svg>
            <div class="route-labels">
              <span>What you know</span><span>What comes next</span><span>Your goal</span>
            </div>
          </div>
        </div>
        <div class="auth-story-footer">
          <span>Curiosity has a direction.</span><span>Let's find yours.</span>
        </div>
      </section>
      <section class="auth-form-pane" aria-label="Your account">
        <.link href={~p"/"} class="auth-mobile-brand">Gu!des.</.link>
        <div class="auth-form-content">{render_slot(@inner_block)}</div>
        <p class="auth-account-note">Your learning. Your pace. Your space.</p>
      </section>
    </main>
    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
