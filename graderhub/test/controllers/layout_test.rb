require "test_helper"

class LayoutTest < ActionDispatch::IntegrationTest
  test "guests see log in and sign up actions" do
    get courses_url
    assert_select ".gh-nav a", text: "Log in"
    assert_select ".gh-nav a", text: "Sign up"
    assert_select ".gh-nav .dropdown-toggle", text: /Admin/, count: 0
  end

  test "current section is marked active" do
    get courses_url
    assert_select ".gh-nav a.nav-link.active[aria-current=page]", text: /Courses/
  end

  test "admins get the admin menu with a pending approval count" do
    User.create!(email: "pending.9@osu.edu", password: "Password123!", role: :instructor)
    sign_in users(:admin)
    get courses_url

    assert_select ".gh-nav .dropdown-toggle", text: /Admin/
    assert_select ".gh-nav .dropdown-toggle .gh-count", text: "1"
    assert_select ".gh-account .gh-avatar", text: "AA"
  end

  test "students do not see staff navigation" do
    sign_in users(:student)
    get courses_url
    assert_select ".gh-nav a", text: /Recommendations/, count: 0
    assert_select ".gh-nav a", text: /Applications/
  end

  test "flash messages render as toasts" do
    sign_in users(:admin)
    delete course_url(courses(:software_two))
    follow_redirect!
    assert_select ".gh-toasts .gh-toast-success"
  end
end
