# Bridge Contract Verification

This repository contains tools and scripts for verifying SKY Protocol bridge contracts deployed across multiple chains (Ethereum Mainnet, Optimism, and Unichain). It uses Foundry's `forge verify-bytecode` command to verify that the deployed bytecode matches the source code.

## Overview

The repository includes:

- **verify_bytecode.py**: A Python script that automates the verification of contract bytecode across multiple chains
- **src/Imports.sol**: A Solidity file that imports all contracts to be verified, ensuring Foundry generates the necessary artifacts
- **2025_05_29_contracts.json**: A JSON file containing contract addresses and constructor arguments for verification

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed and updated
- Python 3.8 or higher
- [pipenv](https://pipenv.pypa.io/en/latest/) (recommended) or Python `dotenv` package
- API keys for Etherscan, Optimistic Etherscan, and Uniscan
- RPC URLs for Ethereum Mainnet, Optimism, and Unichain

## Setup

1. Clone the repository
2. Copy `.env.example` to `.env` and fill in your API keys and RPC URLs:

```shell
cp .env.example .env
# Edit .env with your API keys and RPC URLs
```

3. Set up the Python environment using pipenv (recommended):

```shell
# Install pipenv if you don't have it already
pip install --user pipenv

# Install dependencies from the Pipfile
pipenv install
```

## Usage

### Verifying Contract Bytecode

To verify contracts listed in a JSON file using pipenv (recommended):

```shell
pipenv run python verify_bytecode.py 2025_05_29_contracts.json
```

Or if you're not using pipenv:

```shell
python verify_bytecode.py 2025_05_29_contracts.json
```

The script will:
1. Build all contracts using `forge build --force`
2. Load contract information from the specified JSON file
3. Verify each contract's bytecode against the on-chain deployed bytecode
4. Report verification results

### JSON File Format

The JSON file should have the following structure:

```json
{
  "<chain_name>": [
    {
      "address": "0x...",
      "contract": "path/to/Contract.sol:ContractName",
      "constructorArguments": [
        "arg1",
        "arg2"
      ]
    }
  ]
}
```

Where:
- `<chain_name>` is one of: `mainnet`, `optimism`, or `unichain`
- `address` is the deployed contract address
- `contract` is the path to the contract source file and contract name
- `constructorArguments` is an array of constructor arguments (can be empty)

## Troubleshooting

- If verification fails with constructor argument errors, ensure the arguments in the JSON file match those used during deployment
- For contracts with no constructor arguments, use an empty array `[]`
- If you encounter RPC errors, check your `.env` file for correct RPC URLs