defmodule PentoWeb.SurveyLive.Index do
  use PentoWeb, :live_view

  alias Pento.Catalog
  alias Pento.Survey
  alias PentoWeb.SurveyLive.Component
  alias PentoWeb.DemographicLive
  alias PentoWeb.RatingLive
  alias PentoWeb.Endpoint

  @survey_results_topic "survey_results"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <Component.hero content="Survey">
        Please fill out our survey
      </Component.hero>
      <div class="container mx-auto px-4 py-8 max-w-4xl">
        <%= if @demographic do %>
          <DemographicLive.Show.details demographic={@demographic} />
          <RatingLive.Index.product_list
            products={@products}
            current_scope={@current_scope}
          />
        <% else %>
          <.live_component
            module={DemographicLive.Form}
            id="demographic-form"
            current_scope={@current_scope}
          />
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign_demographic()
      |> assign_products()

    {:ok, socket}
  end

  @impl true
  def handle_info({:created_demographic, demographic}, socket) do
    socket = handle_demographc_created(socket, demographic)
    {:noreply, socket}
  end

  @impl true
  def handle_info({:created_rating, product, product_index}, socket) do
    socket = handle_rating_created(socket, product, product_index)
    {:noreply, socket}
  end

  defp handle_demographc_created(socket, demographic) do
    socket
    |> put_flash(:info, "Demographic created successfully")
    |> assign(:demographic, demographic)
  end

  defp handle_rating_created(socket, product, product_index) do
    Endpoint.broadcast(@survey_results_topic, "ratings_created", %{})
    current_products = socket.assigns.products
    products = List.replace_at(current_products, product_index, product)

    socket
    |> put_flash(:info, "Rating created successfully")
    |> assign(:products, products)
  end

  defp assign_demographic(socket) do
    demographic = Survey.get_demographic_by_user(socket.assigns.current_scope)
    assign(socket, :demographic, demographic)
  end

  defp assign_products(socket) do
    products = Catalog.list_products_with_user_ratings(socket.assigns.current_scope)
    assign(socket, :products, products)
  end
end
