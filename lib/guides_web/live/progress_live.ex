defmodule GuidesWeb.ProgressLive do
  use GuidesWeb, :live_view
  import GuidesWeb.LearningComponents
  alias Guides.Learning

  def mount(params, _, socket) do
    scope = socket.assigns.current_scope
    socket = assign(socket, :study_preference, Guides.StudyPreferences.get(scope))

    result =
      if params["path_id"] do
        Learning.progress(scope, params["path_id"])
      else
        case Learning.current_path(scope) do
          nil -> nil
          path -> Learning.progress(scope, path.id)
        end
      end

    case result do
      {:ok, summary} ->
        {:ok,
         socket
         |> assign(page_title: "Your progress", summary: summary)
         |> stream(:steps, Enum.map(summary.steps, &Map.put(&1, :id, &1["key"])))
         |> stream(:history, summary.history)}

      _ ->
        {:ok, assign(socket, page_title: "Your progress", summary: nil)}
    end
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="learning-shell" id="progress-shell" phx-hook="LearningMotion">
        <.navigation active="progress" /><section class="learning-main">
          <%= if @summary do %>
            <header class="path-heading">
              <h1>Look how far you've come.</h1><p>
                {@summary.path.title} · Your completed work, next step and evidence.
              </p><div id="progress-summary" class="progress-summary">
                <strong>{@summary.completed} of {@summary.total} steps complete</strong><span>About {@summary.remaining_minutes} minutes remaining</span><progress
                  value={@summary.completed}
                  max={@summary.total}
                  aria-label="Completed learning steps"
                >{@summary.completed} of {@summary.total}</progress><small>Self-reported progress · {if @summary.path.source ==
                                                                                                          "preview",
                                                                                                        do:
                                                                                                          "Sample",
                                                                                                        else:
                                                                                                          "Manual"} path version {@summary.version.number}</small>
              </div>
            </header>
            <.pace_summary
              id="progress-pace"
              minutes={@summary.remaining_minutes}
              preference={@study_preference}
            />
            <div class="progress-body">
              <%= if @summary.next do %>
                <div id="next-step" class="next-step-card">
                  <div>
                    <h2>Up next: {@summary.next["title"]}</h2><p>{@summary.next["outcome"]}</p><.link
                      navigate={~p"/learn/#{@summary.path.id}/#{@summary.next["key"]}"}
                      class="learning-button"
                    >Continue learning <.icon name="hero-arrow-right" class="size-4" /></.link>
                  </div><span class="time-chip">{@summary.next["minutes"]} min</span>
                </div>
              <% else %>
                <div class="next-step-card" id="path-complete">
                  <div>
                    <h2>Every step, completed.</h2><p>
                      You've marked all the steps complete. Review your saved evidence and revisit anything you want to practice. This isn't a certification of mastery.
                    </p><.link navigate={~p"/roadmap"} class="learning-button">Review your path</.link>
                  </div>
                </div>
              <% end %>
              <p :if={@summary.archived_completions > 0} class="preview-notice">
                {@summary.archived_completions} earlier completion(s) are preserved in history but excluded from this version because a step was removed or its criteria changed.
              </p>
              <section>
                <h2>Your steps</h2><ol id="progress-steps" phx-update="stream" class="progress-steps">
                  <li :for={{id, step} <- @streams.steps} id={id}>
                    <.icon
                      name={if step["done"], do: "hero-check-circle", else: "hero-circle-stack"}
                      class="size-5"
                    /><div>
                      <.link navigate={~p"/learn/#{@summary.path.id}/#{step["key"]}"}>{step["title"]}</.link><small>{cond do
                        step["done"] -> "Completed · self-reported"
                        @summary.current && @summary.current["key"] == step["key"] -> "Current step"
                        true -> "Upcoming"
                      end}</small>
                    </div><span>{step["minutes"]} min</span>
                  </li>
                </ol>
              </section>
              <section>
                <h2>Evidence &amp; activity</h2><p class="section-description">
                  Exercise submissions, quiz attempts and completion decisions stay distinct. Earlier work is kept when your path changes.
                </p><div id="progress-history" phx-update="stream">
                  <article :for={{id, entry} <- @streams.history} id={id} class="progress-entry">
                    <div>
                      <strong>{label(entry.kind)}</strong><time>{Calendar.strftime(
                        entry.inserted_at,
                        "%d %b %Y · %H:%M UTC"
                      )}</time>
                    </div><p>{entry.step_key |> String.replace("-", " ")}</p><p :if={
                      entry.kind == "quiz"
                    }>
                      {entry.score} / {entry.total} correct
                    </p><details :if={entry.text}>
                      <summary>View saved work</summary><pre>{entry.text}</pre>
                    </details>
                  </article>
                </div><p :if={@summary.history == []} class="section-description">
                  No activity yet. Open your first lesson to begin.
                </p>
              </section>
            </div>
          <% else %>
            <div class="learning-empty" id="progress-empty">
              <h1>Your progress starts with one step.</h1><p>
                Accept a learning path, then work through a lesson. Your completed steps and saved evidence will appear here.
              </p><.link navigate={~p"/roadmap"} class="learning-button">Open learning path</.link>
            </div>
          <% end %>
        </section>
      </div>
    </Layouts.app>
    """
  end

  defp label("completion"), do: "Completed · self-reported"
  defp label("reopened"), do: "Reopened for practice"
  defp label("evidence"), do: "Exercise saved · not reviewed"
  defp label("question"), do: "Question saved · not sent to AI"
  defp label("quiz"), do: "Quiz attempt"
end
