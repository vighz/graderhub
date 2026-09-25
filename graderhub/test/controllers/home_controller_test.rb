require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "renders the landing page" do
    get root_url
    assert_response :success
  end

  test "layout loads the icon font and no missing manifest" do
    get root_url
    assert_select "link[href*='bootstrap-icons']", 1
    assert_select "link[rel='manifest']", 0
  end

  test "guests are invited to apply" do
    get root_url
    assert_select ".gh-hero a[href='#{new_user_registration_path}']", text: /Apply to grade/
  end

  test "stats and staffing preview use live data" do
    get root_url
    # software_one_autumn needs 2 graders, software_two_spring is fully staffed
    assert_select ".gh-stat-value[data-counter-to-value='2']", text: "2"
    assert_select ".gh-preview-row", 2
    assert_select ".gh-preview .badge", text: "Needs 2"
  end

  test "students with an application are sent to it" do
    sign_in users(:student)
    get root_url
    assert_select ".gh-hero a[href='#{application_path(applications(:student_autumn))}']", text: /View my application/
  end

  test "students without an application are asked to start one" do
    sign_in users(:other_student)
    get root_url
    assert_select ".gh-hero a[href='#{new_application_path}']", text: /Start my application/
  end

  test "admins are pointed at the dashboard" do
    sign_in users(:admin)
    get root_url
    assert_select ".gh-hero a[href='#{admin_dashboard_path}']"
  end
end
