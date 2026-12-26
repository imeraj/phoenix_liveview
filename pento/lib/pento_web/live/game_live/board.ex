defmodule PentoWeb.GameLive.Board do
  use PentoWeb, :live_component

  import PentoWeb.GameLive.Colors
  import PentoWeb.GameLive.Component

  alias Pento.Game
  alias Pento.Game.Board
  alias Pento.Game.Pentomino

  def render(assigns) do
    ~H"""
    <div id={@id} phx-window-keydown="key" phx-target={@myself}>
      <.flash kind={:error} flash={@flash} phx-target={@myself} />
      <.canvas view_box="0 0 200 70">
        <%= for shape <- @shapes do %>
          <.shape
            points={shape.points}
            fill={color(shape.color, Board.active?(@board, shape.name), false)}
            name={shape.name}
          />
        <% end %>
      </.canvas>
      <hr />
      <.palette
        shape_names={@board.palette}
        completed_shape_names={Enum.map(@board.completed_pentos, & &1.name)}
      />
    </div>
    """
  end

  def update(%{puzzle: puzzle, id: id}, socket) do
    {:ok, socket |> assign_params(id, puzzle) |> assign_board() |> assign_shapes()}
  end

  def handle_event("pick", %{"name" => name}, socket) do
    {:noreply, socket |> pick(name) |> assign_shapes()}
  end

  def handle_event("key", %{"key" => key}, socket) do
    {:noreply, socket |> do_key(key) |> assign_shapes()}
  end

  defp assign_params(socket, id, puzzle) do
    assign(socket, id: id, puzzle: puzzle)
  end

  defp assign_board(%{assigns: %{puzzle: puzzle}} = socket) do
    _puzzles = Board.puzzles()

    board =
      puzzle
      |> String.to_existing_atom()
      |> Board.new()

    assign(socket, board: board)
  end

  defp assign_shapes(%{assigns: %{board: board}} = socket) do
    shapes = Board.to_shapes(board)
    assign(socket, :shapes, shapes)
  end

  def do_key(socket, key) do
    case key do
      " " -> drop(socket)
      "ArrowLeft" -> move(socket, :left)
      "ArrowRight" -> move(socket, :right)
      "ArrowUp" -> move(socket, :up)
      "ArrowDown" -> move(socket, :down)
      "Shift" -> move(socket, :rotate)
      "Enter" -> move(socket, :flip)
      "Space" -> drop(socket)
      _ -> socket
    end
  end

  def move(socket, move) do
    case Game.maybe_move(socket.assigns.board, move) do
      {:error, message} ->
        put_flash(socket, :error, message)

      {:ok, board} ->
        socket |> clear_flash(:error) |> assign(board: board) |> assign_shapes()
    end
  end

  defp drop(socket) do
    case Game.maybe_drop(socket.assigns.board) do
      {:error, message} ->
        put_flash(socket, :error, message)

      {:ok, board} ->
        socket |> clear_flash(:error) |> assign(board: board) |> assign_shapes()
    end
  end

  defp pick(socket, name) do
    shape_name = String.to_existing_atom(name)
    socket |> clear_flash(:error) |> update(:board, &Board.pick(&1, shape_name))
  end
end
