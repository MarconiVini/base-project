# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_30_120000) do
  create_table "flipper_features", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "feature_key", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.text "value"
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true
  end

  create_table "job_configs", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.integer "max_monthly_executions"
    t.integer "max_retries", default: 3
    t.string "name", null: false
    t.integer "timeout_seconds", default: 300
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_job_configs_on_active"
    t.index ["name"], name: "index_job_configs_on_name", unique: true
  end

  create_table "job_executions", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "executed_at"
    t.integer "job_config_id", null: false
    t.json "parameters", default: {}
    t.json "response"
    t.bigint "solid_queue_job_id"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["job_config_id", "created_at"], name: "index_job_executions_on_job_config_id_and_created_at"
    t.index ["job_config_id"], name: "index_job_executions_on_job_config_id"
    t.index ["solid_queue_job_id"], name: "index_job_executions_on_solid_queue_job_id"
    t.index ["status"], name: "index_job_executions_on_status"
  end

  create_table "profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "role", default: 1
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "job_executions", "job_configs"
  add_foreign_key "profiles", "users"
end
