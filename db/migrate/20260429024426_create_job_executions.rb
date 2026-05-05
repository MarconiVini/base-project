class CreateJobExecutions < ActiveRecord::Migration[8.1]
  def change
    create_table :job_executions do |t|
      t.references :job_config, null: false, foreign_key: true
      t.bigint :solid_queue_job_id
      t.json :parameters, default: {}
      t.string :status, null: false, default: "pending"
      t.json :response
      t.datetime :executed_at
      t.datetime :completed_at

      t.timestamps
    end

    add_index :job_executions, :status
    add_index :job_executions, :solid_queue_job_id
    add_index :job_executions, [ :job_config_id, :created_at ]
  end
end
