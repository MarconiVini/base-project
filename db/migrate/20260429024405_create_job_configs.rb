class CreateJobConfigs < ActiveRecord::Migration[8.1]
  def change
    create_table :job_configs do |t|
      t.string :name, null: false
      t.string :display_name, null: false
      t.integer :max_monthly_executions
      t.integer :timeout_seconds, default: 300
      t.integer :max_retries, default: 3
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :job_configs, :name, unique: true
    add_index :job_configs, :active
  end
end
