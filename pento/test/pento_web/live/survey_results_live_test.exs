defmodule PentoWeb.Live.SurveyResultsLiveTest do
  use PentoWeb.ConnCase

  alias PentoWeb.Admin.DashboardLive.SurveyResults
  alias Pento.Accounts
  alias Pento.Survey
  alias Pento.Catalog

  @create_product_attrs %{
    description: "test description",
    name: "Test Game",
    sku: 42,
    unit_price: 120.5
  }

  @create_user1_attrs %{
    email: "test@test.com",
    password: "secret"
  }

  @create_user2_attrs %{
    email: "another-person@email.com",
    password: "sercet"
  }

  @create_demogpraphic1_attrs %{
    gender: "female",
    year_of_birth: DateTime.utc_now().year - 15
  }

  @create_demogpraphic2_attrs %{
    gender: "male",
    year_of_birth: DateTime.utc_now().year - 30
  }

  defp product_fixture(scope, attrs \\ @create_product_attrs) do
    {:ok, product} = Catalog.create_product(scope, attrs)
    product
  end

  defp user_fixture(attrs \\ @create_user1_attrs) do
    {:ok, user} = Accounts.register_user(attrs)
    user
  end

  defp demographic_fixture(scope, attrs \\ @create_demogpraphic1_attrs) do
    attrs = Map.merge(attrs, %{user_id: scope.user.id})

    {:ok, demographic} = Survey.create_demographic(scope, attrs)
    demographic
  end

  defp rating_fixture(scope, stars, product) do
    {:ok, rating} =
      Survey.create_rating(scope, %{
        stars: stars,
        user_id: scope.user.id,
        product_id: product.id
      })

    rating
  end

  defp socket_fixture do
    %Phoenix.LiveView.Socket{}
  end

  setup context do
    register_and_log_in_user(context)
  end

  describe "Socket state" do
    setup %{conn: conn, user: user, scope: scope} do
      socket = socket_fixture()
      product = product_fixture(scope)
      demographic = demographic_fixture(scope)
      user2 = user_fixture(@create_user2_attrs)
      scope2 = Accounts.Scope.for_user(user2)
      demographic_fixture(scope2, @create_demogpraphic2_attrs)
      [user2: user2, scope2: scope2, socket: socket, product: product]
    end

    test "no ratings exist", %{socket: socket} do
      socket =
        socket
        |> SurveyResults.assign_age_group_filter()
        |> SurveyResults.assign_products_with_average_ratings()

      [{"Test Game", 0}] = socket.assigns.products_with_average_ratings
    end

    test "ratings exists", %{socket: socket, product: product, scope2: scope} do
      ratings = rating_fixture(scope, 2, product)

      socket =
        socket
        |> SurveyResults.assign_age_group_filter()
        |> SurveyResults.assign_products_with_average_ratings()

      [{"Test Game", 2.0}] = socket.assigns.products_with_average_ratings
    end
  end
end
