SimpleCov.enable_for_subprocesses true

SimpleCov.start "rails" do
  enable_coverage :branch
  minimum_coverage 0
  use_merging true
  coverage_dir "coverage"

  add_group "Controllers", "app/controllers"
  add_group "Models",      "app/models"
  add_group "Services",    "app/services"
  add_group "Jobs",        "app/jobs"
  add_group "Helpers",     "app/helpers"

  add_filter "/test/"
  add_filter "/config/"
  add_filter "/vendor/"
  add_filter "/db/"
  add_filter "application_controller.rb"
  add_filter "application_record.rb"
end
