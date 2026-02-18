Rails.application.routes.draw do
  resources :orders

  # Ruta específica para paginación (20 por página)
  get "/orders/customer/:customer_id", to: "orders#orders_by_customer"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
