import { ethers } from "hardhat";
import * as fs from "fs";
import * as path from "path";

interface EpochData {
  tokenId: string;
  number: number;
  Ft: number;
  Un: number;
  TVt: number;
  tau: number;
  csvHash: string;
  pngHash: string;
  timestamp?: number;
}

async function main() {
  const [signer] = await ethers.getSigners();
  
  console.log("Updating epoch with account:", signer.address);
  
  // Load epoch data from file
  const epochFile = process.env.EPOCH_FILE || path.join(__dirname, "../oracle/epoch_0.json");
  
  if (!fs.existsSync(epochFile)) {
    console.error("❌ Epoch file not found:", epochFile);
    console.log("📝 Create epoch_0.json with the following structure:");
    console.log(JSON.stringify({
      tokenId: "0x...",
      number: 0,
      Ft: 0.01,
      Un: 1.0,
      TVt: 0.2,
      tau: 0.6,
      csvHash: "0x...",
      pngHash: "0x...",
    }, null, 2));
    process.exit(1);
  }
  
  const epochData: EpochData = JSON.parse(fs.readFileSync(epochFile, "utf-8"));
  
  console.log("\n📊 Epoch Data:");
  console.log("  Token ID:", epochData.tokenId);
  console.log("  Epoch Number:", epochData.number);
  console.log("  F_t:", epochData.Ft);
  console.log("  U_n:", epochData.Un);
  console.log("  TV_t:", epochData.TVt);
  console.log("  τ:", epochData.tau);
  console.log("  CSV Hash:", epochData.csvHash);
  console.log("  PNG Hash:", epochData.pngHash);
  
  // Load contract
  const network = await ethers.provider.getNetwork();
  const networkName = network.name || `chain-${network.chainId}`;
  const deploymentFile = path.join(__dirname, "../deployments", `${networkName}.json`);
  if (!fs.existsSync(deploymentFile)) {
    console.error("❌ Deployment file not found:", deploymentFile);
    console.log("   Run deploy.ts first!");
    process.exit(1);
  }
  
  const deployment = JSON.parse(fs.readFileSync(deploymentFile, "utf-8"));
  const contractAddress = deployment.contractAddress;
  
  console.log("\n Contract Address:", contractAddress);
  
  const MathleteClaims = await ethers.getContractFactory("MathleteClaims");
  const contract = MathleteClaims.attach(contractAddress) as any;
  
  // Scale values by 1e6 for on-chain storage
  const scale = 1_000_000n;
  const FtScaled = BigInt(Math.floor(epochData.Ft * Number(scale)));
  const UnScaled = BigInt(Math.floor(epochData.Un * Number(scale)));
  const TVtScaled = BigInt(Math.floor(epochData.TVt * Number(scale)));
  const tauScaled = BigInt(Math.floor(epochData.tau * Number(scale)));
  
  // Convert hashes to bytes32
  const csvHash = epochData.csvHash.startsWith("0x") 
    ? epochData.csvHash 
    : "0x" + epochData.csvHash;
  const pngHash = epochData.pngHash.startsWith("0x") 
    ? epochData.pngHash 
    : "0x" + epochData.pngHash;
  
  // Prepare epoch struct
  const epoch = {
    number: epochData.number,
    Ft: FtScaled,
    Un: UnScaled,
    TVt: TVtScaled,
    tau: tauScaled,
    csvHash: csvHash,
    pngHash: pngHash,
    timestamp: epochData.timestamp || Math.floor(Date.now() / 1000),
  };
  
  // For now, use empty signature (in production, verify EIP-712 signature)
  const signature = "0x";
  
  console.log("\n🔄 Updating epoch on-chain...");
  console.log("  Scaled values:");
  console.log("    F_t:", FtScaled.toString());
  console.log("    U_n:", UnScaled.toString());
  console.log("    TV_t:", TVtScaled.toString());
  console.log("    τ:", tauScaled.toString());
  
  // Update epoch
  const tx = await contract.updateEpoch(
    epochData.tokenId,
    epoch,
    signature
  );
  
  console.log("  Transaction hash:", tx.hash);
  console.log("  Waiting for confirmation...");
  
  await tx.wait();
  
  console.log("\n✅ Epoch updated successfully!");
  
  // Verify epoch data
  const onChainEpoch = await contract.epochOf(epochData.tokenId);
  console.log("\n📊 On-chain epoch data:");
  console.log("  Number:", onChainEpoch.number.toString());
  console.log("  F_t:", (Number(onChainEpoch.Ft) / Number(scale)).toFixed(6));
  console.log("  U_n:", (Number(onChainEpoch.Un) / Number(scale)).toFixed(6));
  console.log("  TV_t:", (Number(onChainEpoch.TVt) / Number(scale)).toFixed(6));
  console.log("  τ:", (Number(onChainEpoch.tau) / Number(scale)).toFixed(6));
  console.log("  CSV Hash:", onChainEpoch.csvHash);
  console.log("  PNG Hash:", onChainEpoch.pngHash);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
