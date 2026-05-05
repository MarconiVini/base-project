require "test_helper"

module Admin
  class JobConfigsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:admin)
      @job_config = job_configs(:clock_job)
      sign_in @admin
    end

    test "should get index" do
      get admin_job_configs_path
      assert_response :success
      assert_select "h1", "Configuracoes de Jobs"
    end

    test "should get show" do
      get admin_job_config_path(@job_config)
      assert_response :success
      assert_select "h1", text: @job_config.display_name
    end

    test "should get edit" do
      get edit_admin_job_config_path(@job_config)
      assert_response :success
      assert_select "h1", "Editar Configuracao"
    end

    test "should update job config" do
      patch admin_job_config_path(@job_config),
        params: { job_config: { display_name: "Novo Nome", max_monthly_executions: 200 } }

      assert_response :redirect
      follow_redirect!
      assert_response :success
      @job_config.reload
      assert_equal "Novo Nome", @job_config.display_name
      assert_equal 200, @job_config.max_monthly_executions
    end

    test "should not update with invalid params" do
      patch admin_job_config_path(@job_config),
        params: { job_config: { display_name: "", timeout_seconds: -1 } }

      assert_response :unprocessable_entity
      @job_config.reload
      assert_not_equal "", @job_config.display_name
    end

    test "should require admin authentication" do
      sign_out(:user)
      get admin_job_configs_path

      assert_response :redirect
    end
  end
end
