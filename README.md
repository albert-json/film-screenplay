# Film Screenplay

A decentralized IP registry smart contract for movie screenplay ownership and adaptation rights management on the Stacks blockchain.

## Overview

Film Screenplay is a Clarity smart contract that enables creators to register screenplays, manage ownership transfers, grant adaptation rights with customizable terms, and maintain a complete on-chain history of intellectual property transactions. This contract provides a transparent and immutable system for protecting and monetizing screenplay intellectual property.

## Features

- **Screenplay Registration**: Register screenplays with IPFS hash references and optional metadata URIs
- **Ownership Management**: Transfer screenplay ownership with complete historical tracking
- **Adaptation Rights**: Grant and revoke adaptation rights with configurable parameters
  - Time-limited or perpetual rights
  - Exclusive or non-exclusive licensing
  - Customizable royalty percentages (0-100%)
- **Rights Validation**: Verify active adaptation rights status (expiration and revocation checks)
- **Ownership History**: Complete audit trail of all ownership transfers
- **Metadata Updates**: Update screenplay metadata URIs while maintaining ownership
- **Decentralized Storage**: IPFS integration for screenplay content storage

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: film-screenplay

### Data Structures

The contract uses three primary data maps:

1. **screenplays**: Stores screenplay registry information
   - Title (max 100 ASCII characters)
   - Owner principal
   - Registration block height
   - IPFS hash (64 characters)
   - Optional metadata URI (256 characters)

2. **adaptation-rights**: Tracks adaptation rights grants
   - Grant timestamp
   - Optional expiration block height
   - Royalty percentage
   - Exclusivity flag
   - Revocation status

3. **ownership-history**: Complete transfer audit trail
   - From/to principals
   - Transfer timestamp
   - Sequential transfer IDs

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd film-screenplay
```

2. Navigate to the contract directory:
```bash
cd film-screenplay_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Screenplay

```clarity
(contract-call? .film-screenplay register-screenplay
    "The Last Summer"
    "QmXyZ123abcDefGhiJklMnoPqrStuVwxYz456789"
    (some "https://metadata.example.com/screenplay/1"))
```

Returns: `(ok u1)` with the screenplay ID

### Transfer Ownership

```clarity
(contract-call? .film-screenplay transfer-ownership
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

Returns: `(ok true)`

### Grant Adaptation Rights

```clarity
;; Grant exclusive rights with 10% royalty, expiring at block 1000000
(contract-call? .film-screenplay grant-adaptation-rights
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC
    (some u1000000)
    u10
    true)
```

Returns: `(ok true)`

### Grant Perpetual Non-Exclusive Rights

```clarity
;; Grant non-exclusive rights with 5% royalty, no expiration
(contract-call? .film-screenplay grant-adaptation-rights
    u1
    'ST3NBRSFKX28FQ2ZJ1MAKX58HKHSDGNV5N7R21XCP
    none
    u5
    false)
