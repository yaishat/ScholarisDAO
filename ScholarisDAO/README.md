# Scholaris DAO

## 🎓 Democratizing Research Funding Through Blockchain Technology

Scholaris DAO is a decentralized autonomous organization built on the Stacks blockchain that revolutionizes how research is funded. By leveraging peer review and collective decision-making, Scholaris creates a transparent, democratic platform where scholars can propose, evaluate, and fund research projects without traditional institutional barriers.

## 📖 Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [How It Works](#how-it-works)
- [Smart Contract Functions](#smart-contract-functions)
- [Getting Started](#getting-started)
- [Usage Examples](#usage-examples)
- [Token Economics](#token-economics)
- [Governance](#governance)
- [Security Considerations](#security-considerations)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)

## 🌟 Overview

Traditional research funding often faces challenges:
- **Centralized control** by institutions and grant committees
- **Long approval processes** that can take months or years
- **Limited accessibility** for independent researchers
- **Lack of transparency** in funding decisions
- **Geographic and institutional bias**

Scholaris DAO addresses these issues by creating a decentralized platform where:
- Any scholar can join and participate
- Research proposals are evaluated through transparent peer review
- Funding decisions are made collectively by the scholarly community
- All transactions and votes are recorded on the blockchain
- Global participation is encouraged regardless of institutional affiliation

## ✨ Key Features

### 🔬 **Open Participation**
- Any researcher or scholar can join the DAO
- No institutional requirements or gatekeepers
- Global accessibility with blockchain technology

### 👥 **Peer Review System**
- Community-driven evaluation of research proposals
- Transparent voting mechanism
- Protection against duplicate reviews

### 💰 **Flexible Funding**
- Scholars can contribute funds to the DAO treasury
- Democratic allocation based on peer review outcomes
- Automated distribution through smart contracts

### 📊 **Complete Transparency**
- All proposals, reviews, and funding decisions on-chain
- Immutable record of scholarly collaboration
- Public visibility of fund allocation

### ⚡ **Fast Processing**
- 24-hour review periods (144 Stacks blocks)
- Immediate funding distribution upon approval
- No lengthy bureaucratic processes

## 🔄 How It Works

### 1. **Joining the DAO**
Researchers become scholars by calling the `join-scholaris-dao` function, which registers them in the system.

### 2. **Contributing Funds**
Scholars can contribute to the DAO treasury using `add-funding`, which mints Scholaris tokens representing their contribution.

### 3. **Submitting Proposals**
Scholars submit research proposals with funding requirements and designated recipients using `submit-proposal`.

### 4. **Peer Review Process**
- Review period: 144 blocks (~24 hours)
- Scholars evaluate proposals using `submit-review`
- Each scholar can review each proposal only once
- Binary approve/reject voting system

### 5. **Funding Distribution**
- After review period ends, `distribute-funding` can be called
- Proposals with more approvals than rejections receive funding
- Funds are automatically transferred to the designated grantee
- Treasury balance must be sufficient for the request

## 📋 Smart Contract Functions

### Public Functions

#### `join-scholaris-dao()`
Registers the caller as a scholar in the DAO.
- **Returns:** `(ok true)` on success

#### `add-funding(amount: uint)`
Adds funding to the DAO treasury by minting tokens to the sender.
- **Parameters:** `amount` - Number of tokens to mint
- **Requirements:** Caller must be a registered scholar
- **Returns:** Result of token minting operation

#### `submit-proposal(funding-request: uint, grantee: principal)`
Submits a new research proposal for review.
- **Parameters:** 
  - `funding-request` - Amount of funding requested
  - `grantee` - Address that will receive funds if approved
- **Requirements:** Caller must be a registered scholar
- **Returns:** Experiment ID of the created proposal

#### `submit-review(experiment-id: uint, approve: bool)`
Submits a peer review for a research proposal.
- **Parameters:**
  - `experiment-id` - ID of the proposal to review
  - `approve` - `true` to approve, `false` to reject
- **Requirements:** 
  - Caller must be a registered scholar
  - Review period must still be open
  - Caller cannot have already reviewed this proposal
- **Returns:** `(ok true)` on success

#### `distribute-funding(experiment-id: uint)`
Distributes funding to an approved research proposal.
- **Parameters:** `experiment-id` - ID of the proposal to fund
- **Requirements:**
  - Review period must be closed
  - Proposal must not already be funded
  - Proposal must have more approvals than rejections
  - Treasury must have sufficient funds
- **Returns:** `(ok true)` on success

### Read-Only Functions

#### `is-scholar(scientist: principal)`
Checks if an address is registered as a scholar.

#### `get-dao-treasury()`
Returns the current DAO treasury balance.

#### `get-experiment-info(experiment-id: uint)`
Returns detailed information about a specific proposal.

#### `get-scholar-balance(scholar: principal)`
Returns a scholar's token balance.

#### `get-current-experiment-id()`
Returns the current experiment sequence number.

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (e.g., Hiro Wallet, Xverse)
- STX tokens for transaction fees
- Access to Stacks blockchain (mainnet or testnet)

### Deployment
1. Deploy the smart contract to Stacks blockchain
2. Note the contract address for interaction
3. Fund the initial treasury if desired

### For Scholars
1. **Join the DAO:** Call `join-scholaris-dao()`
2. **Contribute Funds:** Use `add-funding(amount)` to support research
3. **Submit Proposals:** Create proposals with `submit-proposal(funding, grantee)`
4. **Review Research:** Evaluate proposals with `submit-review(id, approve)`

## 💡 Usage Examples

### Joining as a Scholar
```clarity
(contract-call? .scholaris-dao join-scholaris-dao)
```

### Contributing $1000 worth of tokens
```clarity
(contract-call? .scholaris-dao add-funding u1000000000) ;; Amount in micro-tokens
```

### Submitting a Research Proposal
```clarity
(contract-call? .scholaris-dao submit-proposal u500000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Reviewing a Proposal (Approval)
```clarity
(contract-call? .scholaris-dao submit-review u1 true)
```

### Distributing Funds to Approved Proposal
```clarity
(contract-call? .scholaris-dao distribute-funding u1)
```

## 🪙 Token Economics

### Scholaris Token (SCHO)
- **Supply:** Unlimited (minted when scholars contribute funds)
- **Purpose:** Represents contribution to DAO treasury
- **Distribution:** Automatic upon funding contribution
- **Utility:** Enables participation in DAO governance (future feature)

### Funding Mechanism
- Scholars contribute funds by minting tokens
- Token amount represents their contribution level
- Treasury accumulates all contributed tokens
- Approved research receives direct funding from treasury

## 🏛️ Governance

### Current Model
- **Participation:** Any registered scholar can review proposals
- **Decision Making:** Simple majority (approvals > rejections)
- **Review Period:** 24 hours (144 Stacks blocks)
- **Execution:** Automatic funding distribution

### Future Enhancements
- Weighted voting based on token holdings
- Reputation system for reviewers
- Multi-tier proposal categories
- Extended governance for DAO parameters

## 🔒 Security Considerations

### Built-in Protections
- **Duplicate Review Prevention:** Each scholar can only review each proposal once
- **Time-based Controls:** Review periods prevent rushing decisions
- **Fund Safety:** Automatic checks ensure sufficient treasury balance
- **Access Control:** Only registered scholars can participate

### Potential Risks
- **Sybil Attacks:** Multiple accounts by single entity (mitigated by on-chain identity)
- **Funding Concentration:** Large contributors might have disproportionate influence
- **Review Quality:** No mechanism to ensure review thoroughness

### Best Practices
- Scholars should carefully evaluate proposals
- Consider implementing reputation systems
- Monitor for unusual voting patterns
- Regular security audits recommended
