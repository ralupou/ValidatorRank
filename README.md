# ValidatorRank

ValidatorRank is an address reputation system smart contract for validator performance and reliability scoring on the Stacks blockchain. This contract provides a comprehensive framework for tracking, managing, and scoring validator performance through community voting and authorized performance metrics reporting.

## Features

- **Validator Registration**: Register new validators with initial reputation scores
- **Community Voting**: Allow community members to vote positively or negatively on validator performance
- **Performance Metrics Tracking**: Monitor validator uptime, slash events, and block production
- **Authorized Reporting**: Designate trusted reporters to update performance metrics
- **Reputation Scoring**: Dynamic reputation calculation based on votes and performance
- **Validator Management**: Activate/deactivate validators as needed
- **Duplicate Vote Prevention**: Ensures each address can only vote once per validator

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Constants

- **MAX_SCORE**: 100 (maximum reputation score)
- **MIN_SCORE**: 0 (minimum reputation score)
- **INITIAL_SCORE**: 50 (default score for new validators)

### Error Codes

- `u100`: ERR-UNAUTHORIZED - Caller not authorized for this operation
- `u101`: ERR-VALIDATOR-NOT-FOUND - Validator does not exist or is inactive
- `u102`: ERR-INVALID-SCORE - Score value is outside valid range
- `u103`: ERR-ALREADY-EXISTS - Entity already exists (validator or vote)
- `u104`: ERR-INVALID-PARAMETERS - Invalid input parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (for development dependencies)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ValidatorRank
```

2. Navigate to the contract directory:
```bash
cd ValidatorRank_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Deploy Contract

```bash
clarinet deploy --testnet
```

### Register a Validator

Only the contract owner can register new validators:

```clarity
(contract-call? .ValidatorRank register-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Vote for a Validator

Community members can vote positively or negatively:

```clarity
;; Positive vote
(contract-call? .ValidatorRank vote-for-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)

;; Negative vote
(contract-call? .ValidatorRank vote-for-validator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM false)
```

### Update Performance Metrics

Authorized reporters can update validator performance data:

```clarity
(contract-call? .ValidatorRank update-performance-metrics
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u95   ;; uptime percentage
  u0    ;; slash count
  u1000 ;; blocks produced
)
```

### Query Validator Information

```clarity
;; Get complete validator info
(contract-call? .ValidatorRank get-validator-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get reputation score only
(contract-call? .ValidatorRank get-reputation-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get performance metrics
(contract-call? .ValidatorRank get-performance-metrics 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `register-validator`
- **Purpose**: Register a new validator in the system
- **Access**: Contract owner only
- **Parameters**: `validator` (principal)
- **Returns**: `(response bool uint)`

#### `vote-for-validator`
- **Purpose**: Cast a positive or negative vote for a validator
- **Access**: Any address (one vote per validator)
- **Parameters**: `validator` (principal), `is-positive` (bool)
- **Returns**: `(response bool uint)`

#### `update-performance-metrics`
- **Purpose**: Update validator performance data
- **Access**: Authorized reporters only
- **Parameters**: `validator` (principal), `uptime` (uint), `slash-count` (uint), `blocks-produced` (uint)
- **Returns**: `(response bool uint)`

#### `authorize-reporter`
- **Purpose**: Grant reporting permissions to an address
- **Access**: Contract owner only
- **Parameters**: `reporter` (principal)
- **Returns**: `(response bool uint)`

#### `revoke-reporter`
- **Purpose**: Remove reporting permissions from an address
- **Access**: Contract owner only
- **Parameters**: `reporter` (principal)
- **Returns**: `(response bool uint)`

#### `deactivate-validator`
- **Purpose**: Deactivate a validator (stops accepting votes)
- **Access**: Contract owner only
- **Parameters**: `validator` (principal)
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-validator-info`
- **Purpose**: Retrieve complete validator information
- **Parameters**: `validator` (principal)
- **Returns**: `(optional {reputation-score: uint, total-votes: uint, positive-votes: uint, registration-block: uint, is-active: bool})`

#### `get-performance-metrics`
- **Purpose**: Retrieve validator performance metrics
- **Parameters**: `validator` (principal)
- **Returns**: `(optional {uptime-percentage: uint, slash-count: uint, blocks-produced: uint, last-activity-block: uint})`

#### `get-reputation-score`
- **Purpose**: Get validator's current reputation score
- **Parameters**: `validator` (principal)
- **Returns**: `(response uint uint)`

#### `has-voted`
- **Purpose**: Check if an address has voted for a specific validator
- **Parameters**: `voter` (principal), `validator` (principal)
- **Returns**: `bool`

#### `get-total-validators`
- **Purpose**: Get the total number of registered validators
- **Returns**: `(response uint uint)`

#### `is-authorized-reporter`
- **Purpose**: Check if an address is authorized to report metrics
- **Parameters**: `reporter` (principal)
- **Returns**: `bool`

#### `get-contract-owner`
- **Purpose**: Get the contract owner's address
- **Returns**: `principal`

## Deployment Guide

### Testnet Deployment

1. Configure your Clarinet.toml for testnet
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Update settings in `settings/Mainnet.toml`
2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup

1. **Authorize Initial Reporters**: Call `authorize-reporter` for trusted performance metric reporters
2. **Register Initial Validators**: Use `register-validator` to add validators to the system
3. **Test Functionality**: Verify voting and metric reporting work correctly

## Security Notes

### Access Control
- **Contract Owner**: Has exclusive rights to register/deactivate validators and manage reporters
- **Authorized Reporters**: Can update performance metrics but cannot modify validator registration
- **Community**: Can vote on validators but cannot directly modify scores or metrics

### Safety Measures
- **Duplicate Vote Prevention**: Each address can only vote once per validator
- **Parameter Validation**: Uptime percentages are capped at 100%, scores bounded between 0-100
- **State Verification**: All operations verify validator existence and active status

### Known Limitations
- Reputation scores have a simple calculation that may not account for all performance factors
- No mechanism to reset or modify existing votes
- Performance metrics rely on trusted reporters for accuracy

### Recommendations
- Implement additional validation for performance metric reporters
- Consider implementing time-based score decay for inactive validators
- Add governance mechanisms for modifying contract parameters
- Implement slashing penalties that directly affect reputation scores

## Development

### Running Tests
```bash
clarinet test
```

### Code Formatting
```bash
clarinet check
```

### Local Development
```bash
clarinet console
```

## License

This project is open source. Please refer to the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

For questions or support, please open an issue in the repository.