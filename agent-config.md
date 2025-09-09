# GrantWise Multi-Agent Configuration
# This file coordinates all 8 agents working on the SwiftUI project

## Agent Roles & Responsibilities

### Agent 1: Market Validator
- **Input**: App concept and target users
- **Output**: `AgentOutputs/Agent1/market-analysis.md`
- **Dependencies**: None (runs first)

### Agent 2: Grant Data Architect  
- **Input**: Market analysis
- **Output**: `AgentOutputs/Agent2/data-model.swift`
- **Dependencies**: Agent 1 completion

### Agent 3: AI Prompt Engineer
- **Input**: Grant types and sections
- **Output**: `AgentOutputs/Agent3/prompt-library.json`
- **Dependencies**: Agent 2 schema

### Agent 4: SwiftUI Developer
- **Input**: All design docs
- **Output**: Complete SwiftUI views in `Features/`
- **Dependencies**: Agents 1-3

### Agent 5: Paywall Optimizer
- **Input**: User journey and pricing
- **Output**: `AgentOutputs/Agent5/paywall-flow.swift`
- **Dependencies**: Agent 4 base app

### Agent 6: Compliance Engine
- **Input**: Grant requirements
- **Output**: `AgentOutputs/Agent6/compliance-rules.json`
- **Dependencies**: Agent 2 data model

### Agent 7: Community Builder
- **Input**: User personas
- **Output**: `AgentOutputs/Agent7/engagement-features.md`
- **Dependencies**: Agent 4 UI

### Agent 8: Launch Strategist
- **Input**: All agent outputs
- **Output**: `AgentOutputs/Agent8/launch-plan.md`
- **Dependencies**: All agents

## Communication Protocol

1. **Status Updates**: Each agent writes to `Shared/status.log`
2. **Blockers**: Report in `Shared/blockers.md`
3. **Handoffs**: Use `Shared/handoffs/` directory
4. **Code Reviews**: Tag in `Shared/reviews.md`

## File Sharing Rules

- **Models**: All share `Core/Models/`
- **UI Components**: Shared in `Core/Extensions/`
- **API Keys**: Store in `Shared/Configs/secrets.json` (gitignored)
- **Test Data**: Use `Shared/Data/`

## Sync Points

- Every 2 hours: Status check
- Daily: Integration test
- Before handoff: Code review

## Emergency Protocols

If blocked > 30 mins:
1. Post in `Shared/blockers.md`
2. Tag dependent agents
3. Escalate to orchestrator

---

*Last Updated: [Auto-timestamp]*
*Version: 1.0.0*