require "test_helper"

class SemestersControllerTest < ActionDispatch::IntegrationTest
  test "guest cannot delete a semester" do
    assert_no_difference("Semester.count") do
      delete semester_url(semesters(:spring))
    end
    assert_redirected_to new_user_session_url
  end

  test "student cannot create a semester" do
    sign_in users(:student)
    assert_no_difference("Semester.count") do
      post semesters_url, params: { semester: { name: "Summer 2026" } }
    end
    assert_redirected_to root_url
  end
end
