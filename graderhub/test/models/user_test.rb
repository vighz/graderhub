require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(role, **attrs)
    User.new(email: "new.#{rand(10_000)}@osu.edu", password: "Password123!", role: role, **attrs)
  end

  test "students are approved automatically" do
    user = build_user(:student)
    user.save!
    assert user.approved?
  end

  test "instructors wait for approval by default" do
    user = build_user(:instructor)
    user.save!
    assert_not user.approved?
  end

  test "a role is required" do
    user = User.new(email: "norole.4@osu.edu", password: "Password123!")
    assert_not user.valid?
    assert_includes user.errors[:role], "can't be blank"
  end

  test "an explicit approval is kept" do
    user = build_user(:instructor, approved: true)
    user.save!
    assert user.approved?
  end
end
