# Metalabel Drop Configuration

This directory contains configuration for the Metalabel whitepaper drop.

## Drop Details

**Title**: Mathlete Chain Genesis — MLT-001

**Tagline**: Trade the curve of understanding.

**What you get**: A collectible research whitepaper + allowlist to mint the first Mathlete Token (MLT-001). Proceeds seed validator bounties to test and improve the claim.

**Why it matters**: This token tracks a live, verifiable metric of epistemic yield (U_n) and coordination drag (TV_t) from our temporal compounding model. As replication increases trust, the token becomes a durable record of that understanding.

**Roadmap**: Weekly signed updates, public validator bounties, and open forks for MLT-00x series.

## Price

- **Phase A (Whitepaper NFT)**: $25–$99 fixed-price edition
- **Phase B (MLT-001 Mint)**:
  - Tier 1 (first 48h): Fixed price P0 for allowlisted whitepaper holders
  - Tier 2 (next 48h): P1 = P0 × (1 + κ·U_n_delta) where U_n_delta = (current U_n − baseline)
  - Public: P2 = P1 (or small premium)

## Revenue Distribution

- 30% to Validation Pool (escrowed for bounties)
- 40% to Author/Pod
- 30% to Community Treasury (future grants / index token)

## Assets

- Cover art: `cover.png`
- Whitepaper: `../whitepaper/mathlete-chain-genesis.md`
- Metadata: `metadata.json`

## Setup

1. Upload cover art to IPFS
2. Convert whitepaper to PDF/HTML
3. Create metadata JSON with IPFS hashes
4. Configure drop on Metalabel platform
5. Set allowlist for Tier 1 mint