```

Returns: `(ok true)`

### Revoke Adaptation Rights

```clarity
(contract-call? .film-screenplay revoke-adaptation-rights
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

Returns: `(ok true)`

### Update Metadata

```clarity
(contract-call? .film-screenplay update-metadata
    u1
    "https://metadata.example.com/screenplay/1/v2")
```

Returns: `(ok true)`

### Query Screenplay Details

```clarity
(contract-call? .film-screenplay get-screenplay u1)
```

Returns screenplay information including title, owner, registration block, IPFS hash, and metadata URI.

### Check Rights Validity

```clarity
(contract-call? .film-screenplay is-rights-valid
    u1
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

Returns: `(ok true)` if rights are active and not expired, `(ok false)` otherwise

### Get Ownership History

```clarity
(contract-call? .film-screenplay get-transfer-history u1 u1)
```

Returns transfer details for the specified screenplay and transfer ID.

## Contract Functions Documentation

### Public Functions

#### register-screenplay
Registers a new screenplay in the registry.

**Parameters:**
- `title` (string-ascii 100): Screenplay title
- `ipfs-hash` (string-ascii 64): IPFS content identifier
- `metadata-uri` (optional string-ascii 256): Optional metadata URI

**Returns:** `(ok uint)` with the new screenplay ID

**Errors:**
- None (always succeeds)

---

#### transfer-ownership
Transfers screenplay ownership to a new principal.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): Screenplay does not exist
- `err-unauthorized` (u102): Caller is not the current owner

---

#### grant-adaptation-rights
Grants adaptation rights to another party with specified terms.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `grantee` (principal): Address receiving the rights
- `expires-at` (optional uint): Optional expiration block height
- `royalty-percentage` (uint): Royalty percentage (0-100)
- `is-exclusive` (bool): Whether rights are exclusive

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): Screenplay does not exist
- `err-unauthorized` (u102): Caller is not the owner
- `err-invalid-rights` (u104): Royalty percentage exceeds 100
- `err-already-granted` (u106): Active rights already exist for this grantee

---

#### revoke-adaptation-rights
Revokes previously granted adaptation rights.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `grantee` (principal): Address whose rights to revoke

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): Screenplay or rights do not exist
- `err-unauthorized` (u102): Caller is not the owner

---

#### update-metadata
Updates the metadata URI for a screenplay.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `new-metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` (u101): Screenplay does not exist
- `err-unauthorized` (u102): Caller is not the owner

---

### Read-Only Functions

#### get-screenplay
Retrieves complete screenplay information.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay

**Returns:** `(ok (optional {...}))` with screenplay data or none

---

#### get-screenplay-owner
Gets the current owner of a screenplay.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay

**Returns:** `(ok principal)` with owner address

**Errors:**
- `err-not-found` (u101): Screenplay does not exist

---

#### get-adaptation-rights
Retrieves adaptation rights details for a specific grantee.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `grantee` (principal): Address to query

**Returns:** `(ok (optional {...}))` with rights data or none

---

#### is-rights-valid
Checks if adaptation rights are currently valid (not revoked and not expired).

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `grantee` (principal): Address to check

**Returns:** `(ok bool)` indicating validity status

**Errors:**
- `err-not-found` (u101): Rights do not exist

---

#### get-transfer-history
Retrieves ownership transfer history entry.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `transfer-id` (uint): Sequential transfer ID

**Returns:** `(ok (optional {...}))` with transfer data or none

---

#### get-transfer-count
Gets the total number of ownership transfers for a screenplay.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay

**Returns:** `(ok {count: uint})`

---

#### get-screenplay-nonce
Gets the current screenplay ID counter.

**Parameters:** None

**Returns:** `(ok uint)` with the latest screenplay ID

---

#### is-screenplay-owner
Checks if a principal is the owner of a screenplay.

**Parameters:**
- `screenplay-id` (uint): ID of the screenplay
- `caller` (principal): Address to check

**Returns:** `(ok bool)` indicating ownership status

**Errors:**
- `err-not-found` (u101): Screenplay does not exist

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Contract owner only operation |
| u101 | err-not-found | Screenplay or resource not found |
| u102 | err-unauthorized | Caller not authorized for this operation |
| u103 | err-already-exists | Resource already exists |
| u104 | err-invalid-rights | Invalid rights parameters |
| u105 | err-rights-expired | Adaptation rights have expired |
| u106 | err-already-granted | Rights already granted to this grantee |

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment

- Document the deployed contract address
- Verify contract code on the blockchain explorer
- Test all critical functions with small transactions
- Set up monitoring for contract events

## Security Notes

### Access Control

- **Ownership Verification**: All state-changing operations verify that the caller is the current screenplay owner
- **Rights Validation**: Adaptation rights checks include expiration and revocation status
- **No Admin Backdoors**: Contract owner has no special privileges after deployment

### Best Practices

1. **IPFS Storage**: Store actual screenplay content on IPFS and only reference the hash on-chain to minimize costs and maximize privacy
2. **Metadata URIs**: Use the optional metadata URI for additional screenplay information (synopsis, cast, production notes)
3. **Rights Validation**: Always call `is-rights-valid` before exercising adaptation rights
4. **Royalty Percentages**: The contract enforces 0-100% range but does not implement payment splitting - handle royalties off-chain or via separate contracts
5. **Transfer History**: Use transfer history for provenance verification and dispute resolution

### Known Limitations

- **No Payment Integration**: Contract does not handle STX or token payments for rights transactions
- **No Dispute Resolution**: No built-in arbitration mechanism for rights conflicts
- **Single Owner Model**: Each screenplay has one owner; joint ownership requires external coordination
- **Rights Re-granting**: Once revoked, rights can be re-granted to the same grantee (previous rights state is overwritten)

### Audit Status

This contract has not undergone a formal security audit. Users should:
- Conduct their own security review
- Test thoroughly on testnet before mainnet use
- Consider a professional audit for high-value deployments
- Use at their own risk

## License

This project is provided as-is for educational and commercial use. Review the contract code and conduct appropriate due diligence before deployment.

## Contributing

Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Submit a pull request with a clear description

## Support

For issues, questions, or contributions, please open an issue on the project repository.
