require "application_system_test_case"

class RootAnimationTest < ApplicationSystemTestCase
  teardown do
    Flipper.remove(:root_animation)
  end

  test "animation elements visible when feature flag enabled" do
    Flipper.enable(:root_animation)
    visit root_path
    assert_selector ".particle", minimum: 1
    assert_selector ".hero-gradient-animated", minimum: 1
  end

  test "animation elements not visible when feature flag disabled" do
    Flipper.disable(:root_animation)
    visit root_path
    assert_no_selector ".particle"
    assert_no_selector ".hero-gradient-animated"
  end
end
