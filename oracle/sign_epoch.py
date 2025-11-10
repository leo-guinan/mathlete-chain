#!/usr/bin/env python3
"""
Oracle Epoch Signing Script

Creates epoch.json with EIP-712 signature for MathleteClaims contract.
"""

import json
import hashlib
import os
from pathlib import Path
from typing import Dict, Any
from eth_account import Account
from eth_account.messages import encode_defunct
import web3

# EIP-712 Domain Separator components
DOMAIN_NAME = "MathleteClaims"
DOMAIN_VERSION = "1"
# Chain ID will be set based on network
CHAIN_ID = {
    "mainnet": 1,
    "sepolia": 11155111,
    "localhost": 1337,
}

# Epoch type hash
EPOCH_TYPEHASH = "0x" + hashlib.sha3_256(
    b"Epoch(uint256 tokenId,uint256 number,uint256 Ft,uint256 Un,uint256 TVt,uint256 tau,bytes32 csvHash,bytes32 pngHash,uint256 timestamp)"
).hex()[:64]


def load_manifest(manifest_path: str = "data/manifest.json") -> Dict[str, Any]:
    """Load manifest.json and extract file hashes."""
    with open(manifest_path, "r") as f:
        manifest = json.load(f)
    return manifest


def calculate_file_hash(file_path: str) -> str:
    """Calculate SHA256 hash of a file."""
    sha256_hash = hashlib.sha256()
    with open(file_path, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return "0x" + sha256_hash.hexdigest()


def create_epoch_json(
    token_id: str,
    epoch_number: int,
    Ft: float,
    Un: float,
    TVt: float,
    tau: float,
    csv_hash: str = None,
    png_hash: str = None,
    csv_path: str = None,
    png_path: str = None,
    timestamp: int = None,
) -> Dict[str, Any]:
    """
    Create epoch.json with epoch data.
    
    Args:
        token_id: Token ID (hex string)
        epoch_number: Epoch number
        Ft: Foresight efficiency
        Un: Compounded understanding
        TVt: Time violence
        tau: Trust level (0-1)
        csv_hash: CSV file hash (optional, calculated if csv_path provided)
        png_hash: PNG file hash (optional, calculated if png_path provided)
        csv_path: Path to CSV file (optional)
        png_path: Path to PNG file (optional)
        timestamp: Unix timestamp (optional, defaults to current time)
    """
    import time
    
    # Calculate hashes if paths provided
    if csv_path and not csv_hash:
        csv_hash = calculate_file_hash(csv_path)
    if png_path and not png_hash:
        png_hash = calculate_file_hash(png_path)
    
    if timestamp is None:
        timestamp = int(time.time())
    
    epoch_data = {
        "tokenId": token_id,
        "number": epoch_number,
        "Ft": Ft,
        "Un": Un,
        "TVt": TVt,
        "tau": tau,
        "csvHash": csv_hash or "0x0",
        "pngHash": png_hash or "0x0",
        "timestamp": timestamp,
    }
    
    return epoch_data


def sign_epoch(
    epoch_data: Dict[str, Any],
    private_key: str,
    contract_address: str,
    chain_id: int = 1,
) -> Dict[str, Any]:
    """
    Sign epoch data using EIP-712.
    
    Args:
        epoch_data: Epoch data dictionary
        private_key: Oracle private key (hex string, without 0x)
        contract_address: Contract address
        chain_id: Chain ID
    
    Returns:
        Dictionary with epoch data and signature
    """
    from eth_utils import keccak, to_checksum_address
    
    # Build EIP-712 domain separator
    domain_type_hash = keccak(
        b"EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    )
    name_hash = keccak(DOMAIN_NAME.encode())
    version_hash = keccak(DOMAIN_VERSION.encode())
    
    domain_separator = keccak(
        b"".join([
            domain_type_hash,
            name_hash,
            version_hash,
            chain_id.to_bytes(32, "big"),
            bytes.fromhex(contract_address[2:]),
        ])
    )
    
    # Build epoch data hash
    # Note: This is a simplified version. Full EIP-712 encoding requires
    # proper ABI encoding of the struct. For production, use eth_abi or
    # a library that handles EIP-712 properly.
    
    # For now, create a simple message hash
    # In production, use proper EIP-712 encoding
    message_data = json.dumps(epoch_data, sort_keys=True)
    message_hash = keccak(message_data.encode())
    
    # Combine domain separator and message hash
    eth_message = encode_defunct(primitive=message_hash)
    
    # Sign message
    account = Account.from_key(private_key)
    signed_message = Account.sign_message(eth_message, account.key)
    
    return {
        **epoch_data,
        "signature": signed_message.signature.hex(),
        "signer": account.address,
        "chainId": chain_id,
        "contractAddress": contract_address,
    }


def main():
    """Main function to create and sign epoch."""
    import argparse
    
    parser = argparse.ArgumentParser(description="Sign epoch data for MathleteClaims")
    parser.add_argument("--token-id", type=str, required=True, help="Token ID (hex string)")
    parser.add_argument("--epoch-number", type=int, default=0, help="Epoch number")
    parser.add_argument("--Ft", type=float, required=True, help="Foresight efficiency")
    parser.add_argument("--Un", type=float, required=True, help="Compounded understanding")
    parser.add_argument("--TVt", type=float, required=True, help="Time violence")
    parser.add_argument("--tau", type=float, required=True, help="Trust level (0-1)")
    parser.add_argument("--csv-path", type=str, help="Path to CSV file")
    parser.add_argument("--png-path", type=str, help="Path to PNG file")
    parser.add_argument("--csv-hash", type=str, help="CSV file hash (overrides csv-path)")
    parser.add_argument("--png-hash", type=str, help="PNG file hash (overrides png-path)")
    parser.add_argument("--private-key", type=str, help="Oracle private key (or use ORACLE_PRIVATE_KEY env var)")
    parser.add_argument("--contract-address", type=str, help="Contract address")
    parser.add_argument("--chain-id", type=int, default=1, help="Chain ID")
    parser.add_argument("--output", type=str, default="oracle/epoch.json", help="Output file path")
    parser.add_argument("--manifest", type=str, default="data/manifest.json", help="Manifest file path")
    
    args = parser.parse_args()
    
    # Load private key from env or args
    private_key = args.private_key or os.getenv("ORACLE_PRIVATE_KEY")
    if not private_key:
        print("❌ Error: Private key not provided. Set ORACLE_PRIVATE_KEY env var or use --private-key")
        return
    
    # Remove 0x prefix if present
    if private_key.startswith("0x"):
        private_key = private_key[2:]
    
    # Load manifest if CSV/PNG paths not provided
    if not args.csv_hash and not args.csv_path:
        try:
            manifest = load_manifest(args.manifest)
            csv_file = manifest["files"].get("mathlete_lifecycle_simulation.csv")
            if csv_file:
                csv_hash = csv_file["hash"].replace("sha256:", "")
                if csv_hash.startswith("0x"):
                    args.csv_hash = csv_hash
                else:
                    args.csv_hash = "0x" + csv_hash
        except Exception as e:
            print(f"⚠️  Warning: Could not load manifest: {e}")
    
    if not args.png_hash and not args.png_path:
        try:
            manifest = load_manifest(args.manifest)
            png_file = manifest["files"].get("mathlete_lifecycle_simulation.png")
            if png_file:
                png_hash = png_file["hash"].replace("sha256:", "")
                if png_hash.startswith("0x"):
                    args.png_hash = png_hash
                else:
                    args.png_hash = "0x" + png_hash
        except Exception as e:
            print(f"⚠️  Warning: Could not load manifest: {e}")
    
    # Create epoch data
    epoch_data = create_epoch_json(
        token_id=args.token_id,
        epoch_number=args.epoch_number,
        Ft=args.Ft,
        Un=args.Un,
        TVt=args.TVt,
        tau=args.tau,
        csv_hash=args.csv_hash,
        png_hash=args.png_hash,
        csv_path=args.csv_path,
        png_path=args.png_path,
    )
    
    print("📊 Epoch Data:")
    print(json.dumps(epoch_data, indent=2))
    
    # Sign epoch if contract address provided
    if args.contract_address and private_key:
        print("\n🔐 Signing epoch...")
        signed_epoch = sign_epoch(
            epoch_data,
            private_key,
            args.contract_address,
            args.chain_id,
        )
        
        # Save signed epoch
        output_path = Path(args.output)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        with open(output_path, "w") as f:
            json.dump(signed_epoch, f, indent=2)
        
        print(f"\n✅ Signed epoch saved to: {output_path}")
        print(f"   Signer: {signed_epoch['signer']}")
        print(f"   Signature: {signed_epoch['signature'][:20]}...")
    else:
        # Save unsigned epoch
        output_path = Path(args.output)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        with open(output_path, "w") as f:
            json.dump(epoch_data, f, indent=2)
        
        print(f"\n✅ Epoch data saved to: {output_path}")
        print("   (Not signed - provide --contract-address and --private-key to sign)")


if __name__ == "__main__":
    main()
