require "test_helper"

class AdminDashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @section = sections(:software_one_autumn)
  end

  test "admin can view the dashboard" do
    sign_in users(:admin)
    get admin_dashboard_url
    assert_response :success
  end

  test "non-admin is redirected away from the dashboard" do
    sign_in users(:instructor)
    get admin_dashboard_url
    assert_redirected_to root_url
  end

  test "admin can update graders required inline" do
    sign_in users(:admin)
    patch admin_update_section_graders_url(@section), params: { graders_required: 4 }, as: :json

    assert_response :success
    assert_equal true, response.parsed_body["success"]
    assert_equal 4, @section.reload.graders_required
  end

  test "invalid graders required value is rejected" do
    sign_in users(:admin)
    patch admin_update_section_graders_url(@section), params: { graders_required: -1 }, as: :json

    assert_response :unprocessable_entity
    assert_equal 2, @section.reload.graders_required
  end

  test "instructor cannot update graders required" do
    sign_in users(:instructor)
    patch admin_update_section_graders_url(@section), params: { graders_required: 9 }, as: :json

    assert_equal 2, @section.reload.graders_required
  end
end
