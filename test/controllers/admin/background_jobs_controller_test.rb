require "test_helper"

module Admin
  class BackgroundJobsControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:admin)
      @job_config = job_configs(:clock_job)
      sign_in @admin
    end

    test "should get index" do
      get admin_background_jobs_url
      assert_response :success
      assert_select "h1", text: "Background Jobs"
    end

    test "should get show" do
      get admin_background_job_url(@job_config)
      assert_response :success
      assert_select "h1", text: @job_config.display_name
    end

    test "should execute job successfully" do
      assert_difference "JobExecution.count", 1 do
        post execute_admin_background_job_url(@job_config)
      end

      assert_redirected_to admin_background_job_path(@job_config)
      follow_redirect!
      assert_select "[role='alert']", text: /Job enfileirado com sucesso/
    end

    test "should not execute inactive job" do
      inactive_config = job_configs(:inactive_job)

      assert_no_difference "JobExecution.count" do
        post execute_admin_background_job_url(inactive_config)
      end

      assert_redirected_to admin_background_job_path(inactive_config)
      follow_redirect!
      assert_select "[role='alert']", text: /inativo/
    end

    test "should not execute when monthly limit exceeded" do
      @job_config.update!(max_monthly_executions: 1)
      # Create one execution to hit the limit
      JobExecution.create!(job_config: @job_config, parameters: {}, status: "success")

      assert_no_difference "JobExecution.count" do
        post execute_admin_background_job_url(@job_config)
      end

      assert_redirected_to admin_background_job_path(@job_config)
      follow_redirect!
      assert_select "[role='alert']", text: /Limite mensal excedido/
    end
  end
end
