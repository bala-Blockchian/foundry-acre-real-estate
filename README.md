# FoundryAcre

FoundryAcre is a decentralized real estate application designed to bring transparency, security, and efficiency to property transactions. By leveraging the Ethereum blockchain, FoundryAcre allows for the minting of real estate assets as NFTs and manages the complex sale process through a secure Escrow protocol.

---

## Overview

The project consists of two core smart contracts:

1. **RealEstate.sol**: An ERC721 token (NFT) that represents physical property ownership on-chain.
2. **Escrow.sol**: A multi-party agreement contract that handles the listing, earnest deposits, inspections, and final fund distribution.

### Key Features

* **Property Minting**: Unique NFTs representing real-world properties.
* **Escrow Security**: Funds are held securely in a smart contract until all conditions (Buyer, Seller, Inspector, and Lender) are met.
* **Inspection Verification**: Integrated role for property inspectors to verify the condition before the sale finalizes.
* **Lender Integration**: Supports financing workflows where a lender must approve the final transaction.

---

Based on your current project structure shown in the screenshot, here is the updated **Project Structure** section for your `README.md`. I have expanded it to clearly distinguish between the source contracts, deployment/integration scripts, and the different testing levels.

---

## Project Structure

```text
FoundryAcre/
├── src/                    # Core Smart Contracts
│   ├── RealEstate.sol      # ERC721 Property NFT Contract
│   └── Escrow.sol          # Escrow & Sales Logic Contract
├── script/                 # Deployment & Integration Logic
│   ├── Deploy.s.sol        # Escrow Interaction/Integration Script
│   └── Escrow.s.sol        # Primary Deployment Script
├── test/                   # Testing Suite
│   ├── Escrow.t.sol           # Unit Tests (Logic & Reverts)
│   └── EscrowIntegrated.t.sol # Integrated Tests (Full Workflow)
├── lib/                    # External Dependencies (OpenZeppelin, Forge-std)
├── .github/                # GitHub Actions & CI/CD Workflows
├── broadcast/              # Deployment Transaction Logs
├── .env                    # Environment Variables (Private Keys, RPC URLs)
├── foundry.toml            # Project Configuration & Remappings
└── README.md               # Project Documentation

```

### Testing Breakdown

* **Unit Tests (`Escrow.t.sol`)**: Focuses on individual function validation, access control modifiers, and edge cases for the `Escrow` and `RealEstate` contracts.
* **Integrated Tests (`EscrowIntegrated.t.sol`)**: Simulates the real-world deployment flow using the logic from your scripts to verify that the end-to-end journey (Mint -> List -> Deposit -> Approve -> Finalize) works correctly across multiple contract interactions.
---

## Installation and Setup

### Prerequisites

* Foundry installed on your machine.
* Git for dependency management.

### Setup

1. **Clone the repository:**
```bash
git clone https://github.com/your-username/FoundryAcre.git
cd FoundryAcre

```


2. **Install dependencies:**
```bash
forge install OpenZeppelin/openzeppelin-contracts

```


3. **Build the project:**
```bash
forge build

```



---

## Testing

The project uses Foundry for high-speed, Solidity-native testing.

**Run all tests:**

```bash
forge test

```

**Run with detailed traces:**

```bash
forge test -vvvv

```

---

## Deployment

To deploy to a local network (Anvil) or a live testnet:

1. **Start a local node:**
```bash
anvil

```


2. **Deploy using the script:**
```bash
# Replace with your actual private key or use Anvil default
export PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
forge script script/Deploy.s.sol:DeployRealEstate --rpc-url http://127.0.0.1:8545 --broadcast

```



---

## Smart Contract Logic

| Role | Responsibility |
| --- | --- |
| **Seller** | Mints property NFT and lists it on the Escrow contract. |
| **Buyer** | Deposits earnest money and approves the final sale. |
| **Inspector** | Reviews the property and signs off on the inspection status. |
| **Lender** | Funds the remaining balance and provides final approval. |

---

## License

This project is licensed under the **MIT License**.
