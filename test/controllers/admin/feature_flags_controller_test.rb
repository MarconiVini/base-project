require "test_helper"

module Admin
  class FeatureFlagsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:admin)
      sign_in @admin
    end

    teardown do
      Flipper.remove(:test_flag)
      Flipper.remove(:deletable_flag)
      Flipper.remove(:new_feature)
    end

    test "should get index" do
      get admin_feature_flags_path
      assert_response :success
      assert_select "h1", text: "Feature Flags"
    end

    test "should create a new feature flag" do
      assert_difference -> { Flipper.features.size }, 1 do
        post admin_feature_flags_path, params: { feature_name: "new_feature" }
      end

      assert_redirected_to admin_feature_flags_path
      follow_redirect!
      assert_select "[role='alert']", /criada com sucesso/
    end

    test "should not create feature flag with invalid name" do
      assert_no_difference -> { Flipper.features.size } do
        post admin_feature_flags_path, params: { feature_name: "Invalid Name!" }
      end

      assert_redirected_to admin_feature_flags_path
      follow_redirect!
      assert_select "[role='alert']", /Nome invalido/
    end

    test "should enable a feature flag" do
      Flipper.add(:test_flag)
      Flipper.disable(:test_flag)

      patch admin_feature_flag_path("test_flag"), params: { enabled: "true" }

      assert Flipper.enabled?(:test_flag)
      assert_redirected_to admin_feature_flags_path
      follow_redirect!
      assert_select "[role='alert']", /atualizada com sucesso/
    end

    test "should disable a feature flag" do
      Flipper.add(:test_flag)
      Flipper.enable(:test_flag)

      patch admin_feature_flag_path("test_flag"), params: { enabled: "false" }

      assert_not Flipper.enabled?(:test_flag)
      assert_redirected_to admin_feature_flags_path
    end

    test "should destroy a feature flag" do
      Flipper.add(:deletable_flag)

      assert_difference -> { Flipper.features.size }, -1 do
        delete admin_feature_flag_path("deletable_flag")
      end

      assert_redirected_to admin_feature_flags_path
      follow_redirect!
      assert_select "[role='alert']", /removida com sucesso/
    end

    test "should require admin authentication" do
      sign_out(:user)
      get admin_feature_flags_path
      assert_response :redirect
    end
  end
end
