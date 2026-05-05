class JobExecutionService
  class RateLimitExceededError < StandardError; end
  class JobNotFoundError < StandardError; end
  class JobInactiveError < StandardError; end

  def self.execute(job_name, parameters: {})
    new(job_name, parameters: parameters).execute
  end

  def self.record_result(job_execution_id, success:, message:, data: {})
    job_execution = JobExecution.find(job_execution_id)
    job_execution.complete!(success: success, message: message, data: data)
  end

  def initialize(job_name, parameters: {})
    @job_name = job_name
    @parameters = parameters.to_h.with_indifferent_access
  end

  def execute
    validate_job_config!
    validate_rate_limits!

    create_execution.tap do |execution|
      enqueue_job(execution)
    end
  end

  private

  attr_reader :job_name, :parameters

  def job_config
    @job_config ||= JobConfig.find_by(name: job_name)
  end

  def validate_job_config!
    raise JobNotFoundError, "Job '#{job_name}' nao encontrado" if job_config.nil?
    raise JobInactiveError, "Job '#{job_name}' esta inativo" unless job_config.active?
  end

  def validate_rate_limits!
    unless job_config.can_execute_monthly?
      raise RateLimitExceededError,
            "Limite mensal excedido para job '#{job_name}'. Restam 0 de #{job_config.max_monthly_executions} execucoes."
    end
  end

  def create_execution
    JobExecution.create!(
      job_config: job_config,
      parameters: parameters,
      status: "pending"
    )
  end

  def enqueue_job(execution)
    if Object.const_defined?(job_name)
      job_class = job_name.constantize

      job_class.perform_later(
        job_execution_id: execution.id,
        **parameters.symbolize_keys
      )
    end

    execution
  end
end
