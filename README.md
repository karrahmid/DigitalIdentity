# DigitalIdentity

**A Comprehensive Digital Identity Management System on Stacks Blockchain**

DigitalIdentity is a synthetic assets smart contract providing digital ID and privacy technology exposure. Built on the Stacks blockchain using Clarity, this contract enables users to create, manage, and verify digital identities while maintaining granular privacy controls.

## 🚀 Features

- **Decentralized Identity Creation**: Create unique digital identities with cryptographic public keys
- **Privacy-First Design**: Three-tier privacy levels (Public, Semi-Private, Fully-Private)
- **Granular Access Control**: Grant and revoke access permissions with configurable levels and expiration
- **Identity Verification System**: Multi-level verification with expiring credentials
- **Metadata Management**: Secure hash-based metadata storage and updates
- **Identity Lifecycle Management**: Activate, deactivate, and update identity information
- **Principal-to-Identity Mapping**: Direct lookup of identities by Stacks principal

## 🏗️ Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Security Model**: Owner-based access control with privacy permissions

### Privacy Levels

| Level | Name | Description |
|-------|------|-------------|
| 0 | Public | Identity visible to all users |
| 1 | Semi-Private | Identity visible only to granted principals |
| 2 | Fully-Private | Maximum privacy protection |

### Access Levels

| Level | Name | Description |
|-------|------|-------------|
| 1 | Basic Info | Access to basic identity information |
| 2 | Extended Info | Access to extended metadata |
| 3 | Full Access | Complete identity access |

### Verification Levels

