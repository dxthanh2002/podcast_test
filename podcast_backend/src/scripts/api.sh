#!/bin/bash

BASE_URL="http://localhost:3000"
DEVICE_ID="hehe"

echo "1. Logging in with device: $DEVICE_ID"
LOGIN_RESPONSE=$(curl -s -X POST $BASE_URL/api/auth/login \
    -H "Content-Type: application/json" \
    -d "{\"device_id\": \"$DEVICE_ID\"}")

TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.token')

if [ "$TOKEN" = "null" ] || [ -z "$TOKEN" ]; then
    echo "❌ Login failed: $(echo $LOGIN_RESPONSE | jq -r '.error')"
    exit 1
fi

echo -e "\n2. Adding podcast feed"
FEED_URL="https://feeds.megaphone.fm/hubermanlab"

ADD_RESPONSE=$(curl -s -X POST $BASE_URL/api/podcasts/add \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $TOKEN" \
    -d "{\"feedUrl\": \"$FEED_URL\"}")
