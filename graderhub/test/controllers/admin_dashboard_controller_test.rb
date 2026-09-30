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

  test "dashboard KPIs reflect staffing" do
    sign_in users(:admin)
    get admin_dashboard_url
    # 3 positions required (2 + 1), 1 assigned
    assert_select "[data-staffing-target=open]", text: "2"
    assert_select "[data-staffing-target=percent]", text: "33"
    assert_select "[data-staffing-target=needing]", text: "1"
  end

  test "each section gets an inline stepper" do
    sign_in users(:admin)
    get admin_dashboard_url
    assert_select "li[data-controller=stepper]", 2
    assert_select "li[data-controller=stepper][data-stepper-url-value='#{admin_update_section_graders_path(@section)}']"
    assert_select "#section-row-#{@section.id}[data-state=open]"
  end

  test "pending applications are listed for review" do
    sign_in users(:admin)
    get admin_dashboard_url
    assert_select ".gh-mini-item[href='#{application_path(applications(:student_autumn))}']"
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
    assert_equal 4, response.parsed_body["graders_needed"]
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
