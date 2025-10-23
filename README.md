
SkillX is a decentralized NFT-based professional certification system built on the Stacks blockchain using Clarity smart contracts. It enables the creation, verification, and management of skill badges as non-fungible tokens, providing immutable proof of professional certifications and achievements.

## Overview

The SkillX system allows:
- **Badge Creation**: Authorized issuers can mint skill badges for specific competencies
- **Ownership Transfer**: Badges can be transferred between users
- **Verification**: Anyone can verify badge authenticity and metadata
- **Issuer Management**: Admin controls over who can issue badges
- **Metadata Storage**: Rich metadata including skill descriptions, issue dates, and expiration

## Core Features

### 🎖️ Professional Certifications
- Mint NFT badges representing professional skills and certifications
- Support for various skill categories (Technical, Management, Creative, etc.)
- Immutable proof of competency achievement

### 👥 Issuer Management
- Authorized issuer system for maintaining badge credibility
- Admin controls for adding/removing badge issuers
- Multi-level authorization structure

### 🔍 Verification System
- Public verification of badge authenticity
- Metadata retrieval for badge details
- Owner verification functionality

### 📊 Badge Analytics
- Total badge count tracking
- Per-user badge ownership tracking
- Issuer statistics and activity

## Smart Contract Architecture

The system consists of a single main contract (`skillx-badges`) that handles:

- **NFT Standard Implementation**: Following SIP-009 NFT standard
- **Badge Minting**: Creation of new skill badges
- **Ownership Management**: Transfer and ownership tracking
- **Metadata Management**: Storage and retrieval of badge information
- **Access Control**: Authorization and permission systems

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain interaction
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd skillx
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Deployment

Deploy to different networks using Clarinet:

```bash
# Deploy to testnet
clarinet deployments apply -p testnet

# Deploy to mainnet
clarinet deployments apply -p mainnet
```

## Usage Examples

### Issuing a Badge
```clarity
(contract-call? .skillx-badges mint-badge 
    "Software Engineering" 
    "Advanced knowledge in software development practices"
    u1698854400  ;; Issue timestamp
    (some u1730476800) ;; Optional expiration
    'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
```

### Transferring a Badge
```clarity
(contract-call? .skillx-badges transfer 
    u1 
    'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE 
    'SP2HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QF)
```

### Verifying Badge Ownership
```clarity
(contract-call? .skillx-badges get-owner u1)
```

## Badge Metadata Structure

Each badge contains the following metadata:
- **Skill Name**: The name of the skill or certification
- **Description**: Detailed description of the competency
- **Issue Date**: When the badge was issued
- **Expiration Date**: Optional expiration date
- **Issuer**: Principal who issued the badge

## Contract Functions

### Public Functions
- `mint-badge`: Create a new skill badge
- `transfer`: Transfer badge ownership
- `add-authorized-issuer`: Add a new authorized issuer (admin only)
- `remove-authorized-issuer`: Remove an issuer (admin only)

### Read-Only Functions
- `get-owner`: Get the owner of a badge
- `get-badge-metadata`: Retrieve badge metadata
- `is-authorized-issuer`: Check if an address can issue badges
- `get-total-badges`: Get total number of badges issued
- `get-user-badge-count`: Get number of badges owned by a user

## Testing

The project includes comprehensive tests covering:
- Badge minting functionality
- Ownership transfers
- Authorization systems
- Error conditions
- Edge cases

Run tests with:
```bash
clarinet test
```

## Security Considerations

- Only authorized issuers can mint badges
- Badge metadata is immutable once created
- Ownership transfers require proper authorization
- Admin functions are restricted to contract owner

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support:
- Create an issue on GitHub
- Join our Discord community
- Check the documentation

## Roadmap

- [ ] Multi-signature badge issuance
- [ ] Badge expiration and renewal system
- [ ] Integration with external verification services
- [ ] Mobile app for badge management
- [ ] Batch minting capabilities

---

Built with ❤️ using Stacks and Clarity