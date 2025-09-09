#!/bin/bash
# GrantWise Master Orchestrator Dashboard

# Colors for terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear
echo -e "${BLUE}🎯 GRANTWISE ORCHESTRATOR DASHBOARD${NC}"
echo "===================================="
echo "Project: AI Grant Writer for Community Heroes"
echo "Agents: 8 Active Claude Sessions"
echo "Target: $6k MRR in 6 months"
echo ""

# Function to check agent progress
check_agent() {
    agent_num=$1
    agent_name=$2
    output_file=$3
    
    if [ -f "$output_file" ]; then
        echo -e "${GREEN}✅ Agent $agent_num ($agent_name): OUTPUT READY${NC}"
        echo "   → $(wc -l < "$output_file") lines written"
    elif [ -f "AgentOutputs/Agent$agent_num/status.txt" ]; then
        echo -e "${YELLOW}⏳ Agent $agent_num ($agent_name): IN PROGRESS${NC}"
    else
        echo -e "${RED}⏸️  Agent $agent_num ($agent_name): WAITING${NC}"
    fi
}

echo -e "${BLUE}📊 AGENT STATUS${NC}"
echo "---------------"
check_agent 1 "Market Validator" "AgentOutputs/Agent1/market-analysis.md"
check_agent 2 "Data Architect" "AgentOutputs/Agent2/data-model.swift"
check_agent 3 "AI Prompt Eng" "AgentOutputs/Agent3/prompt-library.json"
check_agent 4 "SwiftUI Dev" "Features/Home/HomeView.swift"
check_agent 5 "Paywall Opt" "AgentOutputs/Agent5/paywall-flow.swift"
check_agent 6 "Compliance Eng" "AgentOutputs/Agent6/compliance-rules.json"
check_agent 7 "Community Build" "AgentOutputs/Agent7/engagement-features.md"
check_agent 8 "Launch Strategy" "AgentOutputs/Agent8/launch-plan.md"

echo ""
echo -e "${BLUE}📝 RECENT ACTIVITY${NC}"
echo "-----------------"
tail -n 5 Shared/status.log 2>/dev/null || echo "No activity logged yet"

echo ""
echo -e "${BLUE}🚨 BLOCKERS${NC}"
echo "-----------"
if [ -s "Shared/blockers.md" ]; then
    tail -n 3 Shared/blockers.md
else
    echo -e "${GREEN}No blockers reported${NC}"
fi

echo ""
echo -e "${BLUE}📈 PROJECT PROGRESS${NC}"
echo "------------------"
# Count completed outputs
completed=0
total=8
[ -f "AgentOutputs/Agent1/market-analysis.md" ] && ((completed++))
[ -f "AgentOutputs/Agent2/data-model.swift" ] && ((completed++))
[ -f "AgentOutputs/Agent3/prompt-library.json" ] && ((completed++))
[ -f "Features/Home/HomeView.swift" ] && ((completed++))
[ -f "AgentOutputs/Agent5/paywall-flow.swift" ] && ((completed++))
[ -f "AgentOutputs/Agent6/compliance-rules.json" ] && ((completed++))
[ -f "AgentOutputs/Agent7/engagement-features.md" ] && ((completed++))
[ -f "AgentOutputs/Agent8/launch-plan.md" ] && ((completed++))

percentage=$((completed * 100 / total))
echo "Overall: $completed/$total agents complete ($percentage%)"

# Progress bar
echo -n "["
for i in {1..20}; do
    if [ $i -le $((percentage / 5)) ]; then
        echo -n "▓"
    else
        echo -n "░"
    fi
done
echo "] $percentage%"

echo ""
echo -e "${BLUE}🔄 NEXT STEPS${NC}"
echo "-------------"
if [ $completed -eq 0 ]; then
    echo "1. Agent 1 should complete market analysis first"
    echo "2. Agents 2-3 can start planning in parallel"
    echo "3. Agent 4 waits for 1-3 to complete"
elif [ $completed -lt 3 ]; then
    echo "1. Complete research phase (Agents 1-3)"
    echo "2. Begin development phase (Agent 4)"
    echo "3. Prepare monetization (Agent 5)"
elif [ $completed -lt 6 ]; then
    echo "1. Complete core development"
    echo "2. Integrate compliance and engagement"
    echo "3. Begin testing with Agent 4's output"
else
    echo "1. Finalize all components"
    echo "2. Run integration tests"
    echo "3. Prepare for TestFlight"
fi

echo ""
echo "Last updated: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Refresh: ./orchestrator.sh"