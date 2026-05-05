require "test_helper"

class JobExecutionServiceTest < ActiveSupport::TestCase
  fixtures :job_configs, :job_executions

  setup do
    @limited_config = job_configs(:limited_job)
    @clock_config = job_configs(:clock_job)
    @inactive_config = job_configs(:inactive_job)
  end

  test "should create JobExecution with valid parameters" do
    assert_difference "JobExecution.count", 1 do
      execution = JobExecutionService.execute("ClockJob", parameters: {})

      assert_instance_of JobExecution, execution
      assert_equal @clock_config, execution.job_config
      assert_equal "pending", execution.status
    end
  end

  test "should raise JobNotFoundError for unknown job" do
    error = assert_raises(JobExecutionService::JobNotFoundError) do
      JobExecutionService.execute("UnknownJob")
    end
    assert_match(/nao encontrado/, error.message)
  end

  test "should raise JobInactiveError for inactive job" do
    error = assert_raises(JobExecutionService::JobInactiveError) do
      JobExecutionService.execute("InactiveJob")
    end
    assert_match(/esta inativo/, error.message)
  end

  test "should raise RateLimitExceededError when monthly limit exceeded" do
    @limited_config.update!(max_monthly_executions: 1)

    error = assert_raises(JobExecutionService::RateLimitExceededError) do
      JobExecutionService.execute("LimitedJob")
    end
    assert_match(/Limite mensal excedido/, error.message)
  end

  test "should allow execution when unlimited" do
    assert_difference "JobExecution.count", 1 do
      execution = JobExecutionService.execute("ClockJob", parameters: { test: true })
      assert_equal @clock_config, execution.job_config
    end
  end

  test "should convert parameters to indifferent access" do
    execution = JobExecutionService.execute(
      "ClockJob",
      parameters: { "string_key" => "value", symbol_key: "value2" }
    )

    assert_equal "value", execution.parameters["string_key"]
    assert_equal "value2", execution.parameters["symbol_key"]
  end

  test "record_result should update execution with success" do
    execution = job_executions(:clock_pending)

    JobExecutionService.record_result(
      execution.id,
      success: true,
      message: "Processado com sucesso",
      data: { "timestamp" => "2026-04-28T12:00:00-03:00" }
    )

    execution.reload
    assert_equal "success", execution.status
    assert execution.completed_at.present?
    assert_equal true, execution.response["success"]
    assert_equal "Processado com sucesso", execution.response["message"]
  end

  test "record_result should update execution with failure" do
    execution = job_executions(:clock_pending)

    JobExecutionService.record_result(
      execution.id,
      success: false,
      message: "Erro ao processar",
      data: {}
    )

    execution.reload
    assert_equal "failed", execution.status
    assert_equal false, execution.response["success"]
  end

  test "record_result should include job name in response" do
    execution = job_executions(:clock_pending)

    JobExecutionService.record_result(
      execution.id,
      success: true,
      message: "OK",
      data: {}
    )

    execution.reload
    assert_equal "ClockJob", execution.response["job"]
  end
end
