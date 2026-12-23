defmodule PentoWeb.Admin.DashboardLive.SurveyResults do
  @moduledoc false

  use PentoWeb, :live_component

  alias Pento.Catalog
  alias Contex.Plot

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_age_group_filter()
     |> assign_products_with_average_ratings()
     |> assign_dataset()
     |> assign_chart()
     |> assign_chart_svg()}
  end

  def handle_event("age_group_filter", %{"age_group_filter" => age_group_filter}, socket) do
    assign(socket, :age_group_filter, age_group_filter)

    {:noreply,
     socket
     |> assign_age_group_filter()
     |> assign_products_with_average_ratings()
     |> assign_dataset()
     |> assign_chart()
     |> assign_chart_svg()}
  end

  defp assign_age_group_filter(socket, %{assigns: %{age_group_filter: age_group_filter}}) do
    assign(socket, :age_group_filter, age_group_filter)
  end

  defp assign_age_group_filter(socket) do
    assign(socket, :age_group_filter, :all)
  end

  defp assign_products_with_average_ratings(
         %{assigns: %{age_group_filter: age_group_filter}} = socket
       ) do
    assign(
      socket,
      :products_with_average_ratings,
      Catalog.get_products_with_average_ratings(age_group_filter)
    )
  end

  defp assign_dataset(
         %{assigns: %{products_with_average_ratings: products_with_average_ratings}} = socket
       ) do
    assign(socket, :dataset, make_bar_chart_dataset(products_with_average_ratings))
  end

  defp make_bar_chart_dataset([]), do: nil

  defp make_bar_chart_dataset(data) do
    Contex.Dataset.new(data, ["product", "stars"])
  end

  defp assign_chart(%{assigns: %{dataset: nil}} = socket) do
    assign(socket, :chart, nil)
  end

  defp assign_chart(%{assigns: %{dataset: dataset}} = socket) do
    assign(socket, :chart, make_bar_chart(dataset))
  end

  defp make_bar_chart(dataset) do
    Contex.BarChart.new(dataset,
      mapping: %{category_col: "product", value_cols: ["stars"]},
      data_labels: true
    )
  end

  defp assign_chart_svg(%{assigns: %{chart: nil}} = socket) do
    assign(socket, :chart_svg, "")
  end

  defp assign_chart_svg(%{assigns: %{chart: chart}} = socket) do
    assign(socket, :chart_svg, render_bar_chart(chart))
  end

  defp render_bar_chart(chart) do
    Plot.new(500, 400, chart)
    |> Plot.titles(title(), subtitle())
    |> Plot.axis_labels(x_axis(), y_axis())
    |> Plot.to_svg()
  end

  defp title, do: "Product Ratings"
  defp subtitle, do: "average start ratings per product"
  defp x_axis, do: "products"
  defp y_axis, do: "stars"
end
