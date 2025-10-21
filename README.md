# QuantumX

A decentralized smart contract on the Stacks blockchain that manages a tokenized basket tracking quantum computing breakthroughs, research milestones, and commercialization progress. QuantumX enables stakeholders to participate in governance, track achievements in the quantum computing sector, and hold tokenized exposure to quantum technology advancement.

## Overview

QuantumX (QXC) is a SIP-010 compliant fungible token that represents a comprehensive index of quantum computing progress across three key categories:
- **Breakthroughs**: Fundamental discoveries and technological breakthroughs in quantum computing
- **Research**: Academic and industrial research milestones
- **Commercialization**: Product launches, enterprise adoption, and market expansion

The contract implements a governance mechanism where token holders can stake their tokens to participate in proposal voting and milestone validation, creating a community-driven validation system for quantum computing achievements.

## Features

### Token Management
- **SIP-010 Compliant**: Full compliance with the Stacks fungible token standard
- **Fixed Supply**: 100 million QXC tokens with 6 decimal places
- **Transfer Functionality**: Secure peer-to-peer token transfers with memo support
- **Balance Tracking**: Separate tracking for liquid and staked balances

### Staking System
- **Flexible Staking**: Stake tokens to gain governance rights
- **Unstaking**: Withdraw staked tokens back to liquid balance
- **Voting Power**: Staked amount determines voting weight in proposals
- **Minimum Stake Requirement**: 1 QXC token minimum for governance participation

### Milestone Tracking
- **Categorization**: Track milestones across three quantum computing categories
- **Verification System**: Owner-verified milestones with verifier tracking
- **Impact Scoring**: Assign impact scores to measure significance
- **Metrics Dashboard**: Automated tracking of category statistics
- **Immutable Records**: Permanent on-chain recording of quantum achievements

### Governance
- **Proposal Creation**: Stakers can create proposals for milestone validation
- **Weighted Voting**: Vote with staked tokens for proportional influence
- **Vote Protection**: One vote per account per proposal
- **Proposal Management**: Contract owner can close proposals after voting period

## Technical Specifications

### Blockchain
- **Network**: Stacks Blockchain
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: SIP-010

### Token Details
- **Name**: QuantumX Token
- **Symbol**: QXC
- **Decimals**: 6
- **Total Supply**: 100,000,000 QXC (100,000,000,000,000 micro-units)

### Categories
- **Breakthrough**: Category ID 1
- **Research**: Category ID 2
- **Commercialization**: Category ID 3

### Error Codes
- `u100`: Owner-only function
- `u101`: Not authorized
- `u102`: Insufficient balance
- `u103`: Invalid amount
- `u104`: Milestone not found
- `u105`: Milestone already exists
- `u106`: Invalid category
- `u107`: Already voted
- `u108`: Voting closed

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- Node.js v16 or higher (optional, for testing)

### Clone the Repository
```bash
git clone <repository-url>
cd QuantumX
```

### Navigate to Contract Directory
```bash
cd QuantumX_contract
```

### Install Dependencies
```bash
npm install
```

### Run Tests
```bash
clarinet test
```

### Check Contract Syntax
```bash
clarinet check
```

## Usage Examples

### Initialize the Contract
```clarity
;; Deploy and initialize (contract owner only)
(contract-call? .QuantumX initialize)
```

### Transfer Tokens
```clarity
;; Transfer 100 QXC tokens to a recipient
(contract-call? .QuantumX transfer u100000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

### Stake Tokens
```clarity
;; Stake 1000 QXC tokens for governance rights
(contract-call? .QuantumX stake u1000000000)
```

### Unstake Tokens
```clarity
;; Unstake 500 QXC tokens
(contract-call? .QuantumX unstake u500000000)
```

### Add a Milestone
```clarity
;; Add a breakthrough milestone (owner only)
(contract-call? .QuantumX add-milestone
  u"First 1000-qubit quantum processor"
  u"Company X announces successful demonstration of 1000-qubit quantum processor with improved coherence times"
  u1  ;; category-breakthrough
  u1704067200  ;; achievement date (unix timestamp)
  u95  ;; impact score
)
```

### Verify a Milestone
```clarity
;; Verify milestone ID 1 (owner only)
(contract-call? .QuantumX verify-milestone u1)
```

### Create a Proposal
```clarity
;; Create a proposal for milestone validation (requires staking)
(contract-call? .QuantumX create-proposal
  u"Validate IBM Quantum Milestone"
  u"Proposal to validate IBM's recent quantum computing breakthrough as reported in Nature journal"
  u1  ;; milestone-id
)
```

### Vote on a Proposal
```clarity
;; Vote in favor of proposal ID 1
(contract-call? .QuantumX vote-on-proposal u1 true)

