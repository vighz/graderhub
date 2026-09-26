require "test_helper"

class CoursesControllerTest < ActionDispatch::IntegrationTest
  test "guests can browse the catalog without admin controls" do
    get courses_url
    assert_response :success
    assert_select "a", text: "Add New Course", count: 0
    assert_select "button[data-bs-target='#reloadModal']", count: 0
  end

  test "admins see catalog controls and the reload dialog asks for confirmation" do
    sign_in users(:admin)
    get courses_url
    assert_response :success
    assert_select "a", text: "Add New Course"
    assert_select "button[data-bs-target='#reloadModal']"
    assert_select "#reloadModal form[data-turbo-confirm]"
  end

  test "course delete links ask for confirmation" do
    sign_in users(:admin)
    get course_url(courses(:software_one))
    assert_select "a[data-turbo-method='delete'][data-turbo-confirm]", minimum: 1
  end

  test "results render inside a frame the filter form targets" do
    get courses_url
    assert_select "form[data-turbo-frame='course_results'][data-controller='autosubmit']"
    assert_select "turbo-frame#course_results tbody tr", 2
  end

  test "search narrows results and highlights the match" do
    get courses_url(search: "software ii")
    assert_select "turbo-frame#course_results tbody tr", 1
    assert_select "turbo-frame#course_results mark", text: "Software II"
  end

  test "an empty search result explains how to recover" do
    get courses_url(search: "zzzz")
    assert_select ".gh-empty h2", text: "No courses found"
    assert_select ".gh-empty a", text: "clear filters"
  end

  test "non-admins cannot trigger a catalog reload" do
    sign_in users(:student)
    assert_no_difference("Course.count") do
      post reload_courses_url
    end
    assert_redirected_to root_url
  end
end
