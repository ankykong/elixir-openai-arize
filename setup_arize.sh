#!/bin/bash

# Arize OpenTelemetry Setup Script for Elixir OpenAI Demo

echo "🔧 Arize OpenTelemetry Setup"
echo "================================"
echo ""

# Check if OpenAI API key is set
if [ -z "$OPENAI_API_KEY" ]; then
    echo "⚠️  Warning: OPENAI_API_KEY not set"
    echo "Set it with: export OPENAI_API_KEY=\"your-key\""
    echo ""
fi

# Prompt for Arize credentials
echo "Please enter your Arize credentials:"
echo "(You can find these in your Arize Space Settings)"
echo ""

read -p "Arize Space ID: " SPACE_ID
read -p "Arize API Key: " API_KEY

# Export the variables
export ARIZE_SPACE_ID="$SPACE_ID"
export ARIZE_API_KEY="$API_KEY"
export OTLP_ENDPOINT="https://otlp.arize.com/v1"

echo ""
echo "✅ Arize credentials configured!"
echo ""
echo "Environment variables set:"
echo "  ARIZE_SPACE_ID=$ARIZE_SPACE_ID"
echo "  ARIZE_API_KEY=***${ARIZE_API_KEY: -4}"
echo "  OTLP_ENDPOINT=$OTLP_ENDPOINT"
echo ""
echo "To persist these for your session, add to your shell profile:"
echo "  export ARIZE_SPACE_ID=\"$SPACE_ID\""
echo "  export ARIZE_API_KEY=\"$API_KEY\""
echo ""
echo "Now run your application with:"
echo "  iex -S mix"
echo ""

