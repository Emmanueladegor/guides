defmodule GuidesWeb.StudySettingsLive do
  use GuidesWeb, :live_view
  import GuidesWeb.LearningComponents
  alias Guides.{StudyPreferences, StudyPreferences.Preference}

  def mount(_, _, socket) do
    saved = StudyPreferences.get(socket.assigns.current_scope)
    preference = saved || %Preference{session_minutes: 20, days_per_week: 3}

    {:ok,
     assign(socket,
       page_title: "Learning pace",
       preference: preference,
       saved: saved != nil,
       dirty: false,
       form: to_form(Preference.changeset(preference, %{}), as: :pace)
     )}
  end

  def handle_event("validate", %{"pace" => attrs}, socket) do
    changeset =
      Preference.changeset(socket.assigns.preference, attrs) |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset, as: :pace), dirty: true)}
  end

  def handle_event("save", %{"pace" => attrs}, socket) do
    expected = if socket.assigns.saved, do: socket.assigns.preference.version, else: 0

    case StudyPreferences.save(socket.assigns.current_scope, attrs, expected) do
      {:ok, saved} ->
        {:noreply,
         socket
         |> assign(
           preference: saved,
           saved: true,
           dirty: false,
           form: to_form(Preference.changeset(saved, %{}), as: :pace)
         )
         |> put_flash(:info, "Learning pace saved. Your path and completed work are unchanged.")}

      {:error, :stale} ->
        {:noreply,
         socket
         |> assign(dirty: true)
         |> put_flash(
           :error,
           "Your pace changed in another tab. Reload to review the saved values before trying again."
         )}

      {:error, changeset} ->
        {:noreply, assign(socket, dirty: true, form: to_form(changeset, as: :pace))}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="learning-shell" id="study-settings-shell" phx-hook="LearningMotion">
        <.navigation active="pace" />
        <section class="learning-main">
          <header class="path-heading">
            <h1>Make learning fit your week.</h1>
            <p>Choose a pace you can return to. A missed day never erases the work you've done.</p>
          </header>
          <div class="pace-layout">
            <.form
              for={@form}
              id="pace-form"
              phx-change="validate"
              phx-submit="save"
              class="pace-form"
              phx-hook="StudyFlow"
            >
              <h2>Your study rhythm</h2>
              <p class="section-description">
                One session per study day. These are planning preferences, not a schedule or a deadline.
              </p>
              <ol class="study-flow-indicators" aria-label="Study rhythm steps">
                <li data-study-indicator>Session</li><li data-study-indicator>Week</li><li data-study-indicator>
                  Review
                </li>
              </ol>
              <div id="study-step-minutes" data-study-step class="study-flow-panel">
                <h3>How much time feels right?</h3>
                <p class="section-description">A little focused time is a good place to begin.</p>
                <.input
                  field={@form[:session_minutes]}
                  type="number"
                  min="5"
                  max="180"
                  step="1"
                  label="Minutes per session"
                  required
                  class="pace-input"
                />
                <p class="fine-print">From 5 to 180 minutes. You can change this later.</p>
                <button hidden type="button" data-study-move="1" class="learning-button">Continue
                <.icon name="hero-arrow-right" class="size-4" /></button>
              </div>
              <div id="study-step-days" data-study-step class="study-flow-panel">
                <h3>Make a little room each week.</h3>
                <p class="section-description">Choose how many days you'd like to return.</p>
                <.input
                  field={@form[:days_per_week]}
                  type="number"
                  min="1"
                  max="7"
                  step="1"
                  label="Study days per week"
                  required
                  class="pace-input"
                />
                <p class="fine-print">From 1 to 7 days, whenever they work for you.</p>
                <div class="study-flow-actions">
                  <button hidden type="button" data-study-move="-1" class="learning-button secondary">Back</button><button
                    hidden
                    type="button"
                    data-study-move="1"
                    class="learning-button"
                  >Review pace <.icon name="hero-arrow-right" class="size-4" /></button>
                </div>
              </div>
              <div id="study-step-review" data-study-step class="study-flow-panel">
                <h3 tabindex="-1">A rhythm that works for you.</h3>
                <p data-study-summary class="study-flow-summary">
                  Review your preferences before saving.
                </p>
                <p class="section-description">
                  Your roadmap will use this pace for estimates. Your completed work stays exactly where you left it.
                </p>
                <button hidden type="button" data-study-move="-1" class="text-action">Back to study days</button>
                <div class="pace-save">
                  <button class="learning-button" phx-disable-with="Saving…">Save learning pace
                  <.icon name="hero-check" class="size-4" /></button>
                </div>
              </div>
              <span id="pace-status" role="status">{cond do
                @dirty -> "Unsaved changes"
                @saved -> "Saved"
                true -> "Not saved yet · suggested starting values"
              end}</span>
            </.form>
            <aside class="pace-explanation">
              <.icon name="hero-clock" class="size-7" />
              <h2>A guide, not a countdown.</h2>
              <p>
                Your roadmap uses this pace to estimate sessions and weeks. Progress uses only the effort left on unfinished steps.
              </p>
              <p>
                Some steps span several sessions. Pause and return when you're ready; your saved work stays here.
              </p>
              <p>
                Changing pace doesn't shorten lessons, reorder your path, or mark anything complete.
              </p>
              <.link navigate={~p"/roadmap"} class="text-action">See your learning path
              <.icon name="hero-arrow-right" class="size-4" /></.link>
            </aside>
          </div>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
