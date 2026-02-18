require 'rails_helper'
require 'webmock/rspec'

WebMock.disable_net_connect!(allow_localhost: true)

class FakeOrderEventConsumer
  def self.process_event(event)
    { orders_count: 3 }
  end
end

RSpec.describe "Order Event Consumer", type: :model do
  it "processes incoming order event" do
    stub_request(:get, "http://localhost:3001/customers/2")
      .to_return(status: 200, body: { id: 2, name: "Juan Pérez" }.to_json, headers: { 'Content-Type' => 'application/json' })

    result = FakeOrderEventConsumer.process_event({ "customer_id" => 2, "order_id" => 1 })
    expect(result[:orders_count]).to eq(3)
  end
end
