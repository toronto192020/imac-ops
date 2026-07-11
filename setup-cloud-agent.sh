#!/bin/bash
# CLAW VM - CLOUD BROWSER AGENT SETUP
# Auth: bu_mCTIZeAQywIOYcpxYk-KQT-6ARkO2jieAXRs8CabNNY

set -e

echo '=== Updating VENV with Cloud SDK ==='
~/claw/venv/bin/pip install --quiet browser-use-sdk

echo '=== Writing cloud-agent.py ==='
cat > ~/claw/skills/cloud-agent.py << 'EOF'
import asyncio
import sys
from browser_use_sdk.v3 import AsyncBrowserUse

# Initialize Cloud Client
client = AsyncBrowserUse(api_key="bu_mCTIZeAQywIOYcpxYk-KQT-6ARkO2jieAXRs8CabNNY")

async def run_task(task_desc):
    print(f"Starting Cloud Task: {task_desc}")
    result = await client.run(
        task_desc,
        model="claude-sonnet-4.6"
    )
    print(f"\n--- RESULT ---\n{result.output}\n--------------")

if __name__ == "__main__":
    task = " ".join(sys.argv[1:]) or "Go to news.ycombinator.com and list top 3 stories"
    asyncio.run(run_task(task))
EOF

echo '=== Testing Cloud Agent ==='
~/claw/venv/bin/python3 ~/claw/skills/cloud-agent.py "Check Hacker News top story"

echo '=== DONE ==='
echo 'To run tasks: ~/claw/venv/bin/python3 ~/claw/skills/cloud-agent.py "your task here"'
