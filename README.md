# Subscription Cancellation Procrastinator

A blockchain-based smart contract system that humorously tracks subscription services, free trials, and the inevitable procrastination that comes with managing modern digital subscriptions.

## Overview

The Subscription Cancellation Procrastinator is a Clarity smart contract project built on the Stacks blockchain. It implements two clever contracts that help you track those subscriptions you keep meaning to cancel but never do.

## System Architecture

This project consists of two main smart contracts:

### 1. Free Trial Amnesia Inducer
Ensures you forget to cancel subscriptions until the charge hits your account. This contract manages:
- Free trial registration and tracking
- Automatic transition from trial to paid status
- Grace period monitoring
- Payment event logging
- Trial expiration reminders (that you'll definitely ignore)

### 2. Maybe I Will Use It Rationalizer
Generates excuses for keeping Premium Meditation App Tier 3 (and similar services). This contract provides:
- Rationalization generation and storage
- Service justification tracking
- Usage intention recording
- Excuse history and statistics
- Commitment reinforcement (that you won't follow through on)

## Features

- **Trial Management**: Track free trials with automatic status updates
- **Rationalization Engine**: Generate and store creative excuses for keeping subscriptions
- **User Profiles**: Maintain subscription history and rationalization patterns
- **Payment Tracking**: Log when those "surprise" charges hit your account
- **Statistics**: View your procrastination and rationalization metrics

## Smart Contract Functions

### Free Trial Amnesia Inducer

**Public Functions:**
- `register-trial`: Start tracking a new free trial
- `mark-trial-expired`: Update trial status when it expires
- `record-payment`: Log when the inevitable charge occurs
- `extend-grace-period`: Give yourself more time to procrastinate

**Read-Only Functions:**
- `get-trial-info`: Check trial status
- `get-user-trials`: View all your trials
- `is-trial-active`: See if you still have time to cancel
- `get-payment-history`: Review your procrastination costs

### Maybe I Will Use It Rationalizer

**Public Functions:**
- `add-rationalization`: Create a new excuse for keeping a subscription
- `record-usage-intention`: Log your "plan" to actually use the service
- `mark-rationalization-used`: Track when you actually used the excuse
- `update-commitment-level`: Adjust how committed you are (spoiler: not very)

**Read-Only Functions:**
- `get-rationalization`: Retrieve a specific excuse
- `get-user-rationalizations`: View all your creative justifications
- `get-service-stats`: See rationalization statistics
- `check-commitment-level`: Check how "committed" you are

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for running tests)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/mullerabba59-svg/Subscription-Cancellation-Procrastinator.git

# Navigate to project directory
cd Subscription-Cancellation-Procrastinator

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start Clarinet console
clarinet console
```

## Project Structure

```
Subscription-Cancellation-Procrastinator/
├── contracts/
│   ├── free-trial-amnesia-inducer.clar
│   └── maybe-i-will-use-it-rationalizer.clar
├── tests/
│   ├── free-trial-amnesia-inducer.test.ts
│   └── maybe-i-will-use-it-rationalizer.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Run the test suite to ensure all contracts function correctly:

```bash
npm test
```

## Use Cases

- **Personal Finance Tracking**: Monitor which subscriptions you're actually paying for
- **Behavioral Analysis**: Track your procrastination and rationalization patterns
- **Accountability**: Share your subscription habits on-chain (if you dare)
- **Gamification**: Compete with friends to see who has the most creative rationalizations

## Technical Details

- **Language**: Clarity (Smart Contract Language for Stacks Blockchain)
- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Testing Framework**: Vitest with @hirosystems/clarinet-sdk
- **Development Tool**: Clarinet

## Data Privacy

All subscription data and rationalizations are stored on-chain. While humorous in nature, consider the privacy implications before deploying with real financial data.

## Contributing

Contributions are welcome! Whether it's adding new rationalization templates, improving trial tracking logic, or enhancing the excuse generation algorithm.

## License

This project is for educational and entertainment purposes.

## Disclaimer

This is a humorous take on subscription management. While functional as a smart contract, it's primarily designed to highlight common behavioral patterns around subscription services. Use responsibly!

## Contact

GitHub: [@mullerabba59-svg](https://github.com/mullerabba59-svg)

---

*Remember: The best time to cancel that subscription was before the free trial ended. The second best time is... eventually.*
