require "test_helper"

class AuthControllerTest < ActionDispatch::IntegrationTest
  test "renders the login page" do
    get new_user_session_url
    assert_response :success
  end

  test "renders the signup page" do
    get new_user_registration_url
    assert_response :success
  end

  test "renders the password reset page" do
    get new_user_password_url
    assert_response :success
  end

  test "instructor signup cannot approve itself" do
    post user_registration_url, params: {
      user: { email: "newprof.3@osu.edu", password: "Password123!", password_confirmation: "Password123!",
              role: "instructor", approved: "1" }
    }
    assert_not User.find_by(email: "newprof.3@osu.edu").approved?
  end

  test "signup offers role cards and password reveal toggles" do
    get new_user_registration_url
    assert_select "input[type=radio][name='user[role]']", 3
    assert_select "input[type=radio][name='user[role]'][value=student][checked]"
    assert_select "[data-controller=password-visibility]", 2
  end

  test "student signup through the role picker is approved" do
    post user_registration_url, params: {
      user: { email: "fresh.5@osu.edu", password: "Password123!", password_confirmation: "Password123!", role: "student" }
    }
    assert User.find_by(email: "fresh.5@osu.edu").approved?
  end

  test "signup errors are listed on the form" do
    post user_registration_url, params: { user: { email: "bad-email", password: "x", password_confirmation: "y", role: "student" } }
    assert_response :unprocessable_entity
    assert_select ".alert-danger li", minimum: 1
  end

  test "password reset form links back to log in" do
    token = users(:student).send_reset_password_instructions
    get edit_user_password_url(reset_password_token: token)

    assert_response :success
    assert_select "a[href='#{new_user_session_path}']", text: "Back to log in"
  end

  test "approved user can sign in" do
    post user_session_url, params: { user: { email: "student.1@osu.edu", password: "Password123!" } }
    assert_redirected_to courses_url
  end
end
