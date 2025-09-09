#!/bin/bash
# GrantWise Multi-Agent Monitor

clear
echo "🎯 GRANTWISE AGENT MONITOR"
echo "========================="
echo ""

# Function to display agent status
show_status() {
    echo "📊 Agent Status Overview"
    echo "----------------------"
    
    # Check each agent output directory
    for i in {1..8}; do
        if [ -f "AgentOutputs/Agent$i/status.txt" ]; then
            echo "Agent $i: ✅ Active"
        else
            echo "Agent $i: ⏳ Waiting"
        fi
    done
    
    echo ""
    echo "📝 Recent Activity"
    echo "-----------------"
    tail -n 10 Shared/status.log 2>/dev/null || echo "No activity logged yet"
    
    echo ""
    echo "🚨 Current Blockers"
    echo "------------------"
    if [ -f "Shared/blockers.md" ]; then
        cat Shared/blockers.md | tail -n 5
    else
        echo "No blockers reported"
    fi
}

# Continuous monitoring
while true; do
    show_status
    echo ""
    echo "🔄 Refreshing in 10 seconds... (Ctrl+C to exit)"
    sleep 10
    clear
done