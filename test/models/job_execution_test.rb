require "test_helper"

class JobExecutionTest < ActiveSupport::TestCase
  fixtures :job_configs, :job_executions

  setup do
    @success_execution = job_executions(:clock_success)
    @pending_execution = job_executions(:clock_pending)
    @failed_execution = job_executions(:limited_failed)
  end

  test "should be valid with valid attributes" do
    assert @success_execution.valid?
  end

  test "should require job_config" do
    @success_execution.job_config = nil
    assert_not @success_execution.valid?
    assert_includes @success_execution.errors[:job_config], "é obrigatório(a)"
  end

  test "should require status" do
    @success_execution.status = nil
    assert_not @success_execution.valid?
    assert_includes @success_execution.errors[:status], "não pode ficar em branco"
  end

  test "should require valid status" do
    @success_execution.status = "invalid"
    assert_not @success_execution.valid?
    assert_includes @success_execution.errors[:status], "não está incluído na lista"
  end

  test "should require parameters" do
    @success_execution.parameters = nil
    assert_not @success_execution.valid?
    assert_includes @success_execution.errors[:parameters], "can't be nil"
  end

  test "should accept empty parameters hash" do
    @success_execution.parameters = {}
    assert @success_execution.valid?
  end

  test "should belong to job_config" do
    assert_equal job_configs(:clock_job), @success_execution.job_config
  end

  test "this_month scope returns current month executions" do
    monthly = JobExecution.this_month
    assert_includes monthly, @success_execution
    assert_includes monthly, @pending_execution
  end

  test "pending scope returns pending executions" do
    pending = JobExecution.pending
    assert_includes pending, @pending_execution
    assert_not_includes pending, @success_execution
  end

  test "running scope returns running executions" do
    @pending_execution.update!(status: "running")
    running = JobExecution.running
    assert_includes running, @pending_execution
  end

  test "successful scope returns success executions" do
    successful = JobExecution.successful
    assert_includes successful, @success_execution
    assert_not_includes successful, @failed_execution
  end

  test "failed scope returns failed executions" do
    failed = JobExecution.failed
    assert_includes failed, @failed_execution
    assert_not_includes failed, @success_execution
  end

  test "completed scope returns success and failed executions" do
    completed = JobExecution.completed
    assert_includes completed, @success_execution
    assert_includes completed, @failed_execution
    assert_not_includes completed, @pending_execution
  end

  test "pending? should return true for pending status" do
    assert @pending_execution.pending?
    assert_not @success_execution.pending?
  end

  test "running? should return true for running status" do
    @pending_execution.status = "running"
    assert @pending_execution.running?
  end

  test "success? should return true for success status" do
    assert @success_execution.success?
    assert_not @failed_execution.success?
  end

  test "failed? should return true for failed status" do
    assert @failed_execution.failed?
    assert_not @success_execution.failed?
  end

  test "completed? should return true for success or failed status" do
    assert @success_execution.completed?
    assert @failed_execution.completed?
    assert_not @pending_execution.completed?
  end

  test "start! should update status to running and set executed_at" do
    freeze_time do
      @pending_execution.start!
      assert_equal "running", @pending_execution.status
      assert_equal Time.current, @pending_execution.executed_at
    end
  end

  test "complete! with success should update status and response" do
    freeze_time do
      @pending_execution.complete!(success: true, message: "Teste concluido", data: { "key" => "value" })

      assert_equal "success", @pending_execution.status
      assert_equal Time.current, @pending_execution.completed_at

      response = @pending_execution.response
      assert_equal "ClockJob", response["job"]
      assert_equal true, response["success"]
      assert_equal "Teste concluido", response["message"]
      assert_equal "value", response["data"]["key"]
    end
  end

  test "complete! with failure should update status to failed" do
    @pending_execution.complete!(success: false, message: "Erro ao processar", data: {})

    assert_equal "failed", @pending_execution.status
    assert_equal false, @pending_execution.response["success"]
  end

  test "response should not include client fields" do
    @pending_execution.complete!(success: true, message: "OK", data: {})

    response = @pending_execution.response
    assert_not response.key?("client_id")
    assert_not response.key?("client_name")
  end
end