| Level | Name | Description |
|-------|------|-------------|
| 1 | Basic | Basic identity verification |
| 2 | Enhanced | Enhanced verification with additional checks |
| 3 | Premium | Highest level of verification |

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Stacks CLI](https://github.com/hirosystems/stacks.js/tree/master/packages/cli) - Command line interface for Stacks
- Node.js (for development tools)

## 🔧 Installation

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd DigitalIdentity
   ```

2. **Install Clarinet** (if not already installed):
   ```bash
   # On macOS
   brew install clarinet

   # Or download from releases
   # https://github.com/hirosystems/clarinet/releases
   ```

3. **Navigate to contract directory**:
   ```bash
   cd DigitalIdentity_contract
   ```

4. **Check contract syntax**:
   ```bash
   clarinet check
   ```

## 🚀 Usage Examples

### Creating a Digital Identity

```clarity
;; Create a new identity with public key, privacy level, and metadata hash
(contract-call? .DigitalIdentity create-identity
  0x0236c4a711a2b96fb4c7eb5e1eb7c6c5d5c6e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3
  u1  ;; Semi-private level
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Updating Identity Metadata

```clarity
;; Update metadata hash for identity ID 1
(contract-call? .DigitalIdentity update-identity
  u1
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890)
```

### Granting Access Permissions

```clarity
;; Grant basic access to another principal for 1000 blocks
(contract-call? .DigitalIdentity grant-access
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1  ;; Basic access level
  (some u1000))  ;; Duration in blocks
```

### Verifying an Identity

```clarity
;; Verify identity with enhanced verification level
(contract-call? .DigitalIdentity verify-identity
  u1
  u2  ;; Enhanced verification
  (some u5000))  ;; Valid for 5000 blocks
```

### Reading Identity Information

```clarity
;; Get identity information (respects privacy settings)
(contract-call? .DigitalIdentity get-identity u1)

;; Get identity by principal address
(contract-call? .DigitalIdentity get-identity-by-principal
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## 📖 Contract Functions Documentation

### Public Functions

#### `create-identity`
Creates a new digital identity.
- **Parameters**: `public-key` (buff 33), `privacy-level` (uint), `metadata-hash` (buff 32)
- **Returns**: `(response uint uint)` - Identity ID on success
- **Errors**: `ERR-IDENTITY-EXISTS`, `ERR-PRIVACY-LEVEL-INVALID`

#### `update-identity`
Updates identity metadata (owner only).
- **Parameters**: `identity-id` (uint), `metadata-hash` (buff 32)
- **Returns**: `(response bool uint)`
- **Errors**: `ERR-IDENTITY-NOT-FOUND`, `ERR-NOT-AUTHORIZED`

#### `update-privacy-level`
Updates the privacy level of an identity (owner only).
- **Parameters**: `identity-id` (uint), `new-privacy-level` (uint)
- **Returns**: `(response bool uint)`

#### `grant-access`
Grants access permission to another principal.
- **Parameters**: `identity-id` (uint), `accessor` (principal), `access-level` (uint), `duration` (optional uint)
- **Returns**: `(response bool uint)`

#### `revoke-access`
Revokes access permission from a principal.
- **Parameters**: `identity-id` (uint), `accessor` (principal)
- **Returns**: `(response bool uint)`

#### `verify-identity`
Verifies an identity with specified verification level.
- **Parameters**: `identity-id` (uint), `verification-level` (uint), `duration` (optional uint)
- **Returns**: `(response bool uint)`

#### `deactivate-identity`
Deactivates an identity (owner only).
- **Parameters**: `identity-id` (uint)
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-identity`
Retrieves identity information (respects privacy settings).
- **Parameters**: `identity-id` (uint)
- **Returns**: Identity data or access denied error

#### `get-identity-by-principal`
Gets identity information by principal address.
- **Parameters**: `owner` (principal)
- **Returns**: Identity data or not found error

#### `get-verification`
Checks verification status by verifier.
- **Parameters**: `identity-id` (uint), `verifier` (principal)
- **Returns**: Verification data or none

#### `get-access-permission`
Retrieves access permission information.
- **Parameters**: `identity-id` (uint), `accessor` (principal)
- **Returns**: Permission data or none

## 🚀 Deployment Guide

### Local Development with Clarinet

1. **Start local blockchain**:
   ```bash
   clarinet integrate
   ```

2. **Deploy contracts**:
   ```bash
   clarinet deployments generate --devnet
   clarinet deployments apply --devnet
   ```

3. **Run tests**:
   ```bash
   clarinet test
   ```

### Testnet Deployment

1. **Configure Testnet settings** in `settings/Testnet.toml`

2. **Deploy to Testnet**:
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Configure Mainnet settings** in `settings/Mainnet.toml`

2. **Deploy to Mainnet**:
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

## 🔒 Security Considerations

### Access Control
- **Owner Verification**: Most functions verify the caller is the identity owner
- **Contract State**: Admin can pause contract functionality via `set-contract-active`
- **Privacy Enforcement**: Access to identity data respects privacy levels and permissions

### Privacy Protection
- **Metadata Hashing**: Sensitive data stored as hashes, not plaintext
- **Permission Expiration**: Access permissions can have time-based expiration
- **Granular Controls**: Multiple levels of access and privacy protection

### Known Limitations
- **Verifier Authorization**: Current implementation allows any principal to verify identities
- **Key Rotation**: Public keys cannot be updated after identity creation
- **Recovery Mechanism**: No built-in recovery for lost access

### Best Practices
1. **Use Strong Keys**: Generate cryptographically secure public keys
2. **Regular Updates**: Update metadata hashes periodically for active identities
3. **Permission Management**: Regularly audit and revoke unnecessary access permissions
4. **Verification Checks**: Validate verifier credentials before trusting verifications

## 📄 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Caller not authorized for operation |
| 101 | ERR-IDENTITY-EXISTS | Identity already exists for principal |
| 102 | ERR-IDENTITY-NOT-FOUND | Identity not found or inactive |
| 103 | ERR-INVALID-SIGNATURE | Invalid cryptographic signature |
| 104 | ERR-PRIVACY-LEVEL-INVALID | Invalid privacy level specified |
| 105 | ERR-ACCESS-DENIED | Access denied due to privacy settings |

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Test your changes: `clarinet test`
4. Commit your changes: `git commit -am 'Add some feature'`
5. Push to the branch: `git push origin feature/your-feature`
6. Submit a pull request

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋‍♂️ Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Contact the development team
- Review the Clarity documentation: https://clarity-lang.org/

---

**Built with ❤️ on the Stacks Blockchain**