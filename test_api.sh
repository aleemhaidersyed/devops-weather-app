#!/bin/bash

# ==========================================
# DevOps Automated API Test Suite
# Tests weather endpoint responses & caching
# ==========================================

# Exit immediately if a command exits with a non-zero status
set -e

API_URL="http://localhost:5000/api/weather"
TEST_CITY="paris"

echo "========================================="
echo "🧪 Running DevOps API Test Suite..."
echo "========================================="

# Guru Concept: Clear the cache database before starting the test 
# to guarantee a clean test environment (Test Isolation).
echo "Cleaning up local cache database..."
rm -f backend/weather.db

# Test 1: First search (Should hit the mock API / Cache Miss)
echo "Sending Test 1 request for: $TEST_CITY (expecting API fetch)..."
RESPONSE_1=$(curl -s "$API_URL?city=$TEST_CITY")
echo "Response received: $RESPONSE_1"

SOURCE_1=$(echo "$RESPONSE_1" | grep -o '"source":"[^"]*' | cut -d'"' -f4)

if [ "$SOURCE_1" == "api_mocked" ] || [ "$SOURCE_1" == "external_api" ]; then
    echo "✅ Test 1 Passed: Successfully fetched from API source: $SOURCE_1"
else
    echo "❌ Test 1 Failed: Unexpected source: $SOURCE_1"
    exit 1
fi

# Wait 2 seconds
sleep 2

# Test 2: Second search (Should hit the local SQL Cache / Cache Hit)
echo "Sending Test 2 request for: $TEST_CITY (expecting Cache hit)..."
RESPONSE_2=$(curl -s "$API_URL?city=$TEST_CITY")
echo "Response received: $RESPONSE_2"

SOURCE_2=$(echo "$RESPONSE_2" | grep -o '"source":"[^"]*' | cut -d'"' -f4)

if [ "$SOURCE_2" == "cache" ]; then
    echo "✅ Test 2 Passed: Caching verified! Retrieved from cache."
else
    echo "❌ Test 2 Failed: Expected cache hit, got source: $SOURCE_2"
    exit 1
fi

echo "========================================="
echo "🎉 All API cache tests passed successfully!"
echo "========================================="
exit 0