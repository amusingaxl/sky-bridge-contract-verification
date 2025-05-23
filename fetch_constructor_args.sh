#!/bin/bash

# Load environment variables
source .env

# Define API endpoints
ETHERSCAN_API="https://api.etherscan.io/api"
OPSCAN_API="https://api-optimistic.etherscan.io/api"
UNISCAN_API="https://api.uniscan.org/api"

# Function to fetch constructor arguments using block explorer APIs
fetch_args() {
  local chain=$1
  local address=$2
  local name=$3
  local api_url=$4
  local api_key=$5
  
  echo "Fetching constructor args for $name at $address on $chain"
  
  # Use the appropriate API to get contract creation info
  if [[ "$chain" == "mainnet" ]]; then
    # For Ethereum mainnet
    RESPONSE=$(curl -s "${api_url}?module=contract&action=getcontractcreation&contractaddresses=${address}&apikey=${api_key}")
    TX_HASH=$(echo $RESPONSE | jq -r '.result[0].txHash')
    
    if [[ -n "$TX_HASH" && "$TX_HASH" != "null" ]]; then
      # Get transaction input data
      TX_DATA=$(curl -s "${api_url}?module=proxy&action=eth_getTransactionByHash&txhash=${TX_HASH}&apikey=${api_key}")
      INPUT_DATA=$(echo $TX_DATA | jq -r '.result.input')
      
      # For proxy contracts, extract constructor args
      if [[ "$name" == *"ERC1967Proxy"* ]]; then
        echo "This is a proxy contract. Extracting constructor arguments..."
        # The last part of the input data contains constructor args
        # The format varies, but typically we need to look for the implementation address and data
        echo "Transaction data: $INPUT_DATA"
        echo "-----------------------------------"
      else
        # For regular contracts
        echo "Transaction data: $INPUT_DATA"
        echo "-----------------------------------"
      fi
    else
      echo "Could not find creation transaction"
      echo "-----------------------------------"
    fi
  else
    # For L2 chains (Optimism, Unichain)
    echo "Fetching data from $chain explorer..."
    RESPONSE=$(curl -s "${api_url}?module=contract&action=getcontractcreation&contractaddresses=${address}&apikey=${api_key}")
    echo "API Response: $RESPONSE"
    echo "-----------------------------------"
  fi
}

# Mainnet contracts
echo "=== MAINNET CONTRACTS ==="
fetch_args "mainnet" "0x1196F688C585D3E5C895Ef8954FFB0dCDAfc566A" "Escrow" "$ETHERSCAN_API" "$ETHERSCAN_KEY"
fetch_args "mainnet" "0xDF0535a4C96c9Cd8921d8FeC92A7680b281681d2" "ERC1967Proxy" "$ETHERSCAN_API" "$ETHERSCAN_KEY"
fetch_args "mainnet" "0x8A925ccFd5F7f46332E2D719A916f8b4a643599F" "L1TokenBridge" "$ETHERSCAN_API" "$ETHERSCAN_KEY"
fetch_args "mainnet" "0xb383070Cf9F4f01C3a2cfD0ef6da4BC057b429b7" "L1GovernanceRelay" "$ETHERSCAN_API" "$ETHERSCAN_KEY"
fetch_args "mainnet" "0x3d25B7d486caE1810374d37A48BCf0963c9B8057" "ERC1967Proxy" "$ETHERSCAN_API" "$ETHERSCAN_KEY"
fetch_args "mainnet" "0xA50adBad34c1e9786979bD44220F8fd46e43A6B0" "L1TokenBridge" "$ETHERSCAN_API" "$ETHERSCAN_KEY"

# Unichain contracts
echo "=== UNICHAIN CONTRACTS ==="
fetch_args "unichain" "0xa13152006D0216Fe4627a0D3B006087A6a55D752" "ERC1967Proxy" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0xd78292C12707CF28E8EB7bf06fA774D1044C2dF5" "L2TokenBridge" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0x32760698c87834c02ED9AFF2d4FC3e16c029B936" "L2TokenBridgeSpell" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0x3510a7F16F549EcD0Ef018DE0B3c2ad7c742990f" "L2GovernanceRelay" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0x7E10036Acc4B56d4dFCa3b77810356CE52313F9C" "ERC1967Proxy" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0x8fb6EF2dA06a6957fC84C2C55bb195837fB7DBa9" "Usds" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0xA06b10Db9F390990364A3984C04FaDf1c13691b5" "ERC1967Proxy" "$UNISCAN_API" "$UNISCAN_KEY"
fetch_args "unichain" "0x15c2A564b987470FAFCaB0B036029532bd168E10" "SUsds" "$UNISCAN_API" "$UNISCAN_KEY"

# Optimism contracts
echo "=== OPTIMISM CONTRACTS ==="
fetch_args "optimism" "0x8F41DBF6b8498561Ce1d73AF16CD9C0d8eE20ba6" "ERC1967Proxy" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0xc2702C859016db756149716cc4d2B7D7A436CF04" "L2TokenBridge" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0x99892216eD34e8FD924A1dBC758ceE61a9109409" "L2TokenBridgeSpell" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0x4F13a96EC5C4Cf34e442b46Bbd98a0791F20edC3" "ERC1967Proxy" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0x2A3541003B34f34833a82F194e4dC69a7a39B057" "Usds" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0xb5B2dc7fd34C249F4be7fB1fCea07950784229e0" "ERC1967Proxy" "$OPSCAN_API" "$OPSCAN_KEY"
fetch_args "optimism" "0x6f0888DDA6a5E35451D5bE0fABb20171715788B3" "SUsds" "$OPSCAN_API" "$OPSCAN_KEY"
