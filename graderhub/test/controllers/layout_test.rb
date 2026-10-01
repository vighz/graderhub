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

  test "command palette lists courses and guest actions" do
    get courses_url
    assert_select "dialog.gh-palette .gh-palette-item", text: /Log in/
    assert_select "dialog.gh-palette .gh-palette-item[href='#{course_path(courses(:software_one))}'] .gh-palette-hint", text: "CSE 2221"
    assert_select "button.gh-palette-trigger[data-action='palette#open']"
  end

  test "command palette entries follow the user's role" do
    sign_in users(:student)
    get courses_url
    assert_select ".gh-palette-item", text: /Start a new application/
    assert_select ".gh-palette-item", text: /Admin dashboard/, count: 0
    assert_select ".gh-palette-item", text: /Recommend a student/, count: 0

    sign_out :user
    sign_in users(:admin)
    get courses_url
    assert_select ".gh-palette-item[href='#{admin_dashboard_path}']"
    assert_select ".gh-palette-item[data-command=theme]"
  end

  test "flash messages render as toasts" do
    sign_in users(:admin)
    delete course_url(courses(:software_two))
    follow_redirect!
    assert_select ".gh-toasts .gh-toast-success"
  end
end
