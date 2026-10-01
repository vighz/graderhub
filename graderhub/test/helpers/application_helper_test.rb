require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "initials come from the name and skip honorifics" do
    assert_equal "MC", initials_for(User.new(name: "Prof. Michael Chen", email: "chen.2@osu.edu"))
    assert_equal "SJ", initials_for(User.new(name: "Dr. Sarah Johnson", email: "johnson.1@osu.edu"))
  end

  test "initials fall back to the email" do
    assert_equal "S1", initials_for(User.new(email: "student.1@osu.edu"))
  end

  test "status badges include an icon and a label" do
    html = status_badge("approved")
    assert_includes html, "bi-check-circle"
    assert_includes html, "Approved"
  end
end
