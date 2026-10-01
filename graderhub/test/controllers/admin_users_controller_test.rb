require "test_helper"

class AdminUsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pending = User.create!(email: "newprof.8@osu.edu", password: "Password123!", role: :instructor)
  end

  test "admin sees pending requests and the filterable user list" do
    sign_in users(:admin)
    get admin_users_index_url
    assert_response :success
    assert_select ".gh-mini-item", text: /newprof\.8@osu\.edu/
    assert_select "[data-controller=list-filter] tr[data-list-filter-target=item]", User.count
  end

  test "admin can approve a pending account" do
    sign_in users(:admin)
    patch approve_admin_user_url(@pending)
    assert @pending.reload.approved?
  end

  test "admin can reject a pending account" do
    sign_in users(:admin)
    assert_difference("User.count", -1) { delete reject_admin_user_url(@pending) }
  end

  test "reject never deletes an active account" do
    sign_in users(:admin)
    assert_no_difference("User.count") { delete reject_admin_user_url(users(:student)) }
    assert_no_difference("User.count") { delete reject_admin_user_url(users(:admin)) }
    assert_redirected_to admin_users_index_url
  end

  test "non-admins cannot manage users" do
    sign_in users(:instructor)
    assert_no_difference("User.count") { delete reject_admin_user_url(@pending) }
    assert_not @pending.reload.approved?
  end
end
