Rails.application.configure do
  config.enable_reloading = true
  config.logger = ActiveSupport::Logger.new($stdout)
end
