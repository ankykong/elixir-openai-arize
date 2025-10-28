#!/bin/bash

# Quick demo script for ElixirOpenai

echo "🚀 ElixirOpenai Quick Demo"
echo "================================"
echo ""

# Check if OPENAI_API_KEY is set
if [ -z "$OPENAI_API_KEY" ]; then
    echo "❌ Error: OPENAI_API_KEY environment variable is not set!"
    echo ""
    echo "Please set your OpenAI API key first:"
    echo "  export OPENAI_API_KEY=\"your-api-key-here\""
    echo ""
    echo "Get your API key from: https://platform.openai.com/api-keys"
    exit 1
fi

echo "✓ API key detected"
echo ""
echo "Starting demo..."
echo ""

# Run the demo
mix run -e "ElixirOpenai.Demo.run()"

