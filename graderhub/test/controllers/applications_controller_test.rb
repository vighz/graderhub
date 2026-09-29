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

  test "edit form keeps saved interest level and notes" do
    sign_in users(:student)
    get edit_application_url(@application)

    assert_response :success
    assert_select "select[name='course_preferences[][interest_level]'] option[selected][value='high']", 1
    assert_select "input[name='course_preferences[][notes]'][value='Enjoyed this course']", 1
  end

  test "updating an application keeps preference details" do
    sign_in users(:student)
    patch application_url(@application), params: {
      application: { available_hours: 12 },
      course_preferences: [
        { course_id: courses(:software_one).id, preference_rank: 1, interest_level: "high", notes: "Enjoyed this course" },
        { course_id: "", preference_rank: 2, interest_level: "medium", notes: "" }
      ]
    }

    assert_redirected_to application_url(@application)
    preference = @application.reload.course_preferences.sole
    assert_equal "high", preference.interest_level
    assert_equal 12, @application.available_hours
  end

  test "picking the same course twice saves nothing and shows the error" do
    sign_in users(:other_student)
    course = courses(:software_two)

    assert_no_difference(["Application.count", "CoursePreference.count"]) do
      post applications_url, params: {
        application: { term: "1258", available_hours: 8 },
        course_preferences: [
          { course_id: course.id, preference_rank: 1, interest_level: "high" },
          { course_id: course.id, preference_rank: 2, interest_level: "low" }
        ]
      }
    end
    assert_response :unprocessable_entity
    assert_match "already added to this application", response.body
    assert_select "form[action='#{applications_path}']"
  end

  test "student can submit an application with ranked courses" do
    sign_in users(:other_student)

    assert_difference("Application.count", 1) do
      assert_difference("CoursePreference.count", 2) do
        post applications_url, params: {
          application: { term: "1258", available_hours: 8 },
          course_preferences: [
            { course_id: courses(:software_two).id, preference_rank: 1, interest_level: "high" },
            { course_id: courses(:software_one).id, preference_rank: 2, interest_level: "low" }
          ]
        }
      end
    end
  end

  test "ranks are renumbered without gaps in the submitted order" do
    sign_in users(:other_student)
    post applications_url, params: {
      application: { term: "1258", available_hours: 6 },
      course_preferences: [
        { course_id: "", preference_rank: 1 },
        { course_id: courses(:software_two).id, preference_rank: 3, interest_level: "low" },
        { course_id: courses(:software_one).id, preference_rank: 2, interest_level: "high" }
      ]
    }

    ranked = Application.order(:created_at).last.course_preferences.order(:preference_rank)
    assert_equal [1, 2], ranked.map(&:preference_rank)
    assert_equal [courses(:software_one), courses(:software_two)], ranked.map(&:course)
  end

  test "form renders a reorderable list of five slots" do
    sign_in users(:other_student)
    get new_application_url
    assert_select "[data-controller=rank-list] li[data-rank-list-target=item]", 5
    assert_select "[data-action='rank-list#moveUp']", 5
  end

  test "staff see status tabs with counts" do
    sign_in users(:admin)
    get applications_url(status: "pending")
    assert_select "#application_tabs .gh-tab.is-active", text: /Pending\s+1/
    assert_select "#applications tr##{ActionView::RecordIdentifier.dom_id(@application)}"
  end

  test "approving over turbo stream updates the row, the tabs and offers undo" do
    sign_in users(:instructor)
    patch approve_application_url(@application), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_equal "approved", @application.reload.status
    assert_select "turbo-stream[action=replace][target=#{ActionView::RecordIdentifier.dom_id(@application)}]"
    assert_select "turbo-stream[action=replace][target=application_tabs]"
    assert_select "turbo-stream[action=append][target=toasts] form[action='#{reopen_application_path(@application)}']"
  end

  test "deciding from a filtered tab removes the row from that list" do
    sign_in users(:admin)
    patch reject_application_url(@application, status: "pending"), as: :turbo_stream
    assert_select "turbo-stream[action=remove][target=#{ActionView::RecordIdentifier.dom_id(@application)}]"
  end

  test "undo moves a decision back to pending and restores the row" do
    @application.reject!
    sign_in users(:admin)
    patch reopen_application_url(@application, status: "pending"), as: :turbo_stream

    assert_equal "pending", @application.reload.status
    assert_select "turbo-stream[action=prepend][target=applications]"
    assert_select "turbo-stream[action=append][target=toasts] form", 0
  end

  test "students cannot undo decisions" do
    @application.approve!
    sign_in users(:student)
    patch reopen_application_url(@application)
    assert_equal "approved", @application.reload.status
  end

  test "deciding from the details page returns there" do
    sign_in users(:admin)
    patch approve_application_url(@application, return_to: "show")
    assert_redirected_to application_url(@application)
  end

  test "instructor can view any application" do
    sign_in users(:instructor)
    get application_url(@application)

    assert_response :success
  end
end
