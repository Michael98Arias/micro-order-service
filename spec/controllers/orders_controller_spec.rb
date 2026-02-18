require 'rails_helper'
require 'webmock/rspec'

WebMock.disable_net_connect!(allow_localhost: true)

RSpec.describe OrdersController, type: :controller do
  describe "POST #create" do
    let(:customer_id) { 1 }

    before do
      stub_request(:get, "http://localhost:3001/customers/#{customer_id}")
        .to_return(status: 200, body: { id: customer_id, name: "Juan Pérez" }.to_json, headers: { 'Content-Type' => 'application/json' })
    end

    it "creates a new order" do
      expect {
        post :create, params: { order: { customer_id: customer_id, product_name: "Test", quantity: 1, price: 100 } }
      }.to change(Order, :count).by(1)
    end

    it "returns 201 Created" do
      post :create, params: { order: { customer_id: customer_id, product_name: "Test", quantity: 1, price: 100 } }
      expect(response).to have_http_status(:created)
    end
  end

  describe "GET #index" do
    it "returns orders filtered by customer_id" do
      create(:order, customer_id: 1)
      create(:order, customer_id: 2)

      get :index, params: { customer_id: 1 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["customer_id"]).to eq(1)
    end
  end
end
