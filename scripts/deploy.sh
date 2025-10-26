#!/bin/bash
# Oasis Deployment Script
# Builds Flutter web and deploys all services with Docker Compose

set -e  # Exit on error

echo "=== Oasis Deployment Script ==="
echo ""

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "❌ Error: .env file not found!"
    echo "   Copy .env.example to .env and configure your settings"
    exit 1
fi

# Load environment variables
source .env

# Step 1: Build Flutter Web
echo "📦 Step 1/4: Building Flutter web..."
cd frontend_flutter
flutter pub get
flutter build web --release --base-href=/
cd ..
echo "✅ Flutter web build complete"
echo ""

# Step 2: Run database migrations
echo "🗄️  Step 2/4: Running database migrations..."
# Migrations will auto-run via docker-entrypoint-initdb.d on first start
echo "✅ Migrations will run automatically on first DB start"
echo ""

# Step 3: Start Docker services
echo "🐳 Step 3/4: Starting Docker services..."
docker-compose down
docker-compose up -d

# Wait for services to be healthy
echo "⏳ Waiting for services to be healthy..."
sleep 10

# Check service status
docker-compose ps

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📍 Your Oasis instance should be available at:"
echo "   App: https://${SITE_URL:-app.oasis.tld}"
echo "   API: https://api.${SITE_URL:-app.oasis.tld}"
echo ""
echo "📊 Check logs with: docker-compose logs -f"
echo "🛑 Stop services with: docker-compose down"
