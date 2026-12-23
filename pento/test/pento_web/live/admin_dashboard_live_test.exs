defmodule PentoWeb.AdminDashboardLiveTest do
  use PentoWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Pento.Accounts
  alias Pento.Catalog
  alias Pento.Survey

  @create_product_attrs %{
    description: "test description",
    name: "Test Game",
    sku: 42,
    unit_price: 120.5
  }
  @create_user2_attrs %{email: "another-person@email.com", password: "password123456"}
  @create_demographic_over_35_attrs %{
    gender: "female",
    year_of_birth: DateTime.utc_now().year - 40
  }
  @create_demographic_18_to_25_attrs %{
    gender: "male",
    year_of_birth: DateTime.utc_now().year - 22
  }

  defp product_fixture(scope, attrs \\ @create_product_attrs) do
    {:ok, product} = Catalog.create_product(scope, attrs)
    product
  end

  defp user_fixture(attrs) do
    {:ok, user} = Accounts.register_user(attrs)
    user
  end

  defp demographic_fixture(scope, attrs) do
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

  setup :register_and_log_in_user

  describe "Survey Results" do
    setup %{conn: conn, scope: scope} do
      product = product_fixture(scope)
      user2 = user_fixture(@create_user2_attrs)
      scope2 = Accounts.Scope.for_user(user2)

      demographic_fixture(scope, @create_demographic_over_35_attrs)
      demographic_fixture(scope2, @create_demographic_18_to_25_attrs)

      %{conn: conn, product: product, scope: scope, scope2: scope2}
    end

    test "it filters by age_group", %{conn: conn, product: product, scope: scope, scope2: scope2} do
      rating_fixture(scope, 5, product)
      rating_fixture(scope2, 2, product)

      {:ok, view, _html} = live(conn, ~p"/admin/dashboard")

      assert has_element?(view, "#survey-results-chart")
      html = render(view)
      assert html =~ "Test Game"
      assert html =~ "<title>3.50</title>"

      html =
        view
        |> element("#age-group-form")
        |> render_change(%{"age_group_filter" => "18 to 25"})

      assert html =~ "<title>2.00</title>"
      refute html =~ "<title>3.50</title>"

      html =
        view
        |> element("#age-group-form")
        |> render_change(%{"age_group_filter" => "35 and up"})

      assert html =~ "<title>5.00</title>"
      refute html =~ "<title>2.00</title>"
    end

    test "it updates to display newly created ratings", %{
      conn: conn,
      product: product,
      scope: scope
    } do
      {:ok, view, _html} = live(conn, ~p"/admin/dashboard")

      assert has_element?(view, "#survey-results-chart")
      assert render(view) =~ ~r/<title\s*>0<\/title>/

      rating_fixture(scope, 5, product)
      PentoWeb.Endpoint.broadcast("survey_results", "ratings_created", %{})

      assert render(view) =~ "<title>5.00</title>"
      refute render(view) =~ ~r/<title\s*>0<\/title>/
    end
  end
end
