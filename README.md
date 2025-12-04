# Tip Jar DApp

A decentralized tip jar application built on Sui blockchain with Enoki gas sponsorship integration. This application allows users to send tips and withdraw funds with all transactions sponsored by Enoki, providing a gasless user experience.

# App Display
Welcome to Tip Jar dApp!
![](images/mainpage.png)
Connect your wallet
![](images/connectwallet.png)
After you connect the wallet, you will be able to send tips.
![](images/mainpage2.png)
Send tip. <br>
![](images/sendtip.png) <br>
Withdraw tips. <br>
![](images/withdrawtips.png)
## Features

- Send tips to a shared tip jar
- Owner can withdraw tips (partial or full amount)
- All transactions are gasless (sponsored by Enoki)
- Real-time balance tracking
- Tip count and total tips received statistics
- React frontend with TypeScript
- NestJS backend for Enoki integration

## Tech Stack

### Smart Contract
- Sui Move
- Sui Framework

### Frontend
- React 
- TypeScript
- Vite
- Sui dApp Kit
- Mysten Sui SDK

### Backend
- NestJS
- TypeScript
- Enoki SDK
- Sui SDK

## Prerequisites

- Node.js (v18 or higher)
- npm or yarn
- Sui CLI
- Sui wallet (for testnet)
- Enoki account and API keys

## Project Structure
```
tip-jar-dapp/
├── contracts/              # Sui Move smart contracts
│   ├── sources/
│   │   └── contracts.move
│   └── tests/
│       └── contracts_tests.move
├── tipjar-frontend/       # React frontend application
│   ├── src/
│   │   ├── components/
│   │   ├── styles/
│   │   └── App.tsx
│   └── package.json
└── tipjar-backend/        # NestJS backend application
    ├── src/
    │   ├── enoki/
    │   └── main.ts
    └── package.json
```

## Smart Contract Deployment

### 1. Navigate to the contracts directory
```bash
cd contracts
```

### 2. Build the contract
```bash
sui move build
```

### 3. Run tests
```bash
sui move test
```

### 4. Deploy to testnet
```bash
sui client publish 
```

### 5. Save the deployment information

After deployment, note down:
- Package ID (the published package object)
- TipJar Object ID (the shared TipJar object)

## Enoki Setup

### 1. Create an Enoki account

Visit https://portal.enoki.mystenlabs.com/ and create an account.

### 2. Create a new project

Set up a new project in the Enoki Developer Portal.

### 3. Generate API keys

- Create a private API key for the backend (enable Sponsored Transactions)
- Create a public API key for the frontend (if needed)

### 4. Configure Sponsored Transactions

In the Enoki Portal, navigate to Sponsored Transactions and add these move call targets:
```
<PACKAGE_ID>::contracts::send_tip_sponsored
<PACKAGE_ID>::contracts::withdraw_tips
<PACKAGE_ID>::contracts::withdraw_all
```

Replace `<PACKAGE_ID>` with your actual package ID from deployment.

### 5. Set network to testnet

Ensure all configurations are set for the Sui testnet.

## Backend Setup

### 1. Navigate to backend directory
```bash
cd tipjar-backend
```

### 2. Install dependencies
```bash
npm install
```

### 3. Create environment file

Create a `.env` file in the backend root:
```env
ENOKI_SECRET_KEY=your_enoki_private_key_here
SUI_RPC_URL=https://fullnode.testnet.sui.io:443
FRONTEND_URL=http://localhost:5173
PACKAGE_ID=your_package_id_here
```

### 4. Start the backend

Development mode:
```bash
npm run start:dev
```

Production mode:
```bash
npm run build
npm run start
```

The backend will run on http://localhost:3001

## Frontend Setup

### 1. Navigate to frontend directory
```bash
cd tipjar-frontend
```

### 2. Install dependencies
```bash
npm install
```

### 3. Create environment file

Create a `.env` file in the frontend root:
```env
VITE_PACKAGE_ID=your_package_id_here
VITE_TIP_JAR_ID=your_tipjar_object_id_here
VITE_BACKEND_URL=http://localhost:3001
```

### 4. Start the frontend
```bash
npm run dev
```

The frontend will run on http://localhost:5173

## Usage

### Connecting Wallet

1. Open the application in your browser
2. Click "Connect Wallet"
3. Select your Sui wallet and approve the connection

### Sending Tips

1. Enter the tip amount in SUI
2. Click "Send Tip"
3. Approve the transaction in your wallet
4. The transaction is sponsored by Enoki (no gas fees)

### Withdrawing Tips (Owner Only)

1. If you are the tip jar owner, the withdraw section will appear
2. Enter the amount to withdraw or click "Withdraw All"
3. Approve the transaction in your wallet
4. The transaction is sponsored by Enoki (no gas fees)

## Smart Contract Functions

### send_tip_sponsored
```move
public entry fun send_tip_sponsored(
    tip_jar: &mut TipJar, 
    mut payment: Coin<SUI>, 
    amount: u64, 
    ctx: &mut TxContext
)
```

Sends a tip to the jar. Accepts a coin object and tip amount, returns change if any.

### withdraw_tips
```move
public fun withdraw_tips(
    tip_jar: &mut TipJar, 
    amount: u64, 
    ctx: &mut TxContext
)
```

Withdraws a specific amount from the tip jar. Only the owner can call this.

### withdraw_all
```move
public fun withdraw_all(
    tip_jar: &mut TipJar, 
    ctx: &mut TxContext
)
```

Withdraws all funds from the tip jar. Only the owner can call this.

## API Endpoints

### POST /enoki/sponsor

Sponsors a transaction using Enoki.

Request body:
```json
{
  "transactionKindBytes": "base64_encoded_transaction",
  "sender": "sender_address"
}
```

Response:
```json
{
  "bytes": "base64_encoded_sponsored_transaction",
  "digest": "transaction_digest"
}
```

### POST /enoki/execute

Executes a sponsored transaction.

Request body:
```json
{
  "digest": "transaction_digest",
  "signature": "user_signature"
}
```

Response:
```json
{
  "effects": { ... },
  "digest": "executed_transaction_digest"
}
```
## Testing

### Smart Contract Tests
```bash
cd contracts
sui move test
```

## License

MIT

