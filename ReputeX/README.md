# ReputeX - Enhanced DAO Reputation System

A comprehensive reputation tracking and governance system designed specifically for Decentralized Autonomous Organizations (DAOs) on the Stacks blockchain. ReputeX provides sophisticated reputation scoring, delegation mechanisms, and milestone-based reward systems to enhance DAO governance and community participation.

##  Features

### Core Reputation System
- **Dynamic Scoring**: Real-time reputation calculation based on proposal creation, voting participation, and assignment completion
- **Engagement Analytics**: Comprehensive tracking of user participation metrics and success rates  
- **Time-based Deterioration**: Reputation naturally decreases over time to encourage continuous engagement
- **Community Endorsements**: Peer-to-peer reputation boosting system

### Advanced Governance Tools
- **Reputation Delegation**: Users can delegate up to 50% of their voting power to trusted community members
- **Weighted Voting**: Voting power scales with reputation scores and engagement history
- **Proposal Lifecycle Management**: Complete tracking from proposal creation to resolution

### Milestone & Achievement System
- **Progressive Rewards**: 10-tier milestone system with exponential requirements and rewards
- **Admin Verification**: Optional verification system for milestone achievements
- **Bonus Multipliers**: Achievement-based reputation bonuses and special privileges

##  Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-org/reputex.git
cd reputex
```

2. Install dependencies:
```bash
clarinet install
```

3. Run tests:
```bash
clarinet test
```

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

##  Usage Guide

### For DAO Members

#### Getting Started
```clarity
;; Register as a participant
(contract-call? .reputex register-participant)
```

#### Basic Participation
```clarity
;; Log a new proposal
(contract-call? .reputex log-proposal u123)

;; Vote on a proposal
(contract-call? .reputex log-vote u123)

;; Give community endorsement
(contract-call? .reputex give-community-endorsement 'SP1ABC...)
```

#### Advanced Features
```clarity
;; Delegate 25% of voting power
(contract-call? .reputex delegate-reputation 'SP1DELEGATE... u25)

;; Claim milestone reward
(contract-call? .reputex claim-milestone-reward u3)

;; Vote using delegated power
(contract-call? .reputex vote-with-delegation u456 'SP1DELEGATOR...)
```

### For DAO Administrators

#### Proposal Management
```clarity
;; Update proposal state
(contract-call? .reputex update-proposal-state u123 "successful")

;; Verify milestone achievement
(contract-call? .reputex verify-milestone-achievement 'SP1USER... u5)
```

#### System Configuration
```clarity
;; Adjust reward parameters
(contract-call? .reputex adjust-reward-parameters "proposal" u15 u3 u5)
```

##  API Reference

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-participant-analytics(principal)` | Get complete user statistics | Participant data object |
| `get-current-reputation(principal)` | Calculate current reputation score | Current reputation (uint) |
| `get-proposal-data(uint)` | Get proposal information | Proposal data object |
| `get-delegation-info(principal)` | Get delegation details | Delegation data object |
| `get-milestone-achievement(principal, uint)` | Check milestone status | Achievement data object |
| `get-effective-voting-power(principal)` | Calculate voting power | Effective voting power (uint) |

### Public Functions

#### Core Functions
- `register-participant()` - Register new DAO member
- `log-proposal(uint)` - Record new proposal creation
- `log-vote(uint)` - Record vote on existing proposal  
- `give-community-endorsement(principal)` - Endorse another member

#### Delegation System
- `delegate-reputation(principal, uint)` - Delegate voting power
- `revoke-delegation()` - Cancel existing delegation
- `vote-with-delegation(uint, principal)` - Vote using delegated power

#### Milestone System  
- `claim-milestone-reward(uint)` - Claim milestone achievement
- `verify-milestone-achievement(principal, uint)` - Admin verification

#### Administrative
- `update-proposal-state(uint, string)` - Update proposal status
- `adjust-reward-parameters(string, uint, uint, uint)` - Modify reward structure

##  Architecture

### Data Structure Overview

```
ReputeX Contract
├── participant-analytics (Core user data)
├── proposal-registry (Proposal tracking)
├── reputation-delegation (Delegation system)
├── milestone-achievements (Achievement tracking)
└── engagement-rewards (Configurable rewards)
```

### Reputation Calculation Algorithm

```
Current Reputation = Base Score + Engagement Bonus + Success Bonus - Time Deterioration
```

Where:
- **Base Score**: Cumulative reputation from activities
- **Engagement Bonus**: +50 for >75% participation rate
- **Success Bonus**: +25 per successful proposal
- **Time Deterioration**: Gradual decrease based on inactivity

### Milestone Requirements

| Level | Requirement | Reward |
|-------|-------------|---------|
| 1 | 100 reputation | 50 bonus |
| 2 | 400 reputation | 100 bonus |
| 3 | 900 reputation | 150 bonus |
| ... | level² × 100 | level × 50 |
| 10 | 10,000 reputation | 500 bonus |

##  Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/reputation_test.ts

# Check test coverage
clarinet test --coverage
```

### Test Categories
- **Unit Tests**: Individual function testing
- **Integration Tests**: Cross-feature functionality
- **Edge Case Tests**: Boundary condition handling
- **Security Tests**: Access control and validation

##  Security Considerations

### Access Controls
- Admin-only functions protected by sender verification
- Delegation limits prevent complete power transfer (max 50%)
- Principal validation prevents zero-address interactions

### Input Validation
- Comprehensive parameter checking for all public functions
- Overflow protection for arithmetic operations
- State consistency validation for proposals and delegations

### Economic Security
- Time-based reputation decay prevents inactive account exploitation
- Progressive milestone requirements prevent gaming
- Community endorsement limits reduce spam potential

##  Contributing

We welcome contributions from the community! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes with tests
4. Run the test suite (`clarinet test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Code Standards
- Follow Clarity best practices
- Include comprehensive test coverage
- Document all public functions
- Use clear, descriptive variable names

##  Roadmap

### Version 2.0 (Q2 2025)
- [ ] Multi-DAO support with cross-DAO reputation bridging
- [ ] Advanced analytics dashboard integration
- [ ] NFT-based achievement system
- [ ] Reputation staking mechanisms

### Version 2.1 (Q3 2025)
- [ ] Integration with popular DAO tooling platforms
- [ ] Mobile-first governance interface
- [ ] Automated reputation reporting
- [ ] Advanced delegation strategies

### Long-term Vision
- [ ] Cross-chain reputation portability
- [ ] AI-powered governance insights
- [ ] Decentralized reputation oracle network

##  License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

##  Acknowledgments

- [Stacks Foundation](https://stacks.org/) for the innovative blockchain platform
- [Clarity Language](https://clarity-lang.org/) for the secure smart contract language
- The broader DAO community for inspiration and feedback

##  Support & Community

- **Documentation**: [docs.reputex.io](https://docs.reputex.io)
- **Discord**: [Join our community](https://discord.gg/reputex)
- **Twitter**: [@ReputeX_DAO](https://twitter.com/ReputeX_DAO)
- **Email**: support@reputex.io

---

Built  for the DAO community on Stacks blockchain.