require "test_helper"

class OsuApiServiceTest < ActiveSupport::TestCase
  API_COURSE = {
    "course" => { "subject" => "CSE", "catalogNumber" => "3241", "title" => "Introduction to Database Systems", "term" => "1258" },
    "sections" => [ { "classNumber" => "12345", "section" => "0010", "campus" => "COL", "meetings" => [] } ]
  }.freeze

  test "keeps the existing catalog when the API request fails" do
    OsuApiService.stub(:fetch_cse_courses, ->(**) { raise "API unavailable" }) do
      assert_raises(RuntimeError) { OsuApiService.reload_courses(campus: "col", term: "1258") }
    end
    assert_equal 2, Course.count
    assert_equal 2, Section.count
  end

  test "keeps the existing catalog when the API returns no courses" do
    OsuApiService.stub(:fetch_cse_courses, []) do
      error = assert_raises(RuntimeError) { OsuApiService.reload_courses(campus: "col", term: "1258") }
      assert_match "existing catalog was kept", error.message
    end
    assert_equal 2, Course.count
  end

  test "rolls back when none of the returned courses can be saved" do
    unusable = [{ "course" => { "subject" => "CSE" }, "sections" => [] }]
    OsuApiService.stub(:fetch_cse_courses, unusable) do
      assert_raises(RuntimeError) { OsuApiService.reload_courses(campus: "col", term: "1258") }
    end
    assert_equal 2, Course.count
    assert_equal 1, CoursePreference.count
  end

  test "replaces the catalog when the API returns courses" do
    OsuApiService.stub(:fetch_cse_courses, [API_COURSE]) do
      assert_equal 1, OsuApiService.reload_courses(campus: "col", term: "1258")
    end
    assert_equal ["CSE 3241"], Course.pluck(:course_number)
  end
end
