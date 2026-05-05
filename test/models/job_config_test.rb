require "test_helper"

class JobConfigTest < ActiveSupport::TestCase
  fixtures :job_configs, :job_executions

  setup do
    @limited_config = job_configs(:limited_job)
    @clock_config = job_configs(:clock_job)
    @inactive_config = job_configs(:inactive_job)
  end

  test "should be valid with valid attributes" do
    assert @limited_config.valid?
  end

  test "should require name" do
    @limited_config.name = nil
    assert_not @limited_config.valid?
    assert_includes @limited_config.errors[:name], "não pode ficar em branco"
  end

  test "should require unique name" do
    duplicate = JobConfig.new(name: "ClockJob", display_name: "Duplicado")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "já está em uso"
  end

  test "should require display_name" do
    @limited_config.display_name = nil
    assert_not @limited_config.valid?
    assert_includes @limited_config.errors[:display_name], "não pode ficar em branco"
  end

  test "should validate timeout_seconds is positive" do
    @limited_config.timeout_seconds = 0
    assert_not @limited_config.valid?
    @limited_config.timeout_seconds = -1
    assert_not @limited_config.valid?
    @limited_config.timeout_seconds = 100
    assert @limited_config.valid?
  end

  test "should validate max_retries is non-negative" do
    @limited_config.max_retries = -1
    assert_not @limited_config.valid?
    @limited_config.max_retries = 0
    assert @limited_config.valid?
  end

  test "should validate max_monthly_executions is positive" do
    @limited_config.max_monthly_executions = 0
    assert_not @limited_config.valid?
    @limited_config.max_monthly_executions = -1
    assert_not @limited_config.valid?
    @limited_config.max_monthly_executions = 100
    assert @limited_config.valid?
  end

  test "should allow nil for unlimited executions" do
    assert @clock_config.valid?
    assert_nil @clock_config.max_monthly_executions
  end

  test "should have many job_executions" do
    assert @limited_config.job_executions.count >= 2
  end

  test "should destroy job_executions when destroyed" do
    initial_count = JobExecution.count
    execution_count = @limited_config.job_executions.count
    @limited_config.destroy
    assert_equal initial_count - execution_count, JobExecution.count
  end

  test "active scope returns only active jobs" do
    active_configs = JobConfig.active
    assert_includes active_configs, @limited_config
    assert_includes active_configs, @clock_config
    assert_not_includes active_configs, @inactive_config
  end

  test "can_execute_monthly? should return true when under limit" do
    assert @limited_config.can_execute_monthly?
  end

  test "can_execute_monthly? should return true when unlimited" do
    assert @clock_config.can_execute_monthly?
  end

  test "can_execute_monthly? should return false when at limit" do
    @limited_config.update!(max_monthly_executions: 1)
    assert_not @limited_config.can_execute_monthly?
  end

  test "monthly_executions_count should return correct count" do
    assert_equal 2, @limited_config.monthly_executions_count
  end

  test "remaining_monthly_executions should return correct number" do
    assert_equal 98, @limited_config.remaining_monthly_executions
  end

  test "remaining_monthly_executions should return nil when unlimited" do
    assert_nil @clock_config.remaining_monthly_executions
  end

  test "remaining_monthly_executions should return 0 when at limit" do
    @limited_config.update!(max_monthly_executions: 1)
    assert_equal 0, @limited_config.remaining_monthly_executions
  end
end
