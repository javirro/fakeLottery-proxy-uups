# FakeLottery with UUPS Proxy Pattern

This project demonstrates how to deploy and upgrade smart contracts using the **UUPS (Universal Upgradeable Proxy Standard)** pattern with OpenZeppelin and Foundry.

## 📋 Overview

The UUPS pattern allows you to upgrade smart contract logic while preserving state and the contract address. This is essential for production DApps that need to fix bugs or add features after deployment.

### Key Components:
- **Implementation Contract**: Contains the business logic (`FakeLottery.sol`, `FakeLotteryV2.sol`)
- **Proxy Contract**: Delegates calls to the implementation and stores the state
- **Upgrade Scripts**: Automate deployment and upgrade processes

## 🏗️ Project Structure

```
├── src/
│   ├── FakeLottery.sol      # V1 Implementation
│   └── FakeLotteryV2.sol    # V2 Implementation (upgraded version)
├── script/
│   ├── deploy.s.sol         # Initial deployment script
│   └── upgradeUUPS.s.sol    # Upgrade script
├── broadcast/               # Deployment artifacts
├── lib/                     # Dependencies (OpenZeppelin, Forge)
└── README.md               # This file
```

## 🚀 Getting Started

### Prerequisites

1. **Foundry** - Install from [getfoundry.sh](https://getfoundry.sh/)
2. **Environment Variables**:
   ```bash
   export PRIVATE_KEY="your_private_key_here"
   ```
3. **RPC URL** - Get from providers like Alchemy, Infura, or dRPC

### Installation

```bash
git clone <your-repo>
cd proxies
forge install
```

## 📦 Deployment Process

### Step 1: Initial Deployment (V1)

Deploy the initial contract with UUPS proxy:

```bash
forge script script/deploy.s.sol --fork-url https://sepolia.drpc.org --broadcast --verify
```

**What happens:**
1. ✅ Compiles and deploys `FakeLottery.sol` (implementation)
2. ✅ Deploys UUPS proxy contract
3. ✅ Links proxy to implementation
4. ✅ Calls `initialize(45)` to set up initial state

**Result:** You get a proxy address that you'll use for all interactions.

### Step 2: Upgrade to V2

After making changes to create `FakeLotteryV2.sol`:

```bash
forge script script/upgradeUUPS.s.sol --fork-url https://sepolia.drpc.org --broadcast --verify
```

**What happens:**
1. ✅ Deploys new `FakeLotteryV2.sol` implementation
2. ✅ Updates proxy to point to V2
3. ✅ All state data remains intact
4. ✅ New functions become available

## 🔧 Contract Architecture



## ⚠️ UUPS Safety Rules

### ✅ Safe Practices:
1. **Append new variables** - Never insert between existing ones
2. **Keep function signatures** - Don't change existing function names/parameters
3. **Use initializer functions** - For new state variables in upgrades
4. **Test storage layout** - Use OpenZeppelin's validation tools
5. **Add upgrade annotations** - `@custom:oz-upgrades-from PreviousContract`

### ❌ Dangerous Practices:
1. **Changing variable order** - Breaks storage layout
2. **Removing variables** - Can corrupt state
3. **Changing inheritance** - May affect storage
4. **Using constructors** - Use `initialize()` instead

## 🧪 Testing Upgrades

### After Deployment:
```bash
# Check V1 is working
cast call $PROXY_ADDRESS "getAmountTicketsForUser(address)" $USER_ADDRESS --rpc-url $RPC_URL

# After upgrade to V2
cast call $PROXY_ADDRESS "getVersion()" --rpc-url $RPC_URL  # Should return 2
cast call $PROXY_ADDRESS "initializeV2()" --rpc-url $RPC_URL  # Initialize V2
cast call $PROXY_ADDRESS "getLotteryStats()" --rpc-url $RPC_URL  # Test new function
```

### Interaction Examples:
```bash
# V2 specific functions
cast send $PROXY_ADDRESS "setTicketPrice(uint256)" 100 --private-key $PRIVATE_KEY --rpc-url $RPC_URL
cast send $PROXY_ADDRESS "toggleLotteryStatus()" --private-key $PRIVATE_KEY --rpc-url $RPC_URL
cast call $PROXY_ADDRESS "isLotteryActive()" --rpc-url $RPC_URL
```

## 📊 Deployment Artifacts

Check the `broadcast/` folder for deployment information:
- **Transaction hashes**
- **Contract addresses**
- **Gas usage**
- **Verification status**

## 🔗 Useful Commands

```bash
# Compile contracts
forge build

# Run tests
forge test

# Check storage layout
forge inspect FakeLottery storage-layout
forge inspect FakeLotteryV2 storage-layout

# Verify contracts
forge verify-contract $CONTRACT_ADDRESS src/FakeLottery.sol:FakeLottery --etherscan-api-key $ETHERSCAN_API_KEY

# Get proxy admin
cast call $PROXY_ADDRESS "owner()" --rpc-url $RPC_URL
```

## 📚 Resources

- [OpenZeppelin Upgrades](https://docs.openzeppelin.com/upgrades-plugins/1.x/)
- [UUPS Pattern](https://eips.ethereum.org/EIPS/eip-1822)
- [Foundry Documentation](https://book.getfoundry.sh/)
- [Storage Layout Best Practices](https://docs.openzeppelin.com/upgrades-plugins/1.x/writing-upgradeable)


## ⚖️ License

GPL-3.0 License