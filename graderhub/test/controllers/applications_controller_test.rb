require "test_helper"

class ApplicationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @application = applications(:student_autumn)
  end

  test "student cannot approve their own application" do
    sign_in users(:student)
    patch approve_application_url(@application)

    assert_redirected_to applications_url
    assert_equal "pending", @application.reload.status
  end

  test "student cannot reject an application" do
    sign_in users(:other_student)
    patch reject_application_url(@application)

    assert_redirected_to applications_url
    assert_equal "pending", @application.reload.status
  end

  test "instructor can approve an application" do
    sign_in users(:instructor)
    patch approve_application_url(@application)

    assert_redirected_to applications_url
    assert_equal "approved", @application.reload.status
  end

  test "admin can reject an application" do
    sign_in users(:admin)
    patch reject_application_url(@application)

    assert_equal "rejected", @application.reload.status
  end

  test "student cannot view another student's application" do
    sign_in users(:other_student)
    get application_url(@application)

    assert_redirected_to applications_url
  end

  test "student can view their own application" do
    sign_in users(:student)
    get application_url(@application)

    assert_response :success
  end

  test "instructor can view any application" do
    sign_in users(:instructor)
    get application_url(@application)

    assert_response :success
  end
end
