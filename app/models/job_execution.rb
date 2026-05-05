class JobExecution < ApplicationRecord
  belongs_to :job_config

  STATUSES = %w[pending running success failed].freeze

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :parameters, exclusion: { in: [ nil ], message: "can't be nil" }

  scope :this_month, -> { where(created_at: Time.current.beginning_of_month..Time.current.end_of_month) }
  scope :pending, -> { where(status: "pending") }
  scope :running, -> { where(status: "running") }
  scope :successful, -> { where(status: "success") }
  scope :failed, -> { where(status: "failed") }
  scope :completed, -> { where(status: %w[success failed]) }

  def pending?
    status == "pending"
  end

  def running?
    status == "running"
  end

  def success?
    status == "success"
  end

  def failed?
    status == "failed"
  end

  def completed?
    success? || failed?
  end

  def duration_seconds
    return nil unless executed_at && completed_at

    (completed_at - executed_at).to_i
  end

  def start!
    update!(status: "running", executed_at: Time.current)
  end

  def complete!(success:, message:, data: {})
    response_data = {
      job: job_config.name,
      success: success,
      message: message,
      data: data
    }

    update!(
      status: success ? "success" : "failed",
      response: response_data,
      completed_at: Time.current
    )
  end
end
