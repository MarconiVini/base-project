class ClockJob < ApplicationJob
  def perform(job_execution_id: nil)
    job_execution = JobExecution.find_by(id: job_execution_id) if job_execution_id
    job_execution&.start!

    current_time = Time.current
    formatted = I18n.l(current_time, format: :long)

    Rails.logger.info "[ClockJob] Tick at #{formatted}"

    return unless job_execution

    JobExecutionService.record_result(
      job_execution.id,
      success: true,
      message: "Executado em #{formatted}",
      data: { "timestamp" => current_time.iso8601 }
    )
  rescue StandardError => e
    Rails.logger.error "[ClockJob] Error: #{e.message}"
    if job_execution
      JobExecutionService.record_result(
        job_execution.id,
        success: false,
        message: e.message
      )
    end
    raise
  end
end
