#!/bin/bash
# SOVEREIGN STACK - CLAW VM SETUP
# Andrew Bruce-Sanders | iMac: 192.168.1.100
set -e

echo '=== Creating dirs ==='
mkdir -p ~/claw/skills ~/claw/logs

echo '=== Creating venv ==='
python3 -m venv ~/claw/venv

echo '=== Installing packages ==='
~/claw/venv/bin/pip install --quiet browser-use playwright langchain-ollama

echo '=== Installing Chromium ==='
~/claw/venv/bin/playwright install chromium

echo '=== Writing browser-agent.py ==='
cat > ~/claw/skills/browser-agent.py << 'PYEOF'
import asyncio, sys
from browser_use import Agent
from langchain_ollama import ChatOllama

llm = ChatOllama(model="llama3.2", base_url="http://192.168.1.100:11434")

async def run(task):
    agent = Agent(task=task, llm=llm)
    result = await agent.run()
    print(result)
    return result

if __name__ == "__main__":
    task = " ".join(sys.argv[1:]) or "Go to google.com and return the page title"
    asyncio.run(run(task))
PYEOF

echo '=== Testing Ollama connection ==='
curl -s http://192.168.1.100:11434/api/tags | python3 -c "import sys,json; d=json.load(sys.stdin); print('Ollama OK - models:', [m['name'] for m in d.get('models',[])])"

echo '=== Running browser agent test ==='
~/claw/venv/bin/python ~/claw/skills/browser-agent.py "Go to google.com and return the page title"

echo '=== DONE ==='
