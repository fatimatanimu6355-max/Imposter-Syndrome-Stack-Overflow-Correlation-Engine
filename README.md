# Imposter Syndrome Stack Overflow Correlation Engine

## Overview

The **Imposter Syndrome Stack Overflow Correlation Engine** is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project humorously tracks developer behaviors and anxiety patterns through on-chain data storage and analysis.

## Description

This smart contract system analyzes developer behavior patterns by tracking:
- Search history correlations (e.g., "how to exit vim" → "am I a real developer?" → "should I switch careers?")
- Code snippets copied without full understanding
- Anxiety levels when senior developers review pull requests

The system provides a transparent, immutable record of common developer experiences and imposter syndrome triggers in a lighthearted, relatable way.

## Features

### Contract 1: Copied Code Without Understanding Counter
- **Purpose**: Tracks code snippets that developers paste and use successfully despite not fully understanding them
- **Key Functionality**:
  - Record code snippets with metadata (source, language, timestamp)
  - Track usage statistics and success rates
  - Query snippets by developer or source
  - Update understanding status over time

### Contract 2: Senior Dev Near Me Panic Level
- **Purpose**: Measures anxiety spikes when senior developers review pull requests or code
- **Key Functionality**:
  - Record panic events with severity levels
  - Track pull request review correlations
  - Calculate average panic levels per developer
  - Historical panic pattern analysis

## Architecture

### Smart Contracts

1. **copied-code-without-understanding-counter.clar**
   - Manages snippet storage and tracking
   - Implements counter mechanisms
   - Provides query functions for data retrieval

2. **senior-dev-near-me-panic-level.clar**
   - Records panic events
   - Calculates panic metrics
   - Correlates events with PR reviews

### Data Structures

Both contracts utilize Clarity's native data structures:
- Maps for efficient key-value storage
- Data variables for global state
- Tuples for complex data representation

## Technology Stack

- **Blockchain**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet Testing Framework

## Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v14 or higher)
- Git

## Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Imposter-Syndrome-Stack-Overflow-Correlation-Engine

# Install dependencies
npm install
```

## Usage

### Local Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local development environment
clarinet integrate
```

### Contract Deployment

```bash
# Deploy to testnet
clarinet deployments apply -p testnet

# Deploy to mainnet
clarinet deployments apply -p mainnet
```

## Contract Functions

### Copied Code Counter Functions
- `record-snippet`: Add a new code snippet entry
- `get-snippet`: Retrieve snippet information
- `update-understanding`: Mark snippet as understood
- `get-total-snippets`: Get total number of tracked snippets

### Panic Level Functions
- `record-panic-event`: Log a new panic event
- `get-panic-level`: Retrieve panic level for a specific event
- `calculate-average-panic`: Get average panic level for a developer
- `get-panic-history`: View historical panic events

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/copied-code-without-understanding-counter_test.ts
```

## Security Considerations

- All functions include proper authorization checks
- Input validation prevents malicious data entry
- Read-only functions ensure data integrity
- Contract owner privileges are clearly defined

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Roadmap

- [ ] Add analytics dashboard
- [ ] Implement token rewards for honesty
- [ ] Create community leaderboards
- [ ] Add integration with developer tools
- [ ] Mobile app development

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with Clarinet by Hiro Systems
- Inspired by the collective imposter syndrome of developers everywhere
- Special thanks to Stack Overflow for being there when we need it most

## Contact

For questions, issues, or suggestions, please open an issue on GitHub.

---

**Disclaimer**: This project is meant for educational and entertainment purposes. Any resemblance to real developer anxiety is purely intentional and entirely relatable.
