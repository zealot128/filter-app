class Resources::MailSubscriptions < Grape::API
  include BaseAPI
  helpers do
    def authenticate!
      if params[:signed_request]
        crypt = ActiveSupport::MessageEncryptor.new(Rails.application.credentials.api_cors_key)
        crypt.rotate cipher: "aes-256-cbc"
        r = crypt.decrypt_and_verify(params[:signed_request])
        unless r
          render json: { error: "Unauthorized - Message verification error" }, status: :unauthorized
          return
        end
        new_params = JSON.parse(r)
        params.merge!(new_params)
        params.delete(:signed_request)
      elsif !params[:api_key] || ![
        Rails.application.credentials.secret_api_key,
        Rails.application.credentials.api_cors_key
      ].compact.include?(params[:api_key])
        error!({ message: 'missing/wrong api key' }, 403)
      end
    end
  end

  before do
    authenticate!
  end

  namespace :mail_subscriptions do
    params do
      requires :email, type: String
    end
    get '/' do
      ms = MailSubscription.find_by(email: params[:email])
      if ms
        { mail_subscription: ms.as_json }
      else
        error!({ message: "Subscription not found" }, 404)
      end
    end

    post '/' do
      error!({ message: "Der Newsletter wurde eingestellt" }, 410)
    end
  end
end
