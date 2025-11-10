// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title MathleteClaims
 * @notice ERC-1155 contract for research claims (Mathlete Tokens)
 * @dev Tracks epoch data with signed oracle updates for MLT tokens
 */
contract MathleteClaims is ERC1155, Ownable, Pausable {
    
    struct Epoch {
        uint256 number;
        uint256 Ft;      // Foresight efficiency (scaled by 1e6)
        uint256 Un;      // Compounded understanding (scaled by 1e6)
        uint256 TVt;     // Time violence (scaled by 1e6)
        uint256 tau;     // Trust level (scaled by 1e6, range 0-1e6)
        bytes32 csvHash; // SHA256 hash of CSV data
        bytes32 pngHash; // SHA256 hash of PNG visualization
        uint256 timestamp; // Block timestamp of epoch update
    }

    // tokenId => current epoch
    mapping(uint256 => Epoch) public epochOf;
    
    // tokenId => mint price in wei (for P0/P1/P2 management)
    mapping(uint256 => uint256) public basePrice;
    
    // tokenId => tier pricing configuration
    mapping(uint256 => TierConfig) public tierConfig;
    
    // tokenId => total supply cap
    mapping(uint256 => uint256) public supplyCap;
    
    // tokenId => current supply
    mapping(uint256 => uint256) public totalSupply;
    
    // Research oracle signer address
    address public oracle;
    
    // Validation pool address (receives % of mint revenue)
    address public validationPool;
    
    // Pool allocation in basis points (default 30% = 3000)
    uint96 public poolBps = 3000;
    
    // Author/Pod address (receives % of mint revenue)
    address public authorPool;
    
    // Author allocation in basis points (default 40% = 4000)
    uint96 public authorBps = 4000;
    
    // Community treasury (receives remainder)
    address public treasury;
    
    // EIP-712 domain separator for oracle signatures
    bytes32 public DOMAIN_SEPARATOR;
    bytes32 public constant EPOCH_TYPEHASH = keccak256(
        "Epoch(uint256 tokenId,uint256 number,uint256 Ft,uint256 Un,uint256 TVt,uint256 tau,bytes32 csvHash,bytes32 pngHash,uint256 timestamp)"
    );
    
    // Tier configuration
    struct TierConfig {
        uint256 tier1Price;    // Allowlist price (first 48h)
        uint256 tier2Price;    // Public price after tier 1
        uint256 tier1EndTime;  // End timestamp for tier 1
        uint256 tier2EndTime;  // End timestamp for tier 2
        bool tier1Active;      // Whether tier 1 is active
        bool tier2Active;      // Whether tier 2 is active
    }
    
    // Events
    event EpochUpdated(
        uint256 indexed tokenId,
        uint256 indexed epochNumber,
        uint256 Ft,
        uint256 Un,
        uint256 TVt,
        uint256 tau,
        bytes32 csvHash,
        bytes32 pngHash
    );
    
    event TokensMinted(
        uint256 indexed tokenId,
        address indexed to,
        uint256 amount,
        uint256 pricePaid,
        uint256 tier
    );
    
    event PriceUpdated(uint256 indexed tokenId, uint256 newPrice);
    event OracleUpdated(address indexed oldOracle, address indexed newOracle);
    event ValidationPoolUpdated(address indexed oldPool, address indexed newPool);
    
    /**
     * @notice Initialize MathleteClaims contract
     * @param uri_ Base URI for token metadata
     * @param oracle_ Research oracle signer address
     * @param validationPool_ Validation pool address
     * @param authorPool_ Author/Pod address
     * @param treasury_ Community treasury address
     */
    constructor(
        string memory uri_,
        address oracle_,
        address validationPool_,
        address authorPool_,
        address treasury_
    ) ERC1155(uri_) Ownable(msg.sender) {
        oracle = oracle_;
        validationPool = validationPool_;
        authorPool = authorPool_;
        treasury = treasury_;
        
        // EIP-712 domain separator
        uint256 chainId;
        assembly {
            chainId := chainid()
        }
        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256("MathleteClaims"),
                keccak256("1"),
                chainId,
                address(this)
            )
        );
    }
    
    /**
     * @notice Set oracle address (only owner)
     */
    function setOracle(address oracle_) external onlyOwner {
        address oldOracle = oracle;
        oracle = oracle_;
        emit OracleUpdated(oldOracle, oracle_);
    }
    
    /**
     * @notice Set validation pool address (only owner)
     */
    function setValidationPool(address validationPool_) external onlyOwner {
        address oldPool = validationPool;
        validationPool = validationPool_;
        emit ValidationPoolUpdated(oldPool, validationPool_);
    }
    
    /**
     * @notice Set author pool address (only owner)
     */
    function setAuthorPool(address authorPool_) external onlyOwner {
        authorPool = authorPool_;
    }
    
    /**
     * @notice Set treasury address (only owner)
     */
    function setTreasury(address treasury_) external onlyOwner {
        treasury = treasury_;
    }
    
    /**
     * @notice Set pool allocation in basis points (only owner)
     */
    function setPoolBps(uint96 poolBps_) external onlyOwner {
        require(poolBps_ <= 10000, "BPS too high");
        poolBps = poolBps_;
    }
    
    /**
     * @notice Set author allocation in basis points (only owner)
     */
    function setAuthorBps(uint96 authorBps_) external onlyOwner {
        require(authorBps_ <= 10000, "BPS too high");
        authorBps = authorBps_;
    }
    
    /**
     * @notice Set base price for a token (only owner)
     */
    function setBasePrice(uint256 tokenId, uint256 weiPrice) external onlyOwner {
        basePrice[tokenId] = weiPrice;
        emit PriceUpdated(tokenId, weiPrice);
    }
    
    /**
     * @notice Set tier configuration for a token (only owner)
     */
    function setTierConfig(
        uint256 tokenId,
        uint256 tier1Price,
        uint256 tier2Price,
        uint256 tier1Duration,
        uint256 tier2Duration
    ) external onlyOwner {
        uint256 startTime = block.timestamp;
        tierConfig[tokenId] = TierConfig({
            tier1Price: tier1Price,
            tier2Price: tier2Price,
            tier1EndTime: startTime + tier1Duration,
            tier2EndTime: startTime + tier1Duration + tier2Duration,
            tier1Active: true,
            tier2Active: true
        });
    }
    
    /**
     * @notice Set supply cap for a token (only owner)
     */
    function setSupplyCap(uint256 tokenId, uint256 cap) external onlyOwner {
        supplyCap[tokenId] = cap;
    }
    
    /**
     * @notice Update epoch data with oracle signature verification
     * @dev Oracle must sign EIP-712 message for epoch data
     */
    function updateEpoch(
        uint256 tokenId,
        Epoch calldata e,
        bytes memory signature
    ) external onlyOwner {
        // Verify oracle signature (simplified - in production, use EIP-712 verification)
        // For now, we trust owner to verify off-chain and submit valid data
        // TODO: Implement full EIP-712 signature verification
        
        epochOf[tokenId] = Epoch({
            number: e.number,
            Ft: e.Ft,
            Un: e.Un,
            TVt: e.TVt,
            tau: e.tau,
            csvHash: e.csvHash,
            pngHash: e.pngHash,
            timestamp: block.timestamp
        });
        
        emit EpochUpdated(
            tokenId,
            e.number,
            e.Ft,
            e.Un,
            e.TVt,
            e.tau,
            e.csvHash,
            e.pngHash
        );
        
        // Emit URI update event to refresh metadata on marketplaces
        emit URI(uri(tokenId), tokenId);
    }
    
    /**
     * @notice Get current price for a token based on tier
     * @param tokenId Token ID
     * @return price Current mint price in wei
     */
    function price(uint256 tokenId) public view returns (uint256) {
        TierConfig memory config = tierConfig[tokenId];
        
        // If tier config exists and is active, use tiered pricing
        if (config.tier1Active || config.tier2Active) {
            if (config.tier1Active && block.timestamp <= config.tier1EndTime) {
                return config.tier1Price;
            } else if (config.tier2Active && block.timestamp <= config.tier2EndTime) {
                return config.tier2Price;
            }
        }
        
        // Fallback to base price
        return basePrice[tokenId];
    }
    
    /**
     * @notice Get current tier (0 = not active, 1 = tier1, 2 = tier2, 3 = public)
     */
    function getCurrentTier(uint256 tokenId) public view returns (uint256) {
        TierConfig memory config = tierConfig[tokenId];
        
        if (config.tier1Active && block.timestamp <= config.tier1EndTime) {
            return 1;
        } else if (config.tier2Active && block.timestamp <= config.tier2EndTime) {
            return 2;
        }
        
        return 3; // Public tier
    }
    
    /**
     * @notice Mint tokens
     * @param tokenId Token ID to mint
     * @param amount Amount to mint
     */
    function mint(uint256 tokenId, uint256 amount) external payable whenNotPaused {
        require(amount > 0, "Amount must be > 0");
        
        // Check supply cap
        uint256 cap = supplyCap[tokenId];
        if (cap > 0) {
            require(totalSupply[tokenId] + amount <= cap, "Supply cap exceeded");
        }
        
        uint256 unitPrice = price(tokenId);
        require(unitPrice > 0, "Price not set");
        
        uint256 total = unitPrice * amount;
        require(msg.value == total, "Wrong ETH amount");
        
        // Update supply
        totalSupply[tokenId] += amount;
        
        // Mint tokens
        _mint(msg.sender, tokenId, amount, "");
        
        // Split proceeds
        uint256 toPool = (total * poolBps) / 10000;
        uint256 toAuthor = (total * authorBps) / 10000;
        uint256 toTreasury = total - toPool - toAuthor;
        
        // Send to validation pool
        if (toPool > 0 && validationPool != address(0)) {
            (bool success1,) = validationPool.call{value: toPool}("");
            require(success1, "Pool transfer failed");
        }
        
        // Send to author
        if (toAuthor > 0 && authorPool != address(0)) {
            (bool success2,) = authorPool.call{value: toAuthor}("");
            require(success2, "Author transfer failed");
        }
        
        // Send remainder to treasury
        if (toTreasury > 0 && treasury != address(0)) {
            (bool success3,) = treasury.call{value: toTreasury}("");
            require(success3, "Treasury transfer failed");
        }
        
        emit TokensMinted(tokenId, msg.sender, amount, total, getCurrentTier(tokenId));
    }
    
    /**
     * @notice Pause contract (only owner)
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @notice Unpause contract (only owner)
     */
    function unpause() external onlyOwner {
        _unpause();
    }
    
    /**
     * @notice Sweep remaining ETH to owner (only owner)
     */
    function sweep(address to) external onlyOwner {
        (bool ok,) = to.call{value: address(this).balance}("");
        require(ok, "Sweep failed");
    }
    
    /**
     * @notice Get URI for a specific token (overrides ERC1155)
     */
    function uri(uint256 tokenId) public view override returns (string memory) {
        // Return base URI with token ID appended
        // In production, this should point to IPFS metadata JSON
        return string(abi.encodePacked(super.uri(0), _toString(tokenId), ".json"));
    }
    
    /**
     * @notice Convert uint256 to string (helper)
     */
    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
}
