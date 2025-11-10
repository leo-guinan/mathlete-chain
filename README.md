# Mathlete Chain

**A Trust-Weighted Ledger for Verified Understanding**

> "As belief coheres, the math compounds."

The Mathlete Chain transforms research into a living network where every idea, model, and experiment is tokenized as a measurement of trust in a claim about reality.

## Overview

Mathlete Chain is a blockchain-based system for tokenizing research claims and tracking their verification over time. Each research artifact becomes a **Mathlete Token (MLT)** that evolves as validators replicate results and reduce uncertainty.

### Key Features

- **ERC-1155 Research Claims**: Tokenize research artifacts with verifiable metadata
- **Epoch-Based Updates**: Track trust, uncertainty, and understanding over time
- **Oracle-Signed Data**: Cryptographic signatures ensure data integrity
- **Tiered Pricing**: Flexible minting with allowlist and public tiers
- **Revenue Splits**: Automatic distribution to validation pool, authors, and treasury

## Project Structure

```
mathlete-chain/
├── contracts/          # Solidity smart contracts
│   └── MathleteClaims.sol
├── scripts/            # Deployment and management scripts
│   ├── deploy.ts
│   └── updateEpoch.ts
├── oracle/             # Oracle signing scripts
│   ├── sign_epoch.py
│   └── keys/           # Oracle keys (gitignored)
├── whitepaper/         # Documentation
│   ├── mathlete-chain-genesis.md
│   ├── appendix-mathematical-foundations.md
│   └── appendix-prox-tokenomics.md
├── data/               # Research data and artifacts
│   ├── manifest.json
│   ├── mathlete_lifecycle_simulation.csv
│   ├── mathlete_lifecycle_simulation.py
│   └── prove_model.py
├── media/              # Visualizations
│   └── mathlete_lifecycle_simulation.png
└── apps/               # Frontend applications
    └── metalabel/      # Metalabel drop configuration
```

## Quick Start

### Prerequisites

- Node.js 18+
- pnpm (or npm)
- Python 3.9+
- Hardhat

### Installation

```bash
# Install dependencies
pnpm install

# Install Python dependencies for oracle
pip install -r requirements.txt
```

### Environment Setup

Create a `.env` file:

```bash
# Network RPC URLs
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
MAINNET_RPC_URL=https://mainnet.infura.io/v3/YOUR_KEY

# Private key for deployment (without 0x prefix)
PRIVATE_KEY=your_private_key_here

# Contract addresses (set after deployment)
ORACLE_ADDRESS=0x...
VALIDATION_POOL_ADDRESS=0x...
AUTHOR_POOL_ADDRESS=0x...
TREASURY_ADDRESS=0x...

# Oracle private key (for signing epochs)
ORACLE_PRIVATE_KEY=your_oracle_private_key_here

# IPFS/Arweave
BASE_URI=https://ipfs.io/ipfs/
```

### Compile Contracts

```bash
pnpm run compile
```

### Deploy to Testnet

```bash
# Deploy to Sepolia testnet
pnpm run deploy:testnet
```

### Update Epoch

```bash
# Create epoch_0.json with baseline data
python3 oracle/sign_epoch.py \
  --token-id 0x... \
  --epoch-number 0 \
  --Ft 0.01 \
  --Un 1.0 \
  --TVt 0.2 \
  --tau 0.6 \
  --csv-path data/mathlete_lifecycle_simulation.csv \
  --png-path media/mathlete_lifecycle_simulation.png \
  --contract-address 0x... \
  --chain-id 11155111 \
  --output oracle/epoch_0.json

# Update epoch on-chain
EPOCH_FILE=oracle/epoch_0.json pnpm run update-epoch
```

## Launch Checklist

### Phase 0: Freeze v0.1 Artifacts

- [x] Export and freeze core artifacts (CSV, PNG, Python scripts)
- [x] Compute file hashes (SHA256)
- [x] Create manifest.json with file → hash mapping
- [ ] Pin artifacts to IPFS/Arweave
- [ ] Update manifest.json with IPFS CID / Arweave TX

### Phase 1: Contract Deployment

- [ ] Deploy MathleteClaims contract to testnet
- [ ] Initialize MLT-001 token (tokenId = keccak256("MLT-001"))
- [ ] Set base price and supply cap
- [ ] Configure tier pricing (Tier 1: 48h allowlist, Tier 2: 48h public)
- [ ] Set revenue splits (30% validation pool, 40% author, 30% treasury)

### Phase 2: Epoch Management

- [ ] Create epoch_0.json with baseline data
- [ ] Sign epoch_0.json with oracle key
- [ ] Call updateEpoch() to set initial epoch
- [ ] Verify epoch data on-chain

### Phase 3: Metalabel Drop

- [ ] Create Metalabel drop configuration
- [ ] Upload cover art and metadata
- [ ] Set drop price ($25–$99 for whitepaper NFT)
- [ ] Configure allowlist for Tier 1 mint

### Phase 4: Token Sale

- [ ] Enable Tier 1 mint (48h allowlist window)
- [ ] Enable Tier 2 mint (48h public window)
- [ ] Monitor mint activity and revenue distribution
- [ ] Announce validator bounties

### Phase 5: Ongoing Operations

- [ ] Weekly epoch updates (signed oracle data)
- [ ] Community calls and updates
- [ ] Validator leaderboard
- [ ] Bounty payouts from validation pool

## Validator Bounties

Validator bounties incentivize replication and verification of research claims:

1. **Replication Tasks**: Reproduce simulation results under altered seeds/parameters
2. **Sensitivity Analysis**: Stress-test model parameters and report failures
3. **Documentation**: Submit PRs with reproducible notebooks
4. **Attestation**: Winners attested on-chain with validator badges

Bounties are paid in ETH/USDC from the Validation Pool, funded by mint revenue.

## Mathematical Model

The Mathlete Chain uses the Temporal Compounding Model from the Proximity to the Future Fund:

### Core Equations

**Foresight Efficiency:**
\[
F_t = \frac{V_t}{T_t \cdot C_t}
\]

**Recursive Compounding:**
\[
F_{t+1} = F_t(1 + \lambda(\alpha_t + \beta_t - \gamma_t))
\]

**Trust-Leverage:**
\[
L_t = L_0(1 + k(\tau_t - \tau_{eq}))
\]

**Compounded Understanding:**
\[
U_n = U_0 \prod_{i=0}^{n} (1 + F_i \cdot L_i)
\]

**Time Violence:**
\[
TV_t = \gamma_t \cdot T_t \cdot (1 - \tau_t)
\]

See `whitepaper/appendix-mathematical-foundations.md` for detailed derivations.

## Running Simulations

```bash
# Run MLT lifecycle simulation
cd data
python3 mathlete_lifecycle_simulation.py

# This generates:
# - mathlete_lifecycle_simulation.csv
# - mathlete_lifecycle_simulation.png
```

## Testing

```bash
# Run tests
pnpm test

# Run with coverage
pnpm test --coverage
```

## Documentation

- [Whitepaper](whitepaper/mathlete-chain-genesis.md) - Full technical specification
- [Mathematical Foundations](whitepaper/appendix-mathematical-foundations.md) - Detailed equations
- [$PROX Tokenomics](whitepaper/appendix-prox-tokenomics.md) - Token economic model

## License

MIT

## Author

**Leo Guinan**  
Idea Nexus Ventures / MetaSPN

---

**Status**: Draft 0.1 — In Development

For questions or contributions, please open an issue or submit a PR.
