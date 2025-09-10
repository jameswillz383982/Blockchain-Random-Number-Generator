# VRF Oracle

A trustless random number generator for blockchain applications, designed for fair lotteries and gaming applications.

## Overview

VRF Oracle is a smart contract that provides verifiable random function (VRF) capabilities to blockchain applications. It ensures that random numbers are generated in a trustless, transparent, and cryptographically verifiable manner, making it ideal for:

- Lottery systems
- Gaming applications
- NFT distributions
- Randomized selection processes

## Features

- Two-step request-fulfill pattern for randomness generation
- Cryptographic verification of random values
- Configurable range specification (min/max)
- Owner-controlled oracle operations
- Transferable ownership

## Contract Functions

### Read-Only Functions

- `get-owner`: Returns the current oracle owner
- `get-commitment`: Returns details about a specific randomness request
- `get-request-metadata`: Returns metadata about a specific request
- `scale-random`: Helper function to scale a random value to a specific range
- `verify-vrf-proof`: Verifies the cryptographic proof of the generated random number

### Public Functions

- `request-randomness`: Request a random number within a specified range
- `fulfill-randomness`: Fulfill a random number request with proof
- `transfer-ownership`: Transfer oracle ownership to a new principal

## How It Works

1. **Request Phase**: Users call `request-randomness` with their desired range and a seed value
2. **Commitment**: The contract stores a hash of the seed along with request metadata
3. **Fulfillment Phase**: The oracle owner generates a random value with cryptographic proof
4. **Verification**: The contract verifies the proof against the original commitment
5. **Result**: A verifiable random number is provided to the requester

## Error Codes

- `ERR_UNAUTHORIZED (u100)`: Caller not authorized for this operation
- `ERR_INVALID_SEED (u101)`: Invalid seed or request ID
- `ERR_INVALID_PROOF (u102)`: Cryptographic proof verification failed
- `ERR_ALREADY_COMMITTED (u103)`: Request has already been fulfilled

## Usage Example

```clarity
;; Request a random number between 1 and 100
(contract-call? .vrf-oracle request-randomness u1 u100 0x123456789abcdef)

;; Oracle owner fulfills the request
(contract-call? .vrf-oracle fulfill-randomness u0 0xabcdef123456 0x...)
```

## Testing

The contract includes a comprehensive test suite written with Vitest. To run the tests:

```bash
npm test
```

The tests verify:
- Initialization state
- Request handling
- Fulfillment logic and permissions
- Ownership management
- Helper function correctness

## Security Considerations

- The oracle owner has significant power, so ownership should be carefully managed
- Seed values should be unpredictable to prevent manipulation
- In production environments, proper cryptographic VRF verification should be implemented

## License

MIT

---

## Development Notes

### Prerequisites

- Node.js v14+
- npm or yarn

### Installation

```bash
# Clone the repository
git clone https://github.com/jameswillz/vrf-oracle.git

# Install dependencies
cd vrf-oracle
npm install
```

### Running Tests

```bash
npm test
```

### Deployment

Deploy the contract to your blockchain network using your network's deployment tools.