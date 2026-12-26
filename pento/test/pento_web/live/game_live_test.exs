defmodule PentoWeb.GameLiveTest do
  use PentoWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  setup :register_and_log_in_user

  test "renders the game board, palette, and help", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/game/default")

    assert has_element?(view, "#board-component")
    assert has_element?(view, "#pento-palette")
    assert has_element?(view, "#info.bg-base-100.border-base-300.text-base-content")
    assert has_element?(view, "button[phx-click]")
  end

  test "renders the tiny and medium puzzles", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/game/tiny")

    assert has_element?(view, "#board-component")
    assert has_element?(view, "#info")

    {:ok, view, _html} = live(conn, ~p"/game/medium")

    assert has_element?(view, "#board-component")
  end

  test "renders the puzzle picker", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/play")

    assert has_element?(view, "h1", "Choose a Puzzle")
    assert html =~ "/game/medium"
  end

  test "shows an error when dropping without an active pentomino", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/game/default")

    refute has_element?(view, "#flash-error")

    view |> element("#board-component") |> render_keydown(%{"key" => " "})

    assert has_element?(view, "#flash-error", "can't drop")

    view |> element("#flash-error") |> render_click()

    refute has_element?(view, "#flash-error")
  end

  test "shows an error when moving out of bounds and clears it on a legal move", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/game/default")

    view |> element("#pento-palette rect[phx-value-name='i']:first-of-type") |> render_click()

    Enum.reduce_while(1..20, view, fn _i, v ->
      v |> element("#board-component") |> render_keydown(%{"key" => "ArrowLeft"})
      if has_element?(v, "#flash-error", "Out of bounds!"), do: {:halt, v}, else: {:cont, v}
    end)

    assert has_element?(view, "#flash-error", "Out of bounds!")

    view |> element("#board-component") |> render_keydown(%{"key" => "ArrowRight"})

    refute has_element?(view, "#flash-error")
  end
end
