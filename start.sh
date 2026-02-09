#!/bin/bash

echo ""
echo "========================================"
echo "  Asterisk Lab v2 - Startup Script"
echo "========================================"
echo ""

# Get the host IP address
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    HOST_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | head -1 | awk '{print $2}')
else
    # Linux
    HOST_IP=$(hostname -I | awk '{print $1}')
fi

if [ -z "$HOST_IP" ]; then
    echo "❌ Could not detect host IP address"
    echo "Please ensure you have a network connection and try again."
    exit 1
fi

echo "✓ Detected host IP: $HOST_IP"

# Update pjsip.conf with the detected IP
echo "✓ Updating PJSIP configuration..."
sed "s/REPLACE_WITH_HOST_IP/$HOST_IP/g" config/pjsip.conf.template > config/pjsip.conf

# Stop existing container if running
echo "✓ Stopping any existing containers..."
docker-compose down 2>/dev/null

# Build and start the container
echo "✓ Building Docker image (this may take a few minutes on first run)..."
docker-compose build --no-cache

if [ $? -ne 0 ]; then
    echo "❌ Failed to build Docker image"
    exit 1
fi

echo "✓ Starting Asterisk container..."
docker-compose up -d

if [ $? -ne 0 ]; then
    echo "❌ Failed to start container"
    exit 1
fi

# Wait for Asterisk to be ready
echo "✓ Waiting for Asterisk to start..."
sleep 5

# Check if container is running
if [ -z "$(docker-compose ps -q asterisk)" ]; then
    echo "❌ Container failed to start"
    echo "Check logs with: docker-compose logs"
    exit 1
fi

echo ""
echo "========================================"
echo "  ✅ Asterisk Lab is RUNNING!"
echo "========================================"
echo ""
echo "📋 Container Management:"
echo "  View logs:    docker-compose logs -f"
echo "  Stop:         docker-compose down"
echo "  Restart:      docker-compose restart"
echo "  CLI access:   docker-compose exec asterisk asterisk -r"
echo ""
echo "📱 SIP Client Configuration:"
echo "  Server:       $HOST_IP"
echo "  Username:     1001"
echo "  Password:     supersecret"
echo "  Port:         5060 (UDP)"
echo ""
echo "📞 Test Extensions:"
echo "  1001 - Hello World message"
echo "  1002 - Echo test (two-way audio test) ⭐"
echo "  1003 - Music on hold"
echo "  1004 - Voicemail test"
echo ""
echo "💡 Tips:"
echo "  • Test two-way audio with extension 1002"
echo "  • For best results, use an x86_64 machine"
echo "  • Disable VPN for optimal audio quality"
echo ""
