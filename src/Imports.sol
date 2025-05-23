// SPDX-License-Identifier: AGPL-3.0-or-later
pragma solidity ^0.8.21;

// This file imports all contracts that need to be verified
// It ensures Foundry generates the necessary artifacts

// L1 Token Bridge Contracts
import {Escrow} from "../lib/op-token-bridge/src/Escrow.sol";
import {L1TokenBridge} from "../lib/op-token-bridge/src/L1TokenBridge.sol";
import {L1GovernanceRelay} from "../lib/op-token-bridge/src/L1GovernanceRelay.sol";

// L2 Token Bridge Contracts
import {L2TokenBridge} from "../lib/op-token-bridge/src/L2TokenBridge.sol";
import {L2GovernanceRelay} from "../lib/op-token-bridge/src/L2GovernanceRelay.sol";
import {L2TokenBridgeSpell} from "../lib/op-token-bridge/deploy/L2TokenBridgeSpell.sol";

// ERC1967Proxy
import {ERC1967Proxy} from "../lib/op-token-bridge/lib/openzeppelin-contracts-upgradeable/lib/openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";

// Token Contracts
import {Usds} from "../lib/usds/src/Usds.sol";
import {SUsds} from "../lib/sdai/src/l2/SUsds.sol";

// This contract is empty and only serves as an import aggregator
contract Imports {}
