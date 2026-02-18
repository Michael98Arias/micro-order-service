require "httparty"
require "bunny"

class OrdersController < ApplicationController
  before_action :set_order, only: %i[ show update destroy ]

  def index
    if params[:customer_id].present?
      @orders = Order.where(customer_id: params[:customer_id])
    else
      @orders = Order.all
    end
    render json: @orders
  end

  def show
    render json: @order
  end

def create
  customer_id = order_params[:customer_id]
  customer_url = "http://localhost:3001/customers/#{customer_id}"
  customer_resp = HTTParty.get(customer_url)

  unless customer_resp.code == 200
    render json: { error: "Customer not found (ID: #{customer_id})" }, status: :not_found
    return
  end

  @order = Order.new(order_params)

  if @order.save
    Thread.new do
      begin
        conn = Bunny.new(host: "localhost")
        conn.start
        ch = conn.create_channel

        payload = {
          event: "order.created",
          customer_id: @order.customer_id,
          order_id: @order.id
        }.to_json

        ch.default_exchange.publish(
          payload,
          routing_key: "order_events",
          persistent: true
        )

        ch.close
        conn.close
      rescue => e
        Rails.logger.error("RabbitMQ error: #{e.message}")
      end
    end

    render json: @order, status: :created
  else
    render json: @order.errors, status: :unprocessable_entity
  end
end


  def update
    if @order.update(order_params)
      render json: @order
    else
      render json: @order.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @order.destroy
  end
  def orders_by_customer
    customer_id = params[:customer_id]
    page = (params[:page] || 1).to_i
    per_page = 20

    @orders = Order.where(customer_id: customer_id)
                  .order(created_at: :desc)
                  .limit(per_page)
                  .offset((page - 1) * per_page)

    total = Order.where(customer_id: customer_id).count

    render json: {
      orders: @orders,
      total: total,
      page: page,
      per_page: per_page,
      total_pages: (total.to_f / per_page).ceil
    }
  end

  private
    def set_order
      @order = Order.find(params[:id])
    end

    def order_params
      params.require(:order).permit(:customer_id, :product_name, :quantity, :price, :status)
    end
end
