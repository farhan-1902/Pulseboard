require "test_helper"

class Api::V1::MetricsControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get api_v1_metrics_create_url
    assert_response :success
  end
end
