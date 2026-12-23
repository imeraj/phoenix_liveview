defmodule PentoWeb.Admin.DashboardLive.Index do
  @moduledoc false
  use PentoWeb, :live_view

  alias PentoWeb.Endpoint
  alias PentoWeb.Admin.DashboardLive.SurveyResults
  alias PentoWeb.Admin.UserActivityLive

  @survey_results_topic "survey_results"
  @user_activity_topic "user_activity"

  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto p-6">
      <h1 class="text-3xl font-bold mb-6">Admin Dashboard</h1>
      <.live_component
        module={PentoWeb.Admin.DashboardLive.SurveyResults}
        id={@survey_results_component_id}
      />

      <.live_component
        module={PentoWeb.Admin.UserActivityLive}
        id={@user_activity_component_id}
      />
    </div>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Endpoint.subscribe(@survey_results_topic)
      Endpoint.subscribe(@user_activity_topic)
    end

    {:ok,
     socket
     |> assign(:survey_results_component_id, "survey-results")
     |> assign(:user_activity_component_id, "user-activity")}
  end

  @impl true
  def handle_info(%{event: "ratings_created"}, socket) do
    send_update(SurveyResults, id: socket.assigns.survey_results_component_id)
    {:noreply, socket}
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket) do
    send_update(UserActivityLive, id: socket.assigns.user_activity_component_id)
    {:noreply, socket}
  end
end
