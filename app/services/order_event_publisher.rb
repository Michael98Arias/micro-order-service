require "bunny"
require "json"

class OrderEventPublisher
  QUEUE_NAME = "order_events".freeze

  def self.publish_order_created(order)
    conn = Bunny.new(host: "localhost")
    conn.start

    ch = conn.create_channel

    payload = {
      event: "order.created",
      customer_id: order.customer_id,
      order_id: order.id
    }.to_json

    ch.default_exchange.publish(
      payload,
      routing_key: QUEUE_NAME,
      persistent: true
    )

    puts "Published to #{QUEUE_NAME}: #{payload}"

    conn.close
  rescue => e
    puts "RabbitMQ Publish Error: #{e.message}"
  end
end
