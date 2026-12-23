defmodule PentoWeb.ProductLive.Show do
  alias PentoWeb.Presence
  use PentoWeb, :live_view

  alias Pento.Catalog

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Product {@product.id}
        <:subtitle>This is a product record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/products"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/products/#{@product}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit product
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@product.name}</:item>
        <:item title="Description">{@product.description}</:item>
        <:item title="Unit price">{@product.unit_price}</:item>
        <:item title="Sku">{@product.sku}</:item>
      </.list>
      <img alt="product image" width="100" src={@product.image_upload} />
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    if connected?(socket) do
      Catalog.subscribe_products(socket.assigns.current_scope)
    end

    product = Catalog.get_product!(socket.assigns.current_scope, id)
    maybe_track_user(product, socket)

    {:ok,
     socket
     |> assign(:page_title, "Show Product")
     |> assign(:product, product)}
  end

  @impl true
  def handle_info(
        {:updated, %Pento.Catalog.Product{id: id} = product},
        %{assigns: %{product: %{id: id}}} = socket
      ) do
    {:noreply, assign(socket, :product, product)}
  end

  def handle_info(
        {:deleted, %Pento.Catalog.Product{id: id}},
        %{assigns: %{product: %{id: id}}} = socket
      ) do
    {:noreply,
     socket
     |> put_flash(:error, "The current product was deleted.")
     |> push_navigate(to: ~p"/products")}
  end

  def handle_info({type, %Pento.Catalog.Product{}}, socket)
      when type in [:created, :updated, :deleted] do
    {:noreply, socket}
  end

  defp maybe_track_user(
         product,
         %{assigns: %{live_action: :show, current_scope: current_scope}} = socket
       ) do
    if connected?(socket), do: Presence.track_user(self(), product, current_scope.user.email)
  end

  defp maybe_track_user(_product, _socket), do: nil
end
