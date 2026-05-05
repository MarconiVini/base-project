class JobConfig < ApplicationRecord
  has_many :job_executions, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :display_name, presence: true
  validates :timeout_seconds, numericality: { greater_than: 0 }, allow_nil: true
  validates :max_retries, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :max_monthly_executions, numericality: { greater_than: 0 }, allow_nil: true

  scope :active, -> { where(active: true) }

  def can_execute_monthly?
    return true if max_monthly_executions.nil?

    monthly_executions_count < max_monthly_executions
  end

  def monthly_executions_count
    job_executions.this_month.count
  end

  def remaining_monthly_executions
    return nil if max_monthly_executions.nil?

    [ max_monthly_executions - monthly_executions_count, 0 ].max
  end
end
