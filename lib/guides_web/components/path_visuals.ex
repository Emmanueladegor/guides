defmodule GuidesWeb.PathVisuals do
  use GuidesWeb, :html

  attr :id, :string, required: true
  attr :steps, :list, required: true
  attr :current, :string, default: nil
  attr :proposed, :boolean, default: false

  def route(assigns) do
    ~H"""
    <section id={@id} class="route-map" phx-hook="RouteTimeline" aria-label="Your learning route">
      <div class="route-map-heading">
        <span class="gap-label">{if @proposed, do: "GAPS TO BRIDGE", else: "YOUR LEARNING ROUTE"}</span><small>{if @proposed,
          do: "Proposed practice milestones",
          else: "Completion is self-reported"}</small>
      </div>
      <ol class="route-stops">
        <li class="route-origin">
          <span class="route-dot" aria-hidden="true"></span><strong>Your foundation</strong><small>Skills you bring</small>
        </li>
        <li
          :for={{step, index} <- Enum.with_index(@steps, 1)}
          class={["route-stop", step["done"] && "is-done", @current == step["key"] && "is-current"]}
          aria-current={@current == step["key"] && "step"}
        >
          <span class="route-line" aria-hidden="true"></span><span
            class="route-dot"
            aria-hidden="true"
          ><.icon :if={step["done"]} name="hero-check" class="size-4" /><span :if={!step["done"]}>{index}</span></span>
          <strong>{step["title"] || step["name"]}</strong><small>{cond do
            step["done"] -> "Done"
            @proposed -> "Proposed gap"
            @current == step["key"] -> "You are here"
            true -> "Upcoming"
          end} · {step["minutes"]} min</small>
        </li>
        <li class="route-destination">
          <span class="route-line" aria-hidden="true"></span><span
            class="route-dot"
            aria-hidden="true"
          ><.icon name="hero-flag" class="size-5" /></span><strong>Your goal</strong><small>Put it into practice</small>
        </li>
      </ol>
    </section>
    """
  end

  attr :topic, :string, required: true

  def video(assigns) do
    assigns = assign(assigns, :video, Guides.LessonVideos.for_topic(assigns.topic))

    ~H"""
    <div class="lesson-video">
      <%= if @video do %>
        <p class="gap-label">WATCH & LEARN</p><h4>{@video.title}</h4><small>{@video.publisher} · Curated resource</small>
        <iframe
          src={"https://www.youtube-nocookie.com/embed/#{@video.id}"}
          title={@video.title}
          loading="lazy"
          allow="accelerometer; encrypted-media; gyroscope; picture-in-picture; fullscreen"
          referrerpolicy="strict-origin-when-cross-origin"
          allowfullscreen
        ></iframe>
        <p class="route-guidance">{@video.note}</p>
        <a
          href={"https://www.youtube.com/watch?v=#{@video.id}"}
          target="_blank"
          rel="noopener noreferrer"
        >Watch on YouTube <.icon name="hero-arrow-up-right" class="size-4" /></a>
      <% else %>
        <p>No curated video for this lesson yet. Continue with the lesson and practice below.</p>
      <% end %>
    </div>
    """
  end
end
