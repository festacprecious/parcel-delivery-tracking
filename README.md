# Parcel Delivery Tracking System

A blockchain-based parcel delivery tracking system built on the Stacks blockchain using Clarity smart contracts. This system enables postal services to manage package routing, delivery confirmation, and customer notifications in a transparent and immutable manner.

## Overview

The Parcel Delivery Tracking System provides a decentralized solution for tracking parcels throughout their delivery journey. By leveraging blockchain technology, this system ensures transparency, immutability, and real-time tracking capabilities for both postal services and customers.

## Real-World Application

Postal services track package delivery with confirmation - this system provides real-time tracking and automated notifications. Customers can verify the status of their parcels at any time, while postal services maintain an immutable record of all delivery activities.

## Features

- **Parcel Registration**: Register new parcels with sender and recipient information
- **Route Optimization**: Track optimal delivery routes and update status
- **Delivery Confirmation**: Record proof of delivery with timestamps
- **Customer Notifications**: Automated status updates throughout delivery process
- **Immutable Tracking**: Blockchain-based audit trail for all parcel movements
- **Real-time Status**: Query current status and location of parcels
- **Authorization Controls**: Role-based access for postal workers and administrators

## Smart Contracts

### parcel-tracker

The main contract managing parcel delivery operations:

- Parcel registration and tracking
- Status updates and route management
- Delivery confirmation and signature capture
- Customer notification triggers
- Query functions for tracking information

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Project Structure

```
parcel-delivery-tracking/
├── contracts/
│   └── parcel-tracker.clar
├── tests/
│   └── parcel-tracker.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ for running tests
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/festacprecious/parcel-delivery-tracking.git
cd parcel-delivery-tracking
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

Open Clarinet console:
```bash
clarinet console
```

## Usage

### Registering a Parcel

```clarity
(contract-call? .parcel-tracker register-parcel
    tx-sender
    recipient-principal
    u"PKG12345"
    u"123 Main St, City"
    u"456 Oak Ave, Town"
)
```

### Updating Parcel Status

```clarity
(contract-call? .parcel-tracker update-status
    u"PKG12345"
    u"in-transit"
    u"Package left sorting facility"
)
```

### Confirming Delivery

```clarity
(contract-call? .parcel-tracker confirm-delivery
    u"PKG12345"
    recipient-signature
)
```

### Tracking a Parcel

```clarity
(contract-call? .parcel-tracker get-parcel-status u"PKG12345")
```

## Contract Functions

### Public Functions

- `register-parcel`: Register a new parcel in the system
- `update-status`: Update parcel status during transit
- `confirm-delivery`: Confirm successful delivery
- `update-route`: Modify delivery route
- `authorize-worker`: Grant postal worker permissions
- `revoke-worker`: Remove postal worker permissions

### Read-Only Functions

- `get-parcel-status`: Retrieve current parcel status
- `get-delivery-history`: Get complete tracking history
- `is-authorized`: Check if address is authorized worker
- `get-parcel-info`: Get detailed parcel information

## Security Considerations

- Only authorized postal workers can update parcel status
- Contract owner controls worker authorization
- Delivery confirmation requires recipient verification
- All state changes are recorded on-chain
- Input validation prevents malformed data

## Testing

Run the test suite:
```bash
clarinet test
```

Run specific test file:
```bash
npm test parcel-tracker.test.ts
```

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Open an issue on GitHub
- Contact: festacprecious@gmail.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