;; Vote against proposal ID 1
(contract-call? .QuantumX vote-on-proposal u1 false)
```

### Close a Proposal
```clarity
;; Close voting on proposal ID 1 (owner only)
(contract-call? .QuantumX close-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract and mints the total supply to the contract owner.
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `transfer`
Transfers tokens from sender to recipient.
- **Parameters**:
  - `amount` (uint): Amount to transfer (in micro-units)
  - `sender` (principal): Sender address
  - `recipient` (principal): Recipient address
  - `memo` (optional buff 34): Optional transfer memo
- **Returns**: `(response bool uint)`

#### `stake`
Stakes tokens to gain governance rights.
- **Parameters**:
  - `amount` (uint): Amount to stake
- **Returns**: `(response bool uint)`

#### `unstake`
Unstakes tokens back to liquid balance.
- **Parameters**:
  - `amount` (uint): Amount to unstake
- **Returns**: `(response bool uint)`

#### `add-milestone`
Adds a new quantum computing milestone to the registry.
- **Parameters**:
  - `title` (string-utf8 256): Milestone title
  - `description` (string-utf8 1024): Detailed description
  - `category` (uint): Category (1=Breakthrough, 2=Research, 3=Commercialization)
  - `achievement-date` (uint): Date of achievement (unix timestamp)
  - `impact-score` (uint): Impact score (0-100)
- **Access**: Contract owner only
- **Returns**: `(response uint uint)` - Returns milestone ID

#### `verify-milestone`
Verifies a milestone as authentic.
- **Parameters**:
  - `milestone-id` (uint): ID of milestone to verify
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `create-proposal`
Creates a governance proposal for milestone validation.
- **Parameters**:
  - `title` (string-utf8 256): Proposal title
  - `description` (string-utf8 1024): Proposal description
  - `milestone-id` (uint): Associated milestone ID
- **Requirements**: Minimum stake of 1 QXC
- **Returns**: `(response uint uint)` - Returns proposal ID

#### `vote-on-proposal`
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id` (uint): ID of proposal
  - `vote-for` (bool): true for yes, false for no
- **Requirements**: Minimum stake of 1 QXC, one vote per proposal
- **Returns**: `(response bool uint)`

#### `close-proposal`
Closes an active proposal to end voting.
- **Parameters**:
  - `proposal-id` (uint): ID of proposal to close
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `set-token-uri`
Updates the token metadata URI.
- **Parameters**:
  - `new-uri` (string-utf8 256): New URI
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-name`
Returns the token name.
- **Returns**: `(response (string-ascii 32) uint)`

#### `get-symbol`
Returns the token symbol.
- **Returns**: `(response (string-ascii 10) uint)`

#### `get-decimals`
Returns the number of decimal places.
- **Returns**: `(response uint uint)`

#### `get-balance`
Returns the liquid token balance of an account.
- **Parameters**:
  - `account` (principal): Account address
- **Returns**: `uint`

#### `get-staked-balance`
Returns the staked token balance of an account.
- **Parameters**:
  - `account` (principal): Account address
- **Returns**: `uint`

#### `get-total-balance`
Returns the total balance (liquid + staked) of an account.
- **Parameters**:
  - `account` (principal): Account address
- **Returns**: `uint`

#### `get-token-uri`
Returns the token metadata URI.
- **Returns**: `(response (optional (string-utf8 256)) uint)`

#### `get-total-supply`
Returns the total token supply in circulation.
- **Returns**: `(response uint uint)`

#### `get-milestone`
Returns details of a specific milestone.
- **Parameters**:
  - `milestone-id` (uint): Milestone ID
- **Returns**: `(optional {...})` - Milestone data or none

#### `get-milestone-count`
Returns the total number of milestones.
- **Returns**: `(response uint uint)`

#### `get-proposal`
Returns details of a specific proposal.
- **Parameters**:
  - `proposal-id` (uint): Proposal ID
- **Returns**: `(optional {...})` - Proposal data or none

#### `get-proposal-count`
Returns the total number of proposals.
- **Returns**: `(response uint uint)`

#### `has-voted`
Checks if a voter has voted on a specific proposal.
- **Parameters**:
  - `proposal-id` (uint): Proposal ID
  - `voter` (principal): Voter address
- **Returns**: `bool`

#### `get-quantum-metric`
Returns a specific quantum computing metric value.
- **Parameters**:
  - `metric-name` (string-ascii 32): Metric name
- **Returns**: `uint`

#### `get-category-stats`
Returns statistics across all milestone categories.
- **Returns**: `(response {...} uint)` - Object with breakdown by category

#### `is-contract-owner`
Checks if an address is the contract owner.
- **Parameters**:
  - `address` (principal): Address to check
- **Returns**: `bool`

## Deployment Guide

### Local Development (Devnet)

1. **Start Clarinet Console**:
```bash
clarinet console
```

2. **Deploy and Initialize**:
```clarity
(contract-call? .QuantumX initialize)
```

3. **Verify Deployment**:
```clarity
(contract-call? .QuantumX get-total-supply)
(contract-call? .QuantumX get-name)
```

### Testnet Deployment

1. **Configure Testnet Settings**:
Edit `settings/Testnet.toml` with your testnet configuration.

2. **Deploy to Testnet**:
```bash
clarinet deployments apply --network=testnet
```

3. **Initialize Contract**:
Use the Stacks Explorer or CLI to call the `initialize` function.

### Mainnet Deployment

1. **Audit the Contract**:
Conduct a thorough security audit before mainnet deployment.

2. **Configure Mainnet Settings**:
Edit `settings/Mainnet.toml` with production configuration.

3. **Deploy to Mainnet**:
```bash
clarinet deployments apply --network=mainnet
```

4. **Initialize and Verify**:
Call the `initialize` function and verify all parameters are correct.

5. **Transfer Ownership** (if needed):
The contract owner is set to `tx-sender` at deployment time. Plan ownership transfer carefully.

## Security Notes

### Access Control
- **Owner Functions**: Several critical functions (`initialize`, `add-milestone`, `verify-milestone`, `close-proposal`, `set-token-uri`) are restricted to the contract owner only.
- **Owner Address**: The contract owner is permanently set to `tx-sender` at deployment and cannot be changed.
- **Governance Threshold**: A minimum stake of 1 QXC is required for proposal creation and voting.

### Best Practices
- **Initialize Once**: The `initialize` function should only be called once immediately after deployment.
- **Stake Before Governance**: Users must stake tokens before creating proposals or voting.
- **Verify Before Transferring**: Always verify recipient addresses before transferring tokens.
- **Check Balances**: Ensure sufficient liquid balance before transfers and sufficient staked balance before voting.

### Known Limitations
- **No Owner Transfer**: Contract ownership cannot be transferred after deployment.
- **No Proposal Editing**: Proposals cannot be edited after creation.
- **No Vote Changing**: Votes cannot be changed once cast.
- **No Emergency Pause**: Contract does not include emergency pause functionality.

### Security Recommendations
1. **Audit Before Mainnet**: Conduct comprehensive security audits before production deployment.
2. **Test Thoroughly**: Test all functions extensively on testnet with multiple scenarios.
3. **Monitor Events**: Track contract events for unusual activity.
4. **Verify Milestones**: Only add milestones from trusted, verifiable sources.
5. **Governance Participation**: Encourage active community participation in proposal voting.
6. **Token Custody**: Use hardware wallets or multi-sig solutions for owner keys.

### Potential Risks
- **Owner Centralization**: Contract owner has significant control over milestone addition and verification.
- **Proposal Spam**: Low staking requirement may allow proposal spam (consider increasing threshold).
- **Vote Buying**: Staked voting power could theoretically be manipulated through token accumulation.
- **Irreversible Actions**: Milestone additions and verifications are permanent.

## Contributing

Contributions are welcome. Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is provided as-is for educational and commercial use. Please review and comply with all applicable regulations regarding tokenized assets in your jurisdiction.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Inspired by the rapid advancement in quantum computing technology and the need for decentralized tracking of industry milestones.
