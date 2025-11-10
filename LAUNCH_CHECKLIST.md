# Mathlete Chain Launch Checklist

## Phase 0: Freeze v0.1 Artifacts ✅

- [x] Export and freeze core artifacts (CSV, PNG, Python scripts)
- [x] Compute file hashes (SHA256)
- [x] Create manifest.json with file → hash mapping
- [ ] Pin artifacts to IPFS/Arweave
- [ ] Update manifest.json with IPFS CID / Arweave TX
- [ ] Compute manifest hash and update manifest.json

## Phase 1: Contract Deployment

- [ ] Set up .env file with RPC URLs and private keys
- [ ] Deploy MathleteClaims contract to testnet (Sepolia)
- [ ] Verify contract on Etherscan
- [ ] Initialize MLT-001 token (tokenId = keccak256("MLT-001"))
- [ ] Set base price (e.g., 0.01 ETH)
- [ ] Set supply cap (e.g., 1000 tokens)
- [ ] Configure tier pricing:
  - Tier 1: 48 hours, allowlist price (e.g., 0.008 ETH)
  - Tier 2: Next 48 hours, public price (e.g., 0.01 ETH)
- [ ] Set revenue splits:
  - 30% validation pool
  - 40% author/pod
  - 30% treasury
- [ ] Test contract functions on testnet

## Phase 2: Epoch Management

- [ ] Create epoch_0.json with baseline data from simulation
- [ ] Sign epoch_0.json with oracle key (EIP-712)
- [ ] Call updateEpoch() to set initial epoch on-chain
- [ ] Verify epoch data on-chain
- [ ] Test epoch update process

## Phase 3: IPFS/Arweave Pinning

- [ ] Upload CSV file to IPFS/Arweave
- [ ] Upload PNG visualization to IPFS/Arweave
- [ ] Upload Python scripts to IPFS/Arweave
- [ ] Upload manifest.json to IPFS/Arweave
- [ ] Update contract metadata URI to point to IPFS
- [ ] Verify metadata is accessible

## Phase 4: Metalabel Drop

- [ ] Create Metalabel drop configuration
- [ ] Upload cover art to IPFS
- [ ] Convert whitepaper to PDF/HTML
- [ ] Create metadata JSON with IPFS hashes
- [ ] Configure drop on Metalabel platform:
  - Title: "Mathlete Chain Genesis — MLT-001"
  - Tagline: "Trade the curve of understanding"
  - Price: $25–$99 for whitepaper NFT
  - Description: Whitepaper + allowlist access
- [ ] Set allowlist for Tier 1 mint
- [ ] Launch whitepaper drop

## Phase 5: Token Sale

- [ ] Announce whitepaper drop
- [ ] Collect allowlist from whitepaper holders
- [ ] Enable Tier 1 mint (48h allowlist window)
- [ ] Monitor mint activity
- [ ] Enable Tier 2 mint (48h public window)
- [ ] Monitor revenue distribution
- [ ] Verify funds are distributed correctly

## Phase 6: Validator Bounties

- [ ] Announce validator bounties
- [ ] Publish bounty tasks:
  - Replicate simulation under altered seeds/params
  - Stress-test sensitivity analysis
  - Submit PRs with reproducible notebooks
- [ ] Set up validator submission process
- [ ] Review validator submissions
- [ ] Pay bounties from validation pool
- [ ] Award validator badges (optional: soulbound ERC-1155)

## Phase 7: Ongoing Operations

- [ ] Set up weekly epoch update schedule
- [ ] Run simulation with updated parameters
- [ ] Sign and publish epoch updates
- [ ] Update on-chain epoch data
- [ ] Community calls and updates
- [ ] Maintain validator leaderboard
- [ ] Process bounty payouts
- [ ] Monitor token metrics (F_t, U_n, TV_t, τ)

## Phase 8: Documentation & Community

- [ ] Create comprehensive documentation
- [ ] Set up community channels (Discord, Telegram, etc.)
- [ ] Create validator guide
- [ ] Create bounty submission guide
- [ ] Create epoch update guide
- [ ] Publish blog posts and updates
- [ ] Engage with community

## Token ID Calculation

MLT-001 token ID: `keccak256("MLT-001")`

In Solidity:
```solidity
bytes32 tokenId = keccak256(bytes("MLT-001"));
```

In JavaScript/TypeScript:
```typescript
import { ethers } from "ethers";
const tokenId = ethers.keccak256(ethers.toUtf8Bytes("MLT-001"));
```

Expected token ID: `0x...` (calculate using the above)

## Key Addresses

- Contract Address: `0x...` (set after deployment)
- Oracle Address: `0x...` (research oracle signer)
- Validation Pool: `0x...` (receives 30% of mint revenue)
- Author Pool: `0x...` (receives 40% of mint revenue)
- Treasury: `0x...` (receives 30% of mint revenue)

## Important Notes

1. **Oracle Key Security**: Keep oracle private key secure. Consider using a hardware wallet or secure key management system.

2. **Revenue Splits**: Verify revenue splits are working correctly before mainnet deployment.

3. **Epoch Updates**: Ensure epoch updates are signed correctly and verified on-chain.

4. **IPFS Pinning**: Use a reliable IPFS pinning service (Pinata, Infura, etc.) to ensure data persistence.

5. **Testing**: Thoroughly test all contract functions on testnet before mainnet deployment.

6. **Documentation**: Keep documentation updated as the project evolves.

## Next Steps After Launch

1. Monitor token metrics and community feedback
2. Iterate on validator bounty program
3. Expand to additional research claims (MLT-002, MLT-003, etc.)
4. Develop cross-pod relativity features
5. Integrate with Proximity to the Future Fund
6. Build validator dashboard and tools
7. Create research claim submission process
8. Develop governance mechanisms
