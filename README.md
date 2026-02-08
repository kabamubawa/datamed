## Overview

DataMed is a decentralized marketplace built on the Stacks blockchain that enables the secure sale and purchase of anonymized clinical research data. Healthcare researchers, pharmaceutical companies, and data scientists can access valuable medical datasets while ensuring patient privacy and data providers receive fair compensation.

## Features

### Core Functionality
- **Data Listing**: Healthcare providers can list anonymized clinical datasets with metadata
- **Secure Purchases**: Buyers can purchase access to datasets using STX tokens
- **Access Control**: Smart contract manages data access rights based on purchases
- **Revenue Distribution**: Automatic payment distribution to data providers
- **Data Verification**: Built-in verification system for data quality and authenticity
- **Licensing**: Multiple licensing options (single-use, time-based, unlimited)

### Security & Privacy
- All clinical data is anonymized before listing
- Access control enforced at the smart contract level
- Immutable audit trail of all transactions
- No personal health information (PHI) stored on-chain

## Smart Contract Architecture

### Data Structures
- **Datasets**: Metadata including provider, price, category, verification status
- **Purchases**: Records of data access rights and licensing terms
- **Providers**: Registered data providers with reputation scores
- **Access Rights**: Mapping of buyers to purchased datasets

### Key Functions
- List new anonymized clinical datasets
- Purchase dataset access
- Verify data authenticity
- Manage licensing terms
- Update provider reputation
- Transfer dataset ownership
- Withdraw earnings

## Use Cases

1. **Pharmaceutical Research**: Access diverse patient data for drug development
2. **Clinical Trials**: Find suitable datasets for trial design and analysis
3. **Medical AI Training**: Purchase datasets for training diagnostic algorithms
4. **Healthcare Analytics**: Access data for population health studies
5. **Academic Research**: Obtain datasets for medical research publications

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd datamed

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Functions

### Provider Functions
- `register-provider`: Register as a data provider
- `list-dataset`: List a new anonymized dataset
- `update-dataset-price`: Modify dataset pricing
- `withdraw-earnings`: Withdraw accumulated earnings

### Buyer Functions
- `purchase-dataset-access`: Buy access to a dataset
- `verify-access`: Check if access is valid
- `extend-license`: Extend time-based licenses

### Administrative Functions
- `verify-dataset`: Mark dataset as verified
- `report-dataset`: Report quality issues
- `update-reputation`: Update provider reputation scores

## Data Categories

- Cardiology
- Oncology
- Neurology
- Radiology
- Genomics
- Clinical Trials
- Electronic Health Records
- Laboratory Results
- Imaging Data

## Compliance & Ethics

DataMed enforces strict compliance standards:
- HIPAA compliance for US healthcare data
- GDPR compliance for European data
- All data must be properly anonymized
- Institutional review board (IRB) approval required
- Ethical use agreements for buyers

## Revenue Model

- Platform fee: 5% of each transaction
- Provider receives: 95% of sale price
- Volume discounts available for bulk purchases
- Subscription models for frequent buyers

## Roadmap

- [x] Core marketplace functionality
- [x] Access control and licensing
- [ ] Integration with IPFS for data storage
- [ ] Oracle integration for data verification
- [ ] Multi-token payment support
- [ ] DAO governance for platform decisions
- [ ] Mobile app for dataset browsing

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

MIT License - See LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub.

## Disclaimer

This platform is for anonymized clinical data only. Never upload or share personally identifiable health information (PHI). Users are responsible for ensuring compliance with all applicable healthcare data regulations.
