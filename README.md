# Investigational Product Dispensing System

## Overview

The Investigational Product Dispensing System is a blockchain-based research platform designed to manage the dispensing of study medications in clinical trials. This system maintains randomization integrity, ensures protocol compliance, documents accountability, and supports the complete lifecycle of investigational product management in clinical research settings.

## Purpose

This platform addresses the critical need for transparent, auditable, and compliant management of investigational products in clinical trials. By leveraging blockchain technology, the system ensures:

- **Immutable Record Keeping**: All dispensing activities are permanently recorded on-chain
- **Blinding Integrity**: Maintains double-blind study protocols through secure data management
- **Protocol Compliance**: Enforces study-specific dispensing rules and requirements
- **Audit Trail**: Provides complete traceability for regulatory inspections
- **Accountability**: Tracks every unit of investigational product from receipt to administration

## Key Features

### 1. Investigational Product Management
- Register new investigational products with complete specifications
- Track lot numbers, expiration dates, and storage conditions
- Monitor inventory levels and alert for restocking needs
- Document product accountability from receipt to disposition

### 2. Dispensing Coordination
- Process dispensing requests based on study protocols
- Verify subject eligibility and visit schedules
- Maintain blinding for double-blind studies
- Generate dispensing records with complete traceability

### 3. Randomization Support
- Integration with randomization systems
- Secure assignment of treatment codes
- Protection of blinding throughout the study
- Emergency unblinding procedures with authorization

### 4. Protocol Compliance
- Enforce study-specific dispensing rules
- Validate dosing schedules and quantities
- Track protocol deviations and violations
- Document corrective and preventive actions

### 5. Return and Destruction Management
- Process returned investigational products
- Document destruction activities
- Reconcile inventory at study conclusion
- Generate final accountability reports

## Smart Contract Architecture

### Core Components

#### IP Dispensing Coordinator Contract
The main contract that orchestrates all investigational product dispensing activities:

- **Product Registration**: Register investigational products with specifications
- **Inventory Management**: Track product receipt, storage, and disposition
- **Dispensing Operations**: Process dispensing requests and maintain records
- **Blinding Management**: Protect treatment assignments and enable emergency unblinding
- **Compliance Tracking**: Monitor protocol adherence and document deviations
- **Audit Support**: Generate comprehensive audit trails for regulatory review

### Data Structures

- **Investigational Products**: Product specifications, lot information, storage requirements
- **Dispensing Records**: Complete documentation of each dispensing event
- **Subject Registry**: Enrolled subjects and their eligibility status
- **Protocol Parameters**: Study-specific dispensing rules and requirements
- **Accountability Logs**: Comprehensive tracking of product movement

## Use Cases

### Clinical Research Sites
- Dispense investigational products to study subjects
- Maintain blinding and randomization integrity
- Document all dispensing activities for audits
- Process product returns and account for unused supplies

### Clinical Trial Sponsors
- Monitor investigational product accountability across sites
- Ensure protocol compliance in real-time
- Access audit trails for regulatory submissions
- Track inventory levels and coordinate resupply

### Regulatory Authorities
- Review complete dispensing history for inspections
- Verify protocol compliance and data integrity
- Audit randomization and blinding procedures
- Validate product accountability and destruction

### Pharmacy Teams
- Manage investigational product inventory
- Process dispensing requests efficiently
- Maintain storage condition documentation
- Generate accountability reports

## Technical Specifications

### Built With
- **Clarity Smart Contracts**: Core logic implementation
- **Stacks Blockchain**: Decentralized infrastructure
- **Clarinet**: Development and testing framework

### Security Features
- Role-based access control for different user types
- Immutable audit trails for all transactions
- Cryptographic protection of blinding data
- Authorization requirements for sensitive operations

### Compliance Standards
- GCP (Good Clinical Practice) requirements
- FDA 21 CFR Part 312 (IND regulations)
- ICH E6(R2) guidelines
- Data integrity ALCOA+ principles

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/ummi91591/Iinvestigational-product-dispensing.git

# Navigate to project directory
cd Iinvestigational-product-dispensing

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

### Development Workflow

```bash
# Check contract syntax
clarinet check

# Run tests with coverage
npm test

# Deploy to devnet
clarinet integrate

# Run console for testing
clarinet console
```

## Contract Deployment

### Devnet
```bash
clarinet integrate
```

### Testnet
```bash
clarinet deploy --testnet
```

### Mainnet
```bash
clarinet deploy --mainnet
```

## Testing

The project includes comprehensive test coverage for all contract functions:

```bash
# Run all tests
npm test

# Run with coverage report
npm run test:coverage

# Run specific test file
npm test -- ip-dispensing-coordinator.test.ts
```

## API Documentation

### Public Functions

#### `register-investigational-product`
Register a new investigational product for the study.

#### `process-dispensing`
Dispense investigational product to an enrolled subject.

#### `record-return`
Document return of unused investigational product.

#### `emergency-unblind`
Perform emergency unblinding with proper authorization.

#### `generate-accountability-report`
Create comprehensive accountability documentation.

### Read-Only Functions

#### `get-product-details`
Retrieve complete information for an investigational product.

#### `get-dispensing-history`
Access dispensing records for a subject or product.

#### `check-inventory-status`
Query current inventory levels and availability.

#### `verify-protocol-compliance`
Validate compliance with study protocols.

## Contributing

This is a research platform designed for clinical trial management. Contributions should maintain compliance with regulatory requirements and industry standards.

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue in the GitHub repository.

## Disclaimer

This system is designed to support clinical trial operations but does not replace qualified personnel, proper training, or adherence to regulatory requirements. All users must comply with applicable laws, regulations, and ethical guidelines governing clinical research.

## Version History

- **v1.0.0**: Initial release with core dispensing functionality
  - Investigational product registration
  - Dispensing operations with blinding support
  - Protocol compliance tracking
  - Accountability documentation
  - Audit trail generation
