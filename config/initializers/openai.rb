require "openai"

Rails.application.config.after_initialize do
  # Check if Rails.application.credentials is available and has an openai_api_key
  if Rails.application.credentials.respond_to?(:openai_api_key) && Rails.application.credentials.openai_api_key.present?
    OpenAI.configure do |config|
      config.access_token = Rails.application.credentials.openai_api_key
      config.request_timeout = 5 # Optional: Set a timeout for API requests
    end
  else
    Rails.logger.warn("OpenAI API key not found in Rails credentials. Please set it as openai_api_key.")
  end
end