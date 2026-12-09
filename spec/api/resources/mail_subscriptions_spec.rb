RSpec.describe Resources::MailSubscriptions, type: :request do
  describe '/api/v1/mail_subscriptions' do
    let(:api_key) { Rails.application.credentials.secret_api_key }

    specify 'check if email exists' do
      get '/api/v1/mail_subscriptions.json', params: {
        api_key:,
        email: "test@test.com"
      }
      expect(response.status).to be == 404
    end

    specify 'subscribing is closed' do
      post '/api/v1/mail_subscriptions.json', params: { api_key:, email: "test@test.com" }
      expect(response.status).to be == 410
      expect(MailSubscription.count).to be == 0
    end
  end

  def json
    j = JSON.parse(response.body)
    if j.is_a?(Hash)
      Hashie::Mash.new(j)
    else
      j
    end
  end
end
