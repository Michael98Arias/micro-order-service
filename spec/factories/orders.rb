FactoryBot.define do
  factory :order do
    customer_id { 1 }
    product_name { "Producto de prueba" }
    quantity { 1 }
    price { 1000 }
    status { "pending" }
  end
end
