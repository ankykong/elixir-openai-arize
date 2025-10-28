# Environment Variables Setup Guide

This guide shows you how to persist your API credentials using a `.env` file.

## Quick Setup (3 Steps)

### Step 1: Create Your .env File

```bash
cd /Users/ankurduggal/Desktop/projects/poc-help/elixir-openai

# Create .env file
cat > .env << 'EOF'
# OpenAI API Key (Required)
OPENAI_API_KEY=your-actual-openai-key-here

# Arize Credentials (Optional - for observability)
ARIZE_SPACE_ID=your-actual-space-id-here
ARIZE_API_KEY=your-actual-arize-key-here
EOF
```

**Important:** Replace the placeholder values with your actual credentials!

### Step 2: Load the Environment Variables

```bash
# Load variables into your current shell session
source load_env.sh
```

### Step 3: Run Your Application

```bash
iex -S mix
```

## Alternative: Manual .env Creation

If you prefer, create the `.env` file manually:

```bash
# 1. Copy the template
cp env.template .env

# 2. Edit with your favorite editor
nano .env
# or
vim .env
# or
code .env

# 3. Add your actual credentials, then save and exit
```

## Your .env File Should Look Like This

```bash
# OpenAI Configuration
OPENAI_API_KEY=sk-proj-abc123xyz...

# Arize Configuration
ARIZE_SPACE_ID=ABC123XYZ
ARIZE_API_KEY=def456uvw...
```

## Loading Environment Variables

### Option 1: Using load_env.sh (Recommended)

```bash
source load_env.sh
```

This will:
- ✅ Load all variables from .env
- ✅ Validate they're set correctly
- ✅ Show you what's configured

### Option 2: Manual Export

```bash
export $(cat .env | grep -v '^#' | xargs)
```

### Option 3: One-Line Setup Each Time

```bash
source load_env.sh && iex -S mix
```

## Verifying Your Setup

After loading, verify with:

```bash
# Check if variables are set
echo $OPENAI_API_KEY
echo $ARIZE_SPACE_ID
echo $ARIZE_API_KEY
```

Or start the app and look for the configuration banner:

```bash
iex -S mix
```

You should see:

```
======================================================================
🔧 OpenTelemetry & Arize Configuration
======================================================================
✅ Arize: ENABLED
   Space ID: ABC123XYZ
   API Key:  def4***6uvw
   ...
```

## Making It Permanent (Optional)

If you want these variables available in every new terminal session:

### For zsh (macOS default):

```bash
# Add to ~/.zshrc
cat >> ~/.zshrc << 'EOF'

# Elixir OpenAI Project
export OPENAI_API_KEY="your-key"
export ARIZE_SPACE_ID="your-space-id"
export ARIZE_API_KEY="your-arize-key"
EOF

# Reload
source ~/.zshrc
```

### For bash:

```bash
# Add to ~/.bashrc or ~/.bash_profile
cat >> ~/.bashrc << 'EOF'

# Elixir OpenAI Project
export OPENAI_API_KEY="your-key"
export ARIZE_SPACE_ID="your-space-id"
export ARIZE_API_KEY="your-arize-key"
EOF

# Reload
source ~/.bashrc
```

## Security Best Practices

✅ **DO:**
- Keep `.env` file in `.gitignore` (already configured)
- Never commit `.env` to version control
- Use different credentials for dev/staging/production
- Rotate keys regularly

❌ **DON'T:**
- Share your `.env` file
- Commit credentials to Git
- Use production keys in development
- Store credentials in code files

## Troubleshooting

### Problem: Variables Not Loading

**Solution 1:** Make sure you're using `source` (not just running the script):
```bash
# ✅ Correct
source load_env.sh

# ❌ Wrong (won't persist variables)
./load_env.sh
```

**Solution 2:** Check if .env file exists:
```bash
ls -la .env
```

**Solution 3:** Verify .env file format (no spaces around `=`):
```bash
# ✅ Correct
OPENAI_API_KEY=sk-123abc

# ❌ Wrong
OPENAI_API_KEY = sk-123abc
```

### Problem: .env File Not Found

```bash
# Create from template
cp env.template .env

# Edit with your credentials
nano .env
```

### Problem: Still Shows DISABLED

Make sure:
1. ✅ You ran `source load_env.sh` (not just `./load_env.sh`)
2. ✅ Your .env has actual values (not placeholders)
3. ✅ No spaces around `=` in .env
4. ✅ Variables are exported in current shell: `echo $ARIZE_SPACE_ID`

### Problem: Need to Start Fresh

```bash
# Unset all variables
unset OPENAI_API_KEY ARIZE_SPACE_ID ARIZE_API_KEY

# Reload from .env
source load_env.sh

# Verify
iex -S mix
```

## Quick Reference

| Command | Description |
|---------|-------------|
| `cp env.template .env` | Create .env from template |
| `nano .env` | Edit .env file |
| `source load_env.sh` | Load variables |
| `echo $ARIZE_SPACE_ID` | Check if variable is set |
| `iex -S mix` | Start application |
| `cat .env` | View .env contents |

## Example Complete Workflow

```bash
# 1. Navigate to project
cd /Users/ankurduggal/Desktop/projects/poc-help/elixir-openai

# 2. Create .env file
cp env.template .env

# 3. Edit with your credentials
nano .env
# (Add your actual API keys, save and exit)

# 4. Load environment
source load_env.sh

# 5. Run the app
iex -S mix

# 6. Run demo
ElixirOpenai.Demo.run()
```

## Next Steps

Once your environment is set up:

1. **Test the connection:**
   ```elixir
   ElixirOpenai.Demo.run()
   ```

2. **View traces in Arize:**
   - Visit https://app.arize.com/
   - Select your space
   - Look for project: `elixir-openai-project`

3. **Start building:**
   ```elixir
   {:ok, response} = ElixirOpenai.chat("Hello!")
   ```

## Getting Your Credentials

### OpenAI API Key
- Visit: https://platform.openai.com/api-keys
- Click "Create new secret key"
- Copy the key (starts with `sk-`)

### Arize Credentials
- Visit: https://app.arize.com/
- Go to Space Settings (gear icon)
- Copy your Space ID and API Key

---

Need help? Check the main README.md or ARIZE_SETUP.md for more details.

