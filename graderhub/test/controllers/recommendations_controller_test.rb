require "test_helper"

class RecommendationsControllerTest < ActionDispatch::IntegrationTest
  def recommend(email)
    post recommendations_url, params: {
      student_email: email,
      student_name: "Test Person",
      recommendation: { recommendation_type: "general_endorsement", message: "Strong, reliable student in my course." }
    }
  end

  test "instructor can recommend an existing student" do
    sign_in users(:instructor)
    assert_difference("Recommendation.count", 1) { recommend("student.1@osu.edu") }
    assert_redirected_to recommendations_url
  end

  test "recommending a new email creates a pending student" do
    sign_in users(:instructor)
    assert_difference(["Recommendation.count", "User.count"], 1) { recommend("newperson.7@osu.edu") }
    assert User.find_by(email: "newperson.7@osu.edu").student?
  end

  test "recommending an admin email does not demote the admin" do
    sign_in users(:instructor)
    assert_no_difference("Recommendation.count") { recommend("admin.1@osu.edu") }

    assert_response :unprocessable_entity
    assert users(:admin).reload.admin?
  end

  test "recommending another instructor does not change their role" do
    sign_in users(:admin)
    recommend("instructor.1@osu.edu")
    assert users(:instructor).reload.instructor?
  end

  test "students cannot submit recommendations" do
    sign_in users(:student)
    assert_no_difference("Recommendation.count") { recommend("student.2@osu.edu") }
    assert_redirected_to root_url
  end
end
