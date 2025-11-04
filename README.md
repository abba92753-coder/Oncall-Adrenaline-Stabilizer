# Oncall-Adrenaline-Stabilizer

Smooths your heart rate by making every page equally confusing.

## Overview

Oncall-Adrenaline-Stabilizer is a smart contract system built on the Stacks blockchain using Clarity. This project provides a humorous yet functional approach to managing on-call scenarios through two core contracts that handle runbook management and alert title transformation.

## Architecture

The system consists of two independent smart contracts:

### 1. runbook-schrodinger
**Description:** Ensures runbooks exist but only in archived Confluence spaces

This contract manages runbook lifecycle with a quantum approach - runbooks simultaneously exist and don't exist until observed. It provides:
- Runbook registration and archival
- Version tracking
- Access control mechanisms
- Metadata storage for documentation
- Search and retrieval functions

### 2. alert-title-poet
**Description:** Rewrites alerts as cryptic couplets with optional rhymes

This contract transforms mundane alert titles into poetic expressions. Features include:
- Alert title submission and transformation
- Rhyme pattern configuration
- Alert history tracking
- Priority-based categorization
- Poetic style customization

## Features

- **Decentralized Storage**: All data stored on-chain via Clarity smart contracts
- **Immutable Records**: Blockchain-backed audit trail for all operations
- **Access Control**: Built-in authorization patterns
- **Data Integrity**: Type-safe operations with Clarity's strong typing
- **No Dependencies**: Pure Clarity implementation without cross-contract calls

## Smart Contract Details

Both contracts implement:
- Data maps for efficient storage
- Public functions for user interactions
- Read-only functions for querying state
- Error handling with descriptive codes
- Event logging through print statements

## Technology Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Development Setup

1. Install Clarinet: Follow the [official Clarinet installation guide](https://docs.hiro.so/clarinet/installation)

2. Clone the repository:
```bash
git clone <repository-url>
cd Oncall-Adrenaline-Stabilizer
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Contract Deployment

Deploy to Stacks devnet for testing:
```bash
clarinet integrate
```

For mainnet deployment, configure your deployment settings and use:
```bash
clarinet deployment generate --mainnet
clarinet deployment apply --mainnet
```

## Usage Examples

### Runbook Management

Register a runbook:
```clarity
(contract-call? .runbook-schrodinger register-runbook "incident-response" "v1.0")
```

Query runbook status:
```clarity
(contract-call? .runbook-schrodinger get-runbook-status "incident-response")
```

### Alert Transformation

Submit an alert for poetic transformation:
```clarity
(contract-call? .alert-title-poet submit-alert "Database Connection Failed" u3)
```

Retrieve transformed alert:
```clarity
(contract-call? .alert-title-poet get-alert-poem u1)
```

## Testing

Each contract includes comprehensive test coverage:
- Unit tests for individual functions
- Integration tests for workflow scenarios
- Edge case validation
- Error condition handling

Run the test suite:
```bash
clarinet test
```

## Security Considerations

- All functions validate input parameters
- Access control checks prevent unauthorized operations
- No external dependencies reduce attack surface
- Read-only functions prevent state modification
- Principal-based authorization for sensitive operations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Run `clarinet check` to validate syntax
5. Submit a pull request

## License

MIT License

## Project Structure

```
Oncall-Adrenaline-Stabilizer/
├── contracts/
│   ├── runbook-schrodinger.clar
│   └── alert-title-poet.clar
├── tests/
│   ├── runbook-schrodinger.test.ts
│   └── alert-title-poet.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarity and Clarinet on the Stacks blockchain.
