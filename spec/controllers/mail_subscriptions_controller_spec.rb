describe MailSubscriptionsController do
  before do
    Rails.cache.clear
  end

  let(:subscription) {
    {
      first_name: 'Stefan',
      last_name: 'Wienert',
      email: 'stwienert@gmail.com',
      categories: [category.id],
      limit: 50,
      interval: 'weekly'
    }
  }
  let(:category) {
    Category.create!(name: 'Recruiting', keywords: 'Headhunter')
  }

  render_views

  specify 'confirm is closed' do
    ms = MailSubscription.create!(subscription)
    post :confirm, params: { id: ms.token }
    expect(response).to have_http_status(:gone)
    expect(ms.reload.confirmed?).to be == false
    expect(ActionMailer::Base.deliveries.count).to eq(0)
  end
end
