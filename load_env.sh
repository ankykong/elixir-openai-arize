#!/bin/bash

# Load environment variables from .env file
# Usage: source load_env.sh

ENV_FILE=".env"

if [ ! -f "$ENV_FILE" ]; then
    echo "❌ Error: .env file not found!"
    echo ""
    echo "To create it:"
    echo "  1. Copy the template file: cp env.template .env"
    echo "  2. Edit .env and add your actual credentials"
    echo "  3. Run: source load_env.sh"
    echo ""
    echo "See ENV_SETUP.md for detailed instructions."
    return 1
fi

echo "📄 Loading environment variables from .env..."

# Export variables from .env file (ignoring comments and empty lines)
set -a
source "$ENV_FILE"
set +a

echo "✅ Environment variables loaded!"
echo ""

# Verify OpenAI key is set
if [ -n "$OPENAI_API_KEY" ]; then
    echo "✓ OPENAI_API_KEY is set"
else
    echo "⚠️  OPENAI_API_KEY is not set in .env"
fi

# Verify Arize credentials
if [ -n "$ARIZE_SPACE_ID" ] && [ -n "$ARIZE_API_KEY" ]; then
    echo "✓ ARIZE_SPACE_ID is set"
    echo "✓ ARIZE_API_KEY is set"
    echo ""
    echo "📊 Arize observability is enabled!"
else
    echo "⚠️  Arize credentials not fully set (optional)"
fi

echo ""
echo "You can now run: iex -S mix"

