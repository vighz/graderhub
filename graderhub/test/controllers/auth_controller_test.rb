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

  test "approved user can sign in" do
    post user_session_url, params: { user: { email: "student.1@osu.edu", password: "Password123!" } }
    assert_redirected_to courses_url
  end
end
