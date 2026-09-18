require "test_helper"

class SectionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @course = courses(:software_one)
    @section = sections(:software_one_autumn)
    @params = { section: { semester_id: semesters(:spring).id, section_number: "0030", schedule: "MW 2:00-3:20" } }
  end

  test "guest cannot create a section" do
    assert_no_difference("Section.count") do
      post course_sections_url(@course), params: @params
    end
    assert_redirected_to new_user_session_url
  end

  test "student cannot create a section" do
    sign_in users(:student)
    assert_no_difference("Section.count") do
      post course_sections_url(@course), params: @params
    end
    assert_redirected_to root_url
  end

  test "instructor cannot delete a section" do
    sign_in users(:instructor)
    assert_no_difference("Section.count") do
      delete course_section_url(@course, @section)
    end
  end

  test "admin can create a section" do
    sign_in users(:admin)
    assert_difference("Section.count", 1) do
      post course_sections_url(@course), params: @params
    end
    assert_redirected_to course_sections_url(@course)
  end

  test "signed in users can browse sections" do
    sign_in users(:student)
    get course_sections_url(@course)
    assert_response :success
    get course_section_url(@course, @section)
    assert_response :success
  end

  test "admin can open the new and edit forms" do
    sign_in users(:admin)
    get new_course_section_url(@course)
    assert_response :success
    get edit_course_section_url(@course, @section)
    assert_response :success
  end

  test "admin can delete a section" do
    sign_in users(:admin)
    assert_difference("Section.count", -1) do
      delete course_section_url(@course, @section)
    end
  end
end
