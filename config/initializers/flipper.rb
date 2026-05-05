require "flipper"
require "flipper/adapters/active_record"

Flipper.configure do |config|
  config.default do |adapter|
    adapter = Flipper::Adapters::ActiveRecord.new
    Flipper.new(adapter)
  end
end
