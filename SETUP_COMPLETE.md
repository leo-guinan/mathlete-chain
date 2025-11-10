# Mathlete Chain Repo Setup Complete ✅

## Repository Structure

```
mathlete-chain/
├── contracts/
│   └── MathleteClaims.sol          # ERC-1155 contract for research claims
├── scripts/
│   ├── deploy.ts                    # Contract deployment script
│   └── updateEpoch.ts               # Epoch update script
├── oracle/
│   ├── sign_epoch.py                # EIP-712 epoch signing script
│   ├── epoch_0.example.json         # Example epoch data
│   └── keys/                        # Oracle keys (gitignored)
├── whitepaper/
│   ├── mathlete-chain-genesis.md    # Main whitepaper
│   ├── appendix-mathematical-foundations.md
│   └── appendix-prox-tokenomics.md
├── data/
│   ├── manifest.json                # File manifest with SHA256 hashes
│   ├── mathlete_lifecycle_simulation.csv
│   ├── mathlete_lifecycle_simulation.py
│   └── prove_model.py
├── media/
│   └── mathlete_lifecycle_simulation.png
├── apps/
│   └── metalabel/
│       └── README.md                # Metalabel drop configuration
├── package.json                     # Node.js dependencies
├── hardhat.config.ts               # Hardhat configuration
├── tsconfig.json                   # TypeScript configuration
├── requirements.txt                # Python dependencies
├── README.md                       # Main documentation
├── LAUNCH_CHECKLIST.md             # Launch checklist
└── .gitignore                      # Git ignore rules
```

## Key Features Implemented

### 1. Smart Contract (MathleteClaims.sol)

- ✅ ERC-1155 token standard for research claims
- ✅ Epoch-based updates with signed oracle data
- ✅ Tiered pricing (Tier 1: allowlist, Tier 2: public)
- ✅ Revenue splits (validation pool, author, treasury)
- ✅ Supply caps and minting controls
- ✅ Pausable contract for emergency stops
- ✅ EIP-712 domain separator for oracle signatures

### 2. Deployment Scripts

- ✅ `deploy.ts`: Deploys contract and initializes MLT-001 token
- ✅ `updateEpoch.ts`: Updates epoch data on-chain
- ✅ Network-aware deployment (Sepolia, Mainnet, Localhost)
- ✅ Deployment info saved to `deployments/` directory

### 3. Oracle Scripts

- ✅ `sign_epoch.py`: Creates and signs epoch data with EIP-712
- ✅ File hash calculation (SHA256)
- ✅ Manifest.json integration
- ✅ Example epoch file

### 4. Documentation

- ✅ Comprehensive README with setup instructions
- ✅ Whitepaper with mathematical foundations
- ✅ Launch checklist with phase-by-phase tasks
- ✅ Metalabel drop configuration guide

### 5. Data Artifacts

- ✅ Manifest.json with file hashes
- ✅ Simulation CSV and PNG
- ✅ Python simulation scripts
- ✅ All artifacts frozen at v0.1

## Next Steps

1. **Install Dependencies**:
   ```bash
   pnpm install
   pip install -r requirements.txt
   ```

2. **Set Up Environment**:
   ```bash
   cp .env.example .env
   # Edit .env with your RPC URLs and private keys
   ```

3. **Compile Contracts**:
   ```bash
   pnpm run compile
   ```

4. **Deploy to Testnet**:
   ```bash
   pnpm run deploy:testnet
   ```

5. **Create Initial Epoch**:
   ```bash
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
     --chain-id 11155111
   ```

6. **Update Epoch on-Chain**:
   ```bash
   EPOCH_FILE=oracle/epoch_0.json pnpm run update-epoch
   ```

## File Hashes (v0.1)

- `mathlete_lifecycle_simulation.csv`: `sha256:b2ff7d62783db5fc2415c56511a4d032c4f22b00605243ca8c8c43b32f5887e2`
- `mathlete_lifecycle_simulation.png`: `sha256:ff70431fc7fee2e489f436c1b31d7186c5c1f3f3b7f2b26b73c5891973872fad`
- `mathlete_lifecycle_simulation.py`: `sha256:f09808f401063f6413dc08a9cd682c3e99ed588adb621e6abd300600d27b0b42`
- `prove_model.py`: `sha256:e9040ce96ffbf56a8e04e86df0d309e15450fc9c92821e312d2f11977629aa94`

## Token ID

MLT-001 token ID: `keccak256("MLT-001")`

Calculate in JavaScript:
```typescript
import { ethers } from "ethers";
const tokenId = ethers.keccak256(ethers.toUtf8Bytes("MLT-001"));
```

## Configuration

### Contract Parameters

- **Base Price**: 0.01 ETH (configurable)
- **Supply Cap**: 1000 tokens (configurable)
- **Tier 1 Price**: 0.008 ETH (48h allowlist)
- **Tier 2 Price**: 0.01 ETH (48h public)
- **Revenue Splits**:
  - 30% Validation Pool
  - 40% Author/Pod
  - 30% Treasury

### Epoch Parameters

- **F_t (Foresight Efficiency)**: 0.01 (baseline)
- **U_n (Compounded Understanding)**: 1.0 (baseline)
- **TV_t (Time Violence)**: 0.2 (baseline)
- **τ (Trust Level)**: 0.6 (baseline)

## Security Notes

1. **Oracle Key**: Keep oracle private key secure. Use hardware wallet if possible.
2. **Private Keys**: Never commit private keys to git. Use `.env` file and `.gitignore`.
3. **Contract Verification**: Verify contract on Etherscan after deployment.
4. **Testing**: Thoroughly test on testnet before mainnet deployment.
5. **Access Control**: Verify all `onlyOwner` functions are properly secured.

## Support

For questions or issues, please refer to:
- [README.md](README.md) - Main documentation
- [LAUNCH_CHECKLIST.md](LAUNCH_CHECKLIST.md) - Launch checklist
- [whitepaper/mathlete-chain-genesis.md](whitepaper/mathlete-chain-genesis.md) - Technical specification

## Status

✅ Repository structure created
✅ Contracts implemented
✅ Scripts created
✅ Documentation written
✅ Data artifacts frozen
⏳ Ready for deployment and testing

---

**Setup completed on**: $(date)
**Version**: 0.1
**Status**: Ready for Phase 1 (Contract Deployment)
