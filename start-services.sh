#!/bin/bash

echo "========================================"
echo "   Starting Microservices System"
echo "========================================"
echo ""

# Check if node_modules exist in each service
echo "Checking dependencies..."
for service in auth product order api-gateway; do
  if [ ! -d "$service/node_modules" ]; then
    echo "Installing dependencies for $service..."
    cd $service && npm install && cd ..
  fi
done

echo ""
echo "Starting services..."
echo ""

# Start Auth Service
echo "[1/4] Starting Auth Service on port 3000..."
cd auth && node index.js > ../logs/auth.log 2>&1 &
AUTH_PID=$!
cd ..
sleep 2

# Start Product Service
echo "[2/4] Starting Product Service on port 3001..."
cd product && node index.js > ../logs/product.log 2>&1 &
PRODUCT_PID=$!
cd ..
sleep 1

# Start Order Service
echo "[3/4] Starting Order Service on port 3002..."
cd order && node index.js > ../logs/order.log 2>&1 &
ORDER_PID=$!
cd ..
sleep 1

# Start API Gateway
echo "[4/4] Starting API Gateway on port 3003..."
cd api-gateway && node index.js > ../logs/gateway.log 2>&1 &
GATEWAY_PID=$!
cd ..
sleep 2

echo ""
echo "========================================"
echo "   All Services Started Successfully!"
echo "========================================"
echo ""
echo "Services:"
echo "  Auth Service:    http://localhost:3000 (PID: $AUTH_PID)"
echo "  Product Service: http://localhost:3001 (PID: $PRODUCT_PID)"
echo "  Order Service:   http://localhost:3002 (PID: $ORDER_PID)"
echo "  API Gateway:     http://localhost:3003 (PID: $GATEWAY_PID)"
echo ""
echo "Quick Start Guide:"
echo "  1. Register:      POST http://localhost:3003/auth/register"
echo "  2. Login:         POST http://localhost:3003/auth/login"
echo "  3. Create Product: POST http://localhost:3003/products/api/products"
echo "  4. Get Products:  GET  http://localhost:3003/products/api/products"
echo "  5. Get Product:   GET  http://localhost:3003/products/api/products/:id"
echo "  6. Buy Products:  POST http://localhost:3003/products/api/products/buy"
echo "  7. View Orders:   GET  http://localhost:3003/orders/api/orders"
echo ""
echo "Logs: Check logs/ directory for detailed logs"
echo "Stop: Press Ctrl+C to stop all services"
echo "========================================"
echo ""

# Create logs directory if not exists
mkdir -p logs

# Trap Ctrl+C and cleanup
trap "echo '\n\nStopping all services...'; kill $AUTH_PID $PRODUCT_PID $ORDER_PID $GATEWAY_PID 2>/dev/null; echo 'All services stopped.'; exit" INT

# Wait for all background processes
wait
