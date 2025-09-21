# FoodTrace

FoodTrace is a supply chain tracking smart contract for food product authenticity and safety using Bitcoin security via the Stacks blockchain. This decentralized solution enables transparent tracking of food products through their entire supply chain journey, ensuring authenticity, safety, and accountability.

## Features

- **Product Registration**: Register new food products with origin and producer information
- **Supply Chain Tracking**: Track products through multiple stages of the supply chain
- **Certification Management**: Add and manage product certifications (organic, safety, quality)
- **Handler Authorization**: Role-based access control for supply chain participants
- **Product Authenticity Verification**: Verify product existence and authenticity
- **Immutable Records**: All data stored on Bitcoin-secured Stacks blockchain
- **Transparency**: Public access to product information and supply chain history

## Technical Specifications

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: FoodTrace
- **Version**: 1.0.0

## Architecture

The contract uses several data structures to manage food supply chain information:

- **Products Map**: Stores basic product information (name, origin, producer, current stage)
- **Supply Chain Stages Map**: Tracks each stage in the supply chain journey
- **Certifications Map**: Manages product certifications and their validity
- **Authorized Handlers Map**: Controls access permissions for supply chain participants

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for testing)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FoodTrace
```

2. Navigate to the contract directory:
```bash
cd FoodTrace_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Registering a New Product

```clarity
;; Register a new organic apple product
(contract-call? .FoodTrace register-product "Organic Apples" "Washington State Farm")
;; Returns: (ok u1) - product ID 1
```

### Adding Supply Chain Stages

```clarity
;; Add processing stage (requires authorized handler)
(contract-call? .FoodTrace add-supply-chain-stage
  u1
  "processed"
  "Processing Facility A"
  "Washed and packaged")

;; Add shipping stage
(contract-call? .FoodTrace add-supply-chain-stage
  u1
  "shipped"
  "Distribution Center B"
  "Shipped to retail locations")
```

### Adding Certifications

```clarity
;; Add organic certification (requires authorized handler)
(contract-call? .FoodTrace add-certification
  u1
  "organic"
  u1000000) ;; expires at block height 1000000
```

### Verifying Product Authenticity

```clarity
;; Verify product exists and get basic info
(contract-call? .FoodTrace verify-product-authenticity u1)
;; Returns product existence status and basic details
```

## Contract Functions Documentation

### Public Functions

#### `register-product`
Registers a new food product in the system.
- **Parameters**:
  - `name` (string-ascii 100): Product name
  - `origin` (string-ascii 100): Origin location
- **Returns**: Product ID on success
- **Access**: Anyone can register products

#### `add-supply-chain-stage`
Adds a new stage to a product's supply chain journey.
- **Parameters**:
  - `product-id` (uint): Product identifier
  - `stage` (string-ascii 50): Stage name
  - `location` (string-ascii 100): Current location
  - `notes` (string-ascii 200): Additional notes
- **Returns**: Stage number on success
- **Access**: Authorized handlers only

#### `add-certification`
Adds a certification to a product.
- **Parameters**:
  - `product-id` (uint): Product identifier
  - `cert-type` (string-ascii 50): Certification type
  - `expires-at` (uint): Expiration block height
- **Returns**: Boolean success indicator
- **Access**: Authorized handlers only

#### `authorize-handler`
Authorizes a principal to handle supply chain operations.
- **Parameters**: `handler` (principal): Handler to authorize
- **Returns**: Boolean success indicator
- **Access**: Contract owner only

#### `revoke-handler`
Revokes authorization from a handler.
- **Parameters**: `handler` (principal): Handler to revoke
- **Returns**: Boolean success indicator
- **Access**: Contract owner only

### Read-Only Functions

#### `get-product`
Retrieves product information by ID.
- **Parameters**: `product-id` (uint)
- **Returns**: Product details or none

#### `get-supply-chain-stage`
Retrieves specific supply chain stage information.
- **Parameters**: `product-id` (uint), `stage-number` (uint)
- **Returns**: Stage details or none

#### `get-certification`
Retrieves certification information for a product.
- **Parameters**: `product-id` (uint), `cert-type` (string-ascii 50)
- **Returns**: Certification details or none

#### `is-authorized-handler`
Checks if a principal is authorized to handle supply chain operations.
- **Parameters**: `handler` (principal)
- **Returns**: Boolean authorization status

#### `verify-product-authenticity`
Verifies product authenticity and returns basic information.
- **Parameters**: `product-id` (uint)
- **Returns**: Authenticity verification result

#### `get-next-product-id`
Returns the next product ID that will be assigned.
- **Returns**: Next available product ID

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Test contract functions in the REPL

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

**Important**: Ensure thorough testing on testnet before mainnet deployment.

## Security Notes

### Access Control
- Only authorized handlers can add supply chain stages and certifications
- Only the contract owner can authorize/revoke handlers
- Product registration is open to all users

### Data Integrity
- All supply chain data is immutable once recorded
- Block height timestamps provide temporal ordering
- Product IDs are sequential and cannot be duplicated

### Best Practices
- Verify handler authorization before granting supply chain access
- Regularly audit authorized handlers list
- Use meaningful stage names and locations for transparency
- Set appropriate expiration dates for certifications

### Error Codes
- `u100`: Owner-only operation
- `u101`: Product not found
- `u102`: Unauthorized access
- `u103`: Invalid stage
- `u104`: Product already exists

## Testing

Run the test suite:
```bash
npm test
```

Test files are located in `tests/FoodTrace.test.ts`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is open source. Please refer to the license file for details.

## Support

For questions, issues, or contributions, please open an issue on the project repository.