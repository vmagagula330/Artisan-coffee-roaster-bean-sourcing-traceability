# Artisan Coffee Roaster Bean Sourcing Traceability

A blockchain-based platform for specialty coffee that tracks bean origins, verifies direct trade relationships, and ensures ethical sourcing transparency throughout the supply chain.

## Overview

This smart contract system provides end-to-end traceability for specialty coffee beans, from farm to cup. It enables roasters, farmers, and consumers to verify the authenticity of direct trade relationships, track payment histories, and maintain complete transparency in the specialty coffee supply chain.

## Key Features

### Bean Origin Tracking
- Record detailed information about coffee bean origins including farm location, variety, and processing method
- Track harvest dates, altitude, and growing conditions
- Maintain immutable records of bean provenance

### Direct Trade Verification
- Document and verify direct trade relationships between roasters and farmers
- Track payment milestones and amounts
- Ensure fair compensation and ethical sourcing practices

### Payment Transparency
- Record all payments made to farmers
- Verify payment completion and timing
- Build trust through transparent financial relationships

### Supply Chain Documentation
- Track beans through each stage of the supply chain
- Record lot numbers, batch information, and shipment details
- Maintain complete audit trail from farm to roaster

### Consumer Transparency
- Provide consumers with complete origin stories
- Verify ethical sourcing claims
- Enable informed purchasing decisions

## Technical Architecture

### Smart Contract Components

**Coffee Sourcing Tracer Contract**
- Origin registration and verification
- Trade relationship management
- Payment tracking and verification
- Supply chain documentation
- Consumer-facing transparency features

## Use Cases

1. **Roasters** - Verify bean origins, document trade relationships, and demonstrate ethical sourcing
2. **Farmers** - Prove direct trade relationships, track payments, and access premium markets
3. **Consumers** - Verify coffee origins, confirm ethical sourcing, and make informed purchases
4. **Certifiers** - Audit supply chains, verify claims, and maintain industry standards

## Benefits

- **Traceability**: Complete visibility from farm to cup
- **Transparency**: Verifiable claims about sourcing and payments
- **Trust**: Immutable records build confidence across the supply chain
- **Fair Trade**: Documentation of direct relationships and fair compensation
- **Quality Assurance**: Track lot-specific information and processing methods

## Getting Started

### Prerequisites
- Clarinet installed
- Basic understanding of Clarity smart contracts
- Node.js and npm/yarn

### Installation

```bash
# Clone the repository
git clone https://github.com/vmagagula330/Artisan-coffee-roaster-bean-sourcing-traceability.git

# Navigate to project directory
cd Artisan-coffee-roaster-bean-sourcing-traceability

# Install dependencies
npm install
```

### Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Contract Interactions

### Register Coffee Origin
Register a new coffee origin with farm details, variety, and processing information.

### Record Farmer Payment
Document payments made to farmers in direct trade relationships.

### Verify Trade Relationship
Confirm and verify direct trade partnerships between roasters and farmers.

### Track Supply Chain
Record movement of beans through the supply chain with lot and batch information.

### Query Origin Information
Retrieve complete provenance information for consumer transparency.

## Development

This project uses Clarinet for smart contract development and testing.

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run the test suite
clarinet test

# Validate contract syntax
clarinet check
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License.

## Support

For questions and support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarinet and the Stacks blockchain to bring transparency and ethics to specialty coffee sourcing.
