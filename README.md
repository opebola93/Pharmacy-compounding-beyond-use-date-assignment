# Pharmacy Compounding Beyond-Use-Date Assignment

A blockchain-based pharmaceutical quality platform for calculating stability expiration dates, managing storage requirements, and preventing outdated usage of compounded medications.

## Overview

This smart contract system provides a secure, transparent, and immutable framework for managing beyond-use-dates (BUD) for compounded pharmaceutical preparations. It ensures compliance with USP standards while tracking storage conditions and preventing the use of outdated medications.

## Features

### Beyond-Use-Date Manager Contract

- **Expiration Date Calculation**: Automatically calculate beyond-use-dates based on compound type, ingredients, and storage conditions
- **BUD Assignment**: Assign and track beyond-use-dates for all compounded preparations
- **Storage Condition Tracking**: Monitor and enforce proper storage requirements (temperature, humidity, light exposure)
- **Outdated Use Prevention**: Flag and prevent dispensing of compounds past their beyond-use-date
- **USP Compliance**: Ensure all preparations meet United States Pharmacopeia (USP) Chapter 795/797 standards
- **Audit Trail**: Maintain complete history of all compound preparations and their lifecycle
- **Ingredient Stability Tracking**: Track stability of individual ingredients and their impact on final BUD
- **Quality Control Integration**: Document quality checks and testing results

## Contract Architecture

### Beyond-Use-Date Manager
Primary contract responsible for:
- Compound registration and BUD calculation
- Storage condition monitoring
- Expiration tracking and alerts
- USP compliance verification
- Usage authorization checks

## Data Structures

### Compound Record
- Compound ID
- Formulation details
- Preparation date
- Calculated beyond-use-date
- Storage requirements
- Current status (active/expired/recalled)
- Pharmacist credentials
- Quality control results

### Storage Conditions
- Temperature range
- Humidity requirements
- Light exposure limits
- Container specifications
- Monitoring frequency

## Use Cases

1. **Pharmacy Operations**: Automated BUD calculation and tracking for daily compounding activities
2. **Quality Assurance**: Comprehensive documentation for regulatory inspections
3. **Patient Safety**: Prevention of outdated medication dispensing
4. **Inventory Management**: Automated alerts for approaching expiration dates
5. **Regulatory Compliance**: Complete audit trail for USP compliance demonstration

## USP Standards Integration

The system implements requirements from:
- USP Chapter 795 (Pharmaceutical Compounding - Nonsterile Preparations)
- USP Chapter 797 (Pharmaceutical Compounding - Sterile Preparations)
- FDA guidance on compound drug quality standards

## Technical Implementation

Built using:
- **Clarity Smart Contracts**: Ensuring security and immutability
- **Stacks Blockchain**: Providing Bitcoin-level security
- **Transparent Logic**: All BUD calculations and checks are auditable on-chain

## Security Features

- Pharmacist authorization requirements
- Immutable preparation records
- Tamper-proof storage condition logs
- Automated expiration enforcement
- Role-based access control

## Getting Started

### Prerequisites
- Clarinet installed
- Basic understanding of Clarity smart contracts
- Familiarity with pharmaceutical compounding practices

### Installation
```bash
clarinet integrate
clarinet check
```

### Testing
```bash
clarinet test
```

## Compliance Considerations

This system is designed to support but not replace professional pharmaceutical judgment. Always consult current USP guidelines and state regulations for compounding practices.

## License

MIT License

## Contributing

Contributions welcome. Please ensure all changes maintain USP compliance standards and include appropriate test coverage.

## Support

For issues or questions regarding the smart contract implementation, please open an issue in the repository.

## Disclaimer

This smart contract system is a tool to support pharmaceutical operations. It does not constitute medical or pharmaceutical advice. All compounding activities must be performed by licensed professionals following applicable regulations.
