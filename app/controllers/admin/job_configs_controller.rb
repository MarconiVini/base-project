module Admin
  class JobConfigsController < BaseController
    before_action :set_job_config, only: [ :show, :edit, :update ]

    def index
      @job_configs = JobConfig.order(:display_name)
    end

    def show
      @recent_executions = @job_config.job_executions.order(created_at: :desc).limit(10)
    end

    def edit
    end

    def update
      if @job_config.update(job_config_params)
        redirect_to admin_job_configs_path, notice: "Configuracao atualizada com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_job_config
      @job_config = JobConfig.find(params[:id])
    end

    def job_config_params
      params.require(:job_config).permit(
        :display_name,
        :max_monthly_executions,
        :timeout_seconds,
        :max_retries,
        :active
      )
    end
  end
end
