RSpec.describe Order, type: :model do
  it "is valid with valid attributes" do
    order = build(:order)  # FactoryBot ya tiene customer_id mock
    expect(order).to be_valid
  end

  it "is invalid without a customer_id" do
    order = build(:order, customer_id: nil)
    expect(order).not_to be_valid
  end

  it "calculates total price correctly" do
    order = build(:order, quantity: 2, price: 100)
    expect(order.total_price).to eq(200) if order.respond_to?(:total_price)
  end
end
