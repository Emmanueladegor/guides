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
         |> assign(
           page_title: "Your progress",
           summary: summary,
           session_plan:
             Guides.StudyPreferences.session_plan(
               summary.current || summary.next,
               socket.assigns.study_preference
             ),
           progress_report: Guides.Learning.ProgressReport.render(summary)
         )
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
                >{@summary.completed} of {@summary.total}</progress><small>Self-reported progress · {Guides.Learning.ProgressReport.source(
                  @summary.path.source
                )} path version {@summary.version.number}</small>
              </div>
            </header>
            <.pace_summary
              id="progress-pace"
              minutes={@summary.remaining_minutes}
              preference={@study_preference}
            />
            <GuidesWeb.PathVisuals.route
              id="progress-route"
              steps={@summary.steps}
              current={@summary.current && @summary.current["key"]}
            />
            <section :if={@summary.current} id="next-session" class="session-focus">
              <span class="gap-label">YOUR NEXT FOCUSED SESSION</span>
              <h2 id="next-step">{@summary.current["title"]}</h2>
              <p :if={@session_plan}>
                Set aside <strong>{@session_plan.minutes} minutes</strong>. This step is about {@session_plan.sessions} {if @session_plan.sessions ==
                                                                                                                              1,
                                                                                                                            do:
                                                                                                                              "session",
                                                                                                                            else:
                                                                                                                              "sessions"} at your saved pace.
              </p>
              <p :if={!@session_plan}>
                Choose a comfortable timebox and work toward this concrete result.
              </p>
              <p class="done-criterion">
                <.icon name="hero-check-circle" class="size-5" /><span>{@summary.current["criteria"]}</span>
              </p>
              <p class="route-guidance">
                Save an exercise or explanation before you stop. Returning to a lesson does not mark it complete.
              </p>
              <.link
                navigate={~p"/learn/#{@summary.path.id}/#{@summary.current["key"]}"}
                class="learning-button"
              >Start this session <.icon name="hero-arrow-right" class="size-4" /></.link>
            </section>
            <details id="progress-report" class="progress-report" phx-hook="CopyReport">
              <summary>Take your progress with you</summary>
              <p>
                A portable summary of this path, completion criteria and activity counts. Raw saved answers are not included.
              </p>
              <label for="progress-report-text">Your progress report</label>
              <textarea id="progress-report-text" readonly rows="10" data-lenis-prevent>{@progress_report}</textarea>
              <button type="button" class="learning-button secondary" data-copy-report>Copy progress report</button>
              <p data-copy-status role="status" aria-live="polite"></p>
            </details>
            <div class="progress-body">
              <%= if is_nil(@summary.next) do %>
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
                    </div><p>{entry.step_title}</p><p :if={entry.kind == "quiz"}>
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
