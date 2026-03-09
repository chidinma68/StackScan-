# StackScan 

**Browse and explore any SIP-009 NFT collection on the Stacks blockchain.**

StackScan is a read-only NFT collection explorer built on Stacks. Paste any SIP-009 contract address and instantly browse its metadata, token owners, and collection stats — no wallet required to explore.

---

## Features

-  **Collection Registry** — Register any SIP-009 NFT collection on-chain
-  **Read-Only Exploration** — Browse collections, token owners, and metadata without connecting a wallet
-  **Token Owner Cache** — On-chain cache for token ownership snapshots, useful for indexers and frontends
-  **Creator Controls** — Collection creators can deactivate their listings; only the contract owner can reactivate
-  **Fast Lookups** — Query by collection ID or contract address directly

---

## Project Structure
```
stackscan/
├── contracts/
│   └── stackscan-registry.clar
├── tests/
│   └── stackscan-registry_test.ts
├── Clarinet.toml
└── README.md
```

---

## Smart Contract Overview

### Public Functions

| Function | Description |
|---|---|
| `register-collection` | Register a new SIP-009 NFT collection |
| `cache-token-owner` | Store a token ownership snapshot on-chain |
| `deactivate-collection` | Deactivate a collection (creator or contract owner only) |
| `reactivate-collection` | Reactivate a collection (contract owner only) |

### Read-Only Functions

| Function | Description |
|---|---|
| `get-total-collections` | Total number of registered collections |
| `get-collection` | Get collection metadata by numeric ID |
| `get-collection-by-address` | Get collection metadata by contract address |
| `get-collection-id-by-address` | Resolve contract address to collection ID |
| `get-cached-token-owner` | Get cached owner for a specific token |
| `is-registered` | Check if a contract address is already registered |
| `is-collection-creator` | Check if a principal is the creator of a collection |

### Error Codes

| Code | Constant | Meaning |
|---|---|---|
| `u100` | `ERR-NOT-AUTHORIZED` | Caller is not permitted |
| `u101` | `ERR-ALREADY-REGISTERED` | Contract address already in registry |
| `u102` | `ERR-NOT-FOUND` | Collection or token does not exist |
| `u103` | `ERR-INVALID-INPUT` | Validation failed |
| `u104` | `ERR-COLLECTION-PAUSED` | Collection is inactive |

---

## Getting Started
```bash
# Install Clarinet (macOS)
brew install clarinet

# Clone and check
git clone https://github.com/chidinma68/StackScan-.git
cd stackscan
clarinet check
clarinet test
```

---

## Roadmap

- [ ] On-chain collection registry
- [ ] Token owner cache
- [ ] React frontend with Hiro Wallet integration
- [ ] IPFS metadata resolution
- [ ] Transfer history via Stacks API
- [ ] Testnet deployment