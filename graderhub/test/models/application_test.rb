require "test_helper"

class ApplicationTest < ActiveSupport::TestCase
  test "decodes OSU term codes by season digit" do
    assert_equal "Autumn 2025", Application.term_label("1258")
    assert_equal "Summer 2025", Application.term_label("1254")
    assert_equal "Spring 2025", Application.term_label("1252")
    assert_equal "Autumn 2024", Application.term_label("1248")
    assert_equal "Spring 2026", Application.term_label("1262")
  end

  test "falls back to the raw value for unknown codes" do
    assert_equal "Fall", Application.term_label("Fall")
    assert_equal "1259", Application.term_label("1259")
  end

  test "term options pair labels with codes" do
    assert_includes Application.term_options, ["Spring 2025", "1252"]
    assert_includes Application.term_options, ["Summer 2025", "1254"]
  end

  test "term_name uses the decoded label" do
    assert_equal "Autumn 2025", applications(:student_autumn).term_name
  end
end
