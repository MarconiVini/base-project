require "test_helper"

class ClockJobTest < ActiveJob::TestCase
  test "logs current time and marks execution as success" do
    execution = JobExecution.create!(
      job_config: job_configs(:clock_job),
      parameters: {},
      status: "pending"
    )

    ClockJob.perform_now(job_execution_id: execution.id)

    execution.reload
    assert_equal "success", execution.status
    assert execution.completed_at.present?
    assert_equal true, execution.response["success"]
    assert execution.response["message"].present?
    assert execution.response["data"]["timestamp"].present?
  end

  test "handles missing execution gracefully" do
    # Passing a non-existent ID should not raise
    assert_nothing_raised do
      ClockJob.perform_now(job_execution_id: 999999)
    end
  end

  test "handles nil job_execution_id gracefully" do
    assert_nothing_raised do
      ClockJob.perform_now(job_execution_id: nil)
    end
  end
end
