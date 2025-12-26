# Authorization-Governed Secure Vault

## Overview

This project implements a secure, authorization-governed vault system using two on-chain smart contracts.

The system separates fund custody from permission validation. The vault contract is responsible only for holding and transferring funds, while a dedicated authorization manager contract validates withdrawal permissions that are generated off-chain and consumed exactly once on-chain.

This architecture reflects real-world decentralized systems where trust boundaries are intentionally separated to improve security and clarity.

## Architecture

The system consists of two contracts:

1. AuthorizationManager

   - Validates withdrawal permissions
   - Verifies off-chain signatures
   - Ensures each authorization is consumed exactly once

2. SecureVault
   - Holds native blockchain currency
   - Accepts deposits from any address
   - Executes withdrawals only after authorization validation

The vault never performs signature verification itself and relies exclusively on the authorization manager for permission checks.

## Authorization and Withdrawal Flow

1. Off-chain Authorization Generation  
   A trusted off-chain signer constructs an authorization containing:

- The vault contract address
- The recipient address
- The withdrawal amount
- The blockchain network identifier
- A unique nonce

This authorization data is hashed deterministically and signed using the signer's private key.

2. Deposit  
   Any address may deposit native currency into the SecureVault by sending funds directly to the contract address. Each deposit emits a Deposit event.

3. Withdrawal Request  
   To withdraw funds, a caller submits:

- The authorization data
- The corresponding signature

The SecureVault forwards this information to the AuthorizationManager for validation.

4. Authorization Validation  
   The AuthorizationManager verifies:

- The signature matches the trusted signer
- The authorization has not been used before

Once validated, the authorization is marked as consumed and cannot be reused.

5. Fund Transfer  
   After successful authorization:

- The vault checks internal accounting
- State is updated
- Funds are transferred to the recipient
- A Withdrawal event is emitted

Any invalid or reused authorization causes the transaction to revert deterministically.

## Local Execution with Docker

### Prerequisites

- Docker
- Docker Compose

### Running the System

From the project root directory, run:

docker-compose up --build

This command performs the following actions:

- Starts a local Hardhat blockchain node
- Compiles the smart contracts
- Deploys the AuthorizationManager contract
- Deploys the SecureVault contract with the authorization manager address
- Prints deployed contract addresses and network information to the logs

The local blockchain RPC endpoint is exposed at:
http://localhost:8545

### Observability

- Deposit events are emitted whenever funds are sent to the vault
- Authorization consumption occurs exactly once per authorization
- Withdrawal events are emitted after successful authorized transfers
- Any invalid or reused authorization causes a transaction revert

All behavior is deterministic and reproducible in the local Docker environment.
