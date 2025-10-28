# Quick Start Guide 🚀

## You're Almost Ready!

Everything is installed and compiled. The application includes **OpenTelemetry tracing** with **OpenInference semantic conventions** for full observability.

Just follow these steps:

## Step 1: Get Your OpenAI API Key

1. Go to https://platform.openai.com/api-keys
2. Sign in or create an account
3. Click "Create new secret key"
4. Copy your API key

## Step 2: Set Your API Keys

You have **3 options** to set your credentials:

### ⭐ Option A: Use .env File (Recommended - Persistent)

```bash
# 1. Create .env file from template
cp env.template .env

# 2. Edit with your actual credentials
nano .env
# (or use: vim .env, code .env, etc.)

# 3. Load the environment
source load_env.sh
```

Your `.env` file should look like:
```bash
OPENAI_API_KEY=sk-your-actual-key-here
ARIZE_SPACE_ID=your-space-id-here
ARIZE_API_KEY=your-arize-key-here
```

**Benefit:** Credentials persist across terminal sessions! ✅

See **[ENV_SETUP.md](ENV_SETUP.md)** for detailed instructions.

### Option B: Use Setup Scripts

```bash
# For Arize credentials
source setup_arize.sh
```

### Option C: Manual Export (Temporary)

```bash
# Required
export OPENAI_API_KEY="your-api-key-here"

# Optional (for Arize observability)
export ARIZE_SPACE_ID="your-space-id"
export ARIZE_API_KEY="your-arize-api-key"
```

Get credentials from:
- OpenAI: https://platform.openai.com/api-keys
- Arize: https://app.arize.com/ (Space Settings)

**Note:** The app works without Arize - traces just won't be exported.

## Step 3: Run the Demo

### Option A: Use the Demo Script (Easiest)

```bash
./run_demo.sh
```

### Option B: Use IEx (Interactive)

```bash
iex -S mix
```

Then in the Elixir shell:

```elixir
# Run the full demo
ElixirOpenai.Demo.run()

# Or ask a quick question
ElixirOpenai.Demo.quick_chat("What is Elixir?")

# Or call the API directly
{:ok, response} = ElixirOpenai.chat("Tell me a joke")
IO.puts(response)
```

### Option C: Command Line

```bash
# Run the full demo
mix run -e "ElixirOpenai.Demo.run()"

# Quick chat
mix run -e 'ElixirOpenai.Demo.quick_chat("Hello!")'
```

## Example Output

When you run the demo, you'll see:

```
🚀 ElixirOpenai Demo with OpenTelemetry Tracing

==================================================

✅ Arize observability: ENABLED
   Traces will be sent to https://app.arize.com/

📝 Demo 1: Chat with Session/User Tracking
--------------------------------------------------
Response: Elixir is a functional, concurrent programming language...

📊 Trace info:
   Session ID: demo-session-a3f2b8c1
   User ID: demo-user
   Check Arize dashboard for full trace details

📝 Demo 2: Streaming Chat with Tracking
--------------------------------------------------
Response: Why did the developer go broke? Because they used up all their cache!
✓ Streaming completed
   (Same session as Demo 1 - see conversation flow in Arize)

📋 Demo 3: Available Models (first 5)
--------------------------------------------------
  • gpt-4
  • gpt-3.5-turbo
  • ...

====================================================
✓ Demo completed!

📊 Next Steps:
   1. Visit https://app.arize.com/
   2. Select your space
   3. Look for project: 'elixir-openai-project'
   4. View traces, token usage, and latency metrics
   5. Filter by session_id: demo-session-a3f2b8c1
```

## Troubleshooting

### "API key not set" error

Make sure you've exported your key in the **current terminal session**:

```bash
export OPENAI_API_KEY="sk-..."
echo $OPENAI_API_KEY  # Verify it's set
```

### Rate limit errors

If you're on a free tier, try:
- Using `gpt-3.5-turbo` instead of `gpt-4`
- Adding small delays between calls
- Checking your usage at https://platform.openai.com/usage

## What's Next?

### Learn More

- **README.md** - Complete API documentation and examples
- **ARIZE_SETUP.md** - Detailed guide on OpenTelemetry and Arize
- **config/config.exs** - Configuration options

### Key Features to Try

#### Session Tracking
```elixir
# Track a conversation
session_id = "conv-123"

ElixirOpenai.chat("What is Elixir?", session_id: session_id, user_id: "alice")
ElixirOpenai.chat("Tell me more", session_id: session_id, user_id: "alice")
```

#### View Traces
1. Go to https://app.arize.com/
2. Select your space
3. View your traces with:
   - Token usage
   - Latency metrics
   - Input/output messages
   - Error tracking

#### Monitor Performance
- Track costs per user/session
- Compare model performance (gpt-4 vs gpt-3.5-turbo)
- Identify slow requests
- Debug errors in production

Happy coding with full observability! 🎉📊

