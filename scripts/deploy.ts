import { ethers } from "hardhat";
import * as fs from "fs";
import * as path from "path";

async function main() {
  const [deployer] = await ethers.getSigners();
  const network = await ethers.provider.getNetwork();
  
  console.log("Deploying MathleteClaims with account:", deployer.address);
  console.log("Account balance:", (await ethers.provider.getBalance(deployer.address)).toString());
  console.log("Network:", network.name, "Chain ID:", network.chainId.toString());
  
  // Configuration
  const baseURI = process.env.BASE_URI || "https://ipfs.io/ipfs/";
  const oracle = process.env.ORACLE_ADDRESS || deployer.address; // TODO: Set proper oracle
  const validationPool = process.env.VALIDATION_POOL_ADDRESS || deployer.address;
  const authorPool = process.env.AUTHOR_POOL_ADDRESS || deployer.address;
  const treasury = process.env.TREASURY_ADDRESS || deployer.address;
  
  console.log("\nConfiguration:");
  console.log("  Base URI:", baseURI);
  console.log("  Oracle:", oracle);
  console.log("  Validation Pool:", validationPool);
  console.log("  Author Pool:", authorPool);
  console.log("  Treasury:", treasury);
  
  // Deploy contract
  const MathleteClaims = await ethers.getContractFactory("MathleteClaims");
  const contract = await MathleteClaims.deploy(
    baseURI,
    oracle,
    validationPool,
    authorPool,
    treasury
  );
  
  await contract.waitForDeployment();
  const address = await contract.getAddress();
  
  console.log("\n✅ MathleteClaims deployed to:", address);
  
  // Save deployment info
  const networkName = network.name || `chain-${network.chainId}`;
  const deploymentInfo = {
    network: networkName,
    chainId: network.chainId.toString(),
    contractAddress: address,
    deployer: deployer.address,
    oracle,
    validationPool,
    authorPool,
    treasury,
    baseURI,
    deployedAt: new Date().toISOString(),
    blockNumber: await ethers.provider.getBlockNumber(),
  };
  
  const deploymentDir = path.join(__dirname, "../deployments");
  if (!fs.existsSync(deploymentDir)) {
    fs.mkdirSync(deploymentDir, { recursive: true });
  }
  
  const deploymentFile = path.join(deploymentDir, `${networkName}.json`);
  fs.writeFileSync(deploymentFile, JSON.stringify(deploymentInfo, null, 2));
  
  console.log("\n📝 Deployment info saved to:", deploymentFile);
  
  // Initialize MLT-001 token
  console.log("\n🔧 Initializing MLT-001 token...");
  
  // Calculate token ID: keccak256("MLT-001")
  const tokenId = ethers.keccak256(ethers.toUtf8Bytes("MLT-001"));
  console.log("  Token ID (MLT-001):", tokenId);
  
  // Set base price (e.g., 0.01 ETH = 10000000000000000 wei)
  const basePrice = ethers.parseEther("0.01");
  await contract.setBasePrice(tokenId, basePrice);
  console.log("  Base price set:", ethers.formatEther(basePrice), "ETH");
  
  // Set supply cap (e.g., 1000 tokens)
  const supplyCap = 1000n;
  await contract.setSupplyCap(tokenId, supplyCap);
  console.log("  Supply cap set:", supplyCap.toString());
  
  // Set tier configuration
  // Tier 1: 48 hours, allowlist price (e.g., 0.008 ETH)
  // Tier 2: Next 48 hours, public price (e.g., 0.01 ETH)
  const tier1Price = ethers.parseEther("0.008");
  const tier2Price = ethers.parseEther("0.01");
  const tier1Duration = 48 * 60 * 60; // 48 hours in seconds
  const tier2Duration = 48 * 60 * 60; // 48 hours in seconds
  
  await contract.setTierConfig(
    tokenId,
    tier1Price,
    tier2Price,
    tier1Duration,
    tier2Duration
  );
  console.log("  Tier 1 price:", ethers.formatEther(tier1Price), "ETH");
  console.log("  Tier 2 price:", ethers.formatEther(tier2Price), "ETH");
  
  console.log("\n✅ MLT-001 token initialized!");
  
  console.log("\n📋 Next steps:");
  console.log("  1. Update epoch_0.json with baseline data");
  console.log("  2. Sign epoch_0.json with oracle key");
  console.log("  3. Call updateEpoch() to set initial epoch");
  console.log("  4. Pin artifacts to IPFS/Arweave");
  console.log("  5. Update metadata URI");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
