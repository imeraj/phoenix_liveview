defmodule PentoWeb.GameLive do
  @moduledoc false

  use PentoWeb, :live_view

  import PentoWeb.GameLive.Component

  alias PentoWeb.GameLive.Board

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <section class="mx-auto max-w-4xl px-4 py-8">
        <h1 class="font-heavy text-3xl mb-6">Welcome to Pento!</h1>
        <.help />
        <.live_component module={Board} puzzle={@puzzle} id="board-component" />
      </section>
    </Layouts.app>
    """
  end

  def mount(%{"puzzle" => puzzle}, _session, socket) do
    {:ok, assign(socket, :puzzle, puzzle)}
  end
end
