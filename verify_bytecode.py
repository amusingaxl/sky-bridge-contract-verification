#!/usr/bin/env python3

import json
import os
import subprocess
import sys
import argparse
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# Get API keys from environment variables
ETHERSCAN_KEY = os.getenv("ETHERSCAN_KEY")
UNISCAN_KEY = os.getenv("UNISCAN_KEY")
OPSCAN_KEY = os.getenv("OPSCAN_KEY")

# Get RPC URLs from environment variables
MAINNET_RPC_URL = os.getenv("MAINNET_RPC_URL")
OPTIMISM_RPC_URL = os.getenv("OPTIMISM_RPC_URL")
UNICHAIN_RPC_URL = os.getenv("UNICHAIN_RPC_URL")

# Chain configuration
CHAIN_CONFIG = {
    "mainnet": {
        "chain": "mainnet",
        "api_key": ETHERSCAN_KEY,
        "verifier_url": "https://api.etherscan.io/api",
        "rpc_url": MAINNET_RPC_URL
    },
    "unichain": {
        "chain": "unichain",
        "api_key": UNISCAN_KEY,
        "verifier_url": "https://uniscan.linkswap.app/api",
        "rpc_url": UNICHAIN_RPC_URL
    },
    "optimism": {
        "chain": "optimism",
        "api_key": OPSCAN_KEY,
        "verifier_url": "https://api-optimistic.etherscan.io/api",
        "rpc_url": OPTIMISM_RPC_URL
    }
}

# Colors for terminal output
COLORS = {
    "GREEN": "\033[92m",
    "RED": "\033[91m",
    "YELLOW": "\033[93m",
    "RESET": "\033[0m",
    "BOLD": "\033[1m"
}



def load_contract_info(file_path):
    """Load contract information from the specified JSON file."""
    try:
        with open(file_path, "r") as f:
            return json.load(f)
    except FileNotFoundError:
        print(f"{COLORS['RED']}Error: {file_path} not found{COLORS['RESET']}")
        sys.exit(1)
    except json.JSONDecodeError:
        print(f"{COLORS['RED']}Error: {file_path} is not valid JSON{COLORS['RESET']}")
        sys.exit(1)



def verify_bytecode(chain, address, contract_path, constructor_args):
    """Verify bytecode using forge verify-bytecode."""
    chain_config = CHAIN_CONFIG.get(chain)
    if not chain_config:
        print(f"{COLORS['YELLOW']}Warning: Unknown chain {chain}, skipping verification{COLORS['RESET']}")
        return False

    # Build the forge command
    cmd = [
        "forge", "verify-bytecode",
        address,
        contract_path,
        "--rpc-url", chain_config["rpc_url"],
        "--etherscan-api-key", chain_config["api_key"]
    ]

    # Add constructor arguments if present
    if constructor_args:
        cmd.append("--constructor-args")
        cmd.extend(constructor_args)

    print(f"\n{COLORS['BOLD']}Verifying {address} on {chain}...{COLORS['RESET']}")
    print(f"Contract: {contract_path}")
    print(f"RPC URL: {chain_config.get('rpc_url', 'Not specified')}")
    print(f"Constructor Args: {constructor_args if constructor_args else 'None'}")

    try:
        # Run the forge command
        result = subprocess.run(cmd, capture_output=True, text=True)

        # Check if verification was successful
        if result.returncode == 0 and "matched with status full" in result.stdout:
            print(f"{COLORS['GREEN']}\u2713 Bytecode verified successfully!{COLORS['RESET']}")
            return True
        elif result.returncode == 0 and "matched with status partial" in result.stdout:
            print(f"{COLORS['GREEN']}\u2713 Bytecode partially verified successfully!{COLORS['RESET']}")
            return True
        else:
            print(f"{COLORS['RED']}\u2717 Bytecode verification failed!{COLORS['RESET']}")
            print(f"Error: {result.stderr if result.stderr else result.stdout}")
            return False
    except Exception as e:
        print(f"{COLORS['RED']}\u2717 Error running forge command: {str(e)}{COLORS['RESET']}")
        return False


def build_contracts():
    """Build all contracts using forge build."""
    print(f"{COLORS['BOLD']}Building contracts...{COLORS['RESET']}")

    try:
        # Run forge build
        result = subprocess.run(["forge", "build", "--force"], capture_output=True, text=True)

        if result.returncode == 0:
            print(f"{COLORS['GREEN']}\u2713 Contracts built successfully!{COLORS['RESET']}")
            return True
        else:
            print(f"{COLORS['RED']}\u2717 Contract build failed!{COLORS['RESET']}")
            print(f"Error: {result.stderr if result.stderr else result.stdout}")
            return False
    except Exception as e:
        print(f"{COLORS['RED']}\u2717 Error running forge build: {str(e)}{COLORS['RESET']}")
        return False


def main():
    """Main function to verify all contracts in the specified JSON file."""
    # Parse command line arguments
    parser = argparse.ArgumentParser(description="Verify contract bytecode using Foundry.")
    parser.add_argument("info_file", help="Path to the JSON file containing contract information")
    args = parser.parse_args()

    print(f"{COLORS['BOLD']}Starting bytecode verification for contracts in {args.info_file}...{COLORS['RESET']}")

    # Build contracts first
    if not build_contracts():
        print(f"{COLORS['RED']}Aborting verification due to build failure{COLORS['RESET']}")
        sys.exit(1)

    # Load contract information
    contract_info = load_contract_info(args.info_file)

    # Track verification results
    results = {
        "verified": 0,
        "failed": 0,
        "total": 0
    }

    # Verify contracts for each chain
    for chain, contracts in contract_info.items():
        print(f"\n{COLORS['BOLD']}Chain: {chain.upper()}{COLORS['RESET']}")

        for contract in contracts:
            address = contract.get("address")
            contract_path = contract.get("contract")
            constructor_args = contract.get("constructorArguments", [])

            if not address or not contract_path:
                print(
                    f"{COLORS['YELLOW']}Warning: Missing address or contract path, "
                    f"skipping{COLORS['RESET']}"
                )
                continue

            results["total"] += 1
            success = verify_bytecode(chain, address, contract_path, constructor_args)

            if success:
                results["verified"] += 1
            else:
                results["failed"] += 1

    # Print summary
    print(f"\n{COLORS['BOLD']}Verification Summary:{COLORS['RESET']}")
    print(f"Total contracts: {results['total']}")
    print(f"{COLORS['GREEN']}Verified: {results['verified']}{COLORS['RESET']}")
    print(f"{COLORS['RED']}Failed: {results['failed']}{COLORS['RESET']}")

    # Return exit code based on verification results
    if results["failed"] > 0:
        sys.exit(1)
    else:
        sys.exit(0)


if __name__ == "__main__":
    main()
