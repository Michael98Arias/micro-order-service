# Order Service (order-service)

**Microservicio para la gestión de pedidos en un sistema backend Rails 8.1.2 y PostgreSQL**

Microservicio que proporciona APIs RESTful para crear y consultar pedidos, con validación de clientes vía HTTP, emisión de eventos a RabbitMQ y cobertura completa de pruebas. Construido con arquitectura modular usando RSpec, FactoryBot, HTTParty y Bunny.

---

## ✅ Endpoints Funcionales Validados

- `POST /orders`: Crea un nuevo pedido. Valida existencia del cliente en el Customer Service antes de guardar.
- `GET /orders`: Retorna todos los pedidos. Soporta filtro por `customer_id` vía query param.
- `GET /orders/:id`: Retorna un pedido por ID.
- `PATCH /orders/:id`: Actualiza un pedido existente.
- `DELETE /orders/:id`: Elimina un pedido.

---

## 💾 Esquema de Base de Datos

**Base de datos PostgreSQL** para información de pedidos:

| Campo          | Tipo    | Descripción                          |
| -------------- | ------- | ------------------------------------ |
| `id`           | Integer | Clave primaria                       |
| `customer_id`  | Integer | ID del cliente (requerido)           |
| `product_name` | String  | Nombre del producto                  |
| `quantity`     | Integer | Cantidad del producto                |
| `price`        | Decimal | Precio unitario                      |
| `status`       | String  | Estado del pedido (default: pending) |

---

## 🌐 Respuestas JSON Estandarizadas

- Estructura JSON consistente en todos los endpoints.
- Mensajes de error estandarizados (`"Customer not found"` para clientes inexistentes).
- Retorna `404` si el cliente no existe en el Customer Service al intentar crear un pedido.

---

## 🐇 Integración con RabbitMQ

Cada vez que se crea un pedido exitosamente, el servicio emite un evento a RabbitMQ:

- **Cola**: `order_events`
- **Routing key**: `order_events`
- **Payload**:

```json
{
  "event": "order.created",
  "customer_id": 1,
  "order_id": 42
}
```

Los errores de conexión con RabbitMQ se registran en el log de Rails sin interrumpir la respuesta HTTP.

## 🔗 Integración con Customer Service
Al crear un pedido, el servicio consulta el Customer Service para validar que el cliente exista:

```bash
GET http://localhost:3001/customers/:customer_id
Si el cliente no existe, retorna:
```

```json
{
  "error": "Customer not found (ID: 1)"
}
```

## 🧪 Suite de Pruebas
Cobertura completa con pruebas RSpec de controllers y modelos usando FactoryBot y WebMock.

# Ejecutar todas las pruebas
bundle exec rspec

# Ejecutar archivo específico
bundle exec rspec spec/models/orders_spec.rb
bundle exec rspec spec/controllers/orders_controller_spec.rb
💿 Instalación
# Clonar repositorio
git clone <URL_DEL_REPOSITORIO>
cd order-service

# Instalar dependencias
```bash
bundle install
```

## 🗄️ Configuración de Base de Datos
```bash
# Crear y migrar base de datos
rails db:create db:migrate

# Entorno de pruebas
RAILS_ENV=test rails db:create db:migrate
```

## 🚀 Ejecución del Microservicio

```bash
# Inicia el servidor Rails en el puerto 3002:
rails s -p 3002
```

🌐 Endpoints Disponibles

Obtener todos los pedidos:
* http://localhost:3002/orders

Filtrar pedidos por cliente:
* http://localhost:3002/orders?customer_id=1

Obtener un pedido específico:
* http://localhost:3002/orders/:id

## 🔧 Stack Tecnológico

| Tecnología              | Versión | Propósito                                                  |
| ----------------------- | ------- | ---------------------------------------------------------- |
| Ruby                    | 3.4.0   | Runtime                                                    |
| Rails                   | 8.1.2   | Framework web                                              |
| PostgreSQL              | Última  | Base de datos                                              |
| RSpec                   | Última  | Framework de pruebas                                       |
| FactoryBot              | Última  | Generación de datos de prueba                              |
| HTTParty                | Última  | Consultas HTTP al Customer Service                         |
| Bunny                   | Última  | Publicación de eventos a RabbitMQ                          |

---

## ✨ Funcionalidades Principales

* 🏗️ **Arquitectura Modular**: Patrón MVC de Rails con specs separadas para controllers y modelos.
* 🧩 **Factories FactoryBot**: Generación rápida de datos de prueba.
* 🔗 **Integración HTTP**: Validación de clientes contra el Customer Service antes de crear pedidos.
* ✅ **Validaciones de Modelo**: customer_id, product_name, quantity y price requeridos.
* 🧪 **Cobertura Completa**: Casos de éxito y error para todos los endpoints con WebMock.
* ⚡ **Eventos RabbitMQ**: Publicación asíncrona en hilo separado para no bloquear la respuesta.

---

## 📄 Ejemplos de API

```bash
# Crear un pedido
curl -X POST http://localhost:3002/orders \
  -H "Content-Type: application/json" \
  -d '{
    "order": {
      "customer_id": 1,
      "product_name": "Laptop",
      "quantity": 1,
      "price": 1500
    }
  }'

# Obtener todos los pedidos
curl http://localhost:3002/orders

# Filtrar pedidos por cliente
curl http://localhost:3002/orders?customer_id=1

# Obtener pedido específico
curl http://localhost:3002/orders/1
```
Ejemplo de respuesta de error (cliente no encontrado)
```json
{
  "error": "Customer not found (ID: 99)"
}
```
---
## ❗️ Notas Importantes

* El Customer Service debe estar corriendo en el **puerto 3001** antes de crear pedidos.
* RabbitMQ debe estar activo para la emisión de eventos (los errores se loguean sin interrumpir el flujo).
* Usuarios de Windows pueden ver advertencias de VIPS (inofensivas).
* Se recomienda levantar este microservicio en **puerto 3002** para evitar conflictos con otros servicios Rails locales.