require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "renders the landing page" do
    get root_url
    assert_response :success
  end

  test "layout loads the icon font and no missing manifest" do
    get root_url
    assert_select "link[href*='bootstrap-icons']", 1
    assert_select "link[rel='manifest']", 0
  end
end
