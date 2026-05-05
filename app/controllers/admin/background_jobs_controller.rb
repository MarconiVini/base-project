module Admin
  class BackgroundJobsController < BaseController
    def index
      @job_configs = JobConfig.order(:display_name)
    end

    def show
      @job_config = JobConfig.find(params[:id])
      @executions = @job_config.job_executions
                               .order(created_at: :desc)
                               .limit(20)
    end

    def execute
      @job_config = JobConfig.find(params[:id])
      JobExecutionService.execute(@job_config.name)
      redirect_to admin_background_job_path(@job_config), notice: "Job enfileirado com sucesso!"
    rescue JobExecutionService::RateLimitExceededError => e
      redirect_to admin_background_job_path(@job_config), alert: e.message
    rescue JobExecutionService::JobInactiveError => e
      redirect_to admin_background_job_path(@job_config), alert: e.message
    rescue JobExecutionService::JobNotFoundError => e
      redirect_to admin_background_job_path(@job_config), alert: e.message
    end
  end
end
