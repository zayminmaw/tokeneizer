# Forteetwo42 documentation

## 1. What the token represents

FT42 is a symbolic thank-you token for the 42 community. It represents appreciation between students.

**Example use:** a student who gets help from a peer sends them some FT42 as a thank-you. The transfer is public, so anyone can see it on the explorer.

- **Who can use it:** anyone with an Ethereum wallet on Sepolia.
- **How tokens are distributed:** the deployer holds the initial supply and sends tokens to other students, who can then send them on.
- **What it is not:** it is not an investment, has no monetary value and gives its holders no rights.

This is a test network project. The use case shows how the token could be used and is not a running service.

## 2. How it works

When the contract was deployed, its constructor created 1,000,000 FT42 and gave them all to the deployer's wallet. A constructor runs only once, and the contract has no public mint function, so the supply can never increase.

The contract inherits these functions from OpenZeppelin's ERC20:

| Function                           | What it does                                  |
| ---------------------------------- | --------------------------------------------- |
| `name()`, `symbol()`, `decimals()` | Return the token's basic details              |
| `totalSupply()`                    | Returns the number of tokens that exist       |
| `balanceOf(account)`               | Returns an account's balance                  |
| `transfer(to, amount)`             | Sends your tokens to someone                  |
| `approve(spender, amount)`         | Lets someone spend your tokens, up to a limit |
| `allowance(owner, spender)`        | Returns how much a spender may still use      |
| `transferFrom(from, to, amount)`   | Moves tokens using an approved allowance      |

Solidity has no decimal numbers. With 18 decimals, 1 FT42 is stored as `1000000000000000000`.

## 3. Use the token with MetaMask

You need MetaMask and a little Sepolia test ETH, which is free from a faucet. Test ETH pays the transaction fees.

1. Switch MetaMask to the **Sepolia** network.
2. Import a custom token with this address: `0xfed970ACBBf8760941b662E342F83cD6B9ae579D`
3. Check that the symbol is `FT42` and the decimals are `18`.
4. Select FT42, choose **Send**, then enter the recipient and the amount.
5. Confirm, then open the transaction on Etherscan to see the result.

To receive FT42, you only need a wallet address. You do not need test ETH.

## 4. Demonstration

These steps show the token working with the fewest possible actions.

1. Run `npx hardhat test` to show that the contract's tests pass.
2. Open the [token page](https://sepolia.etherscan.io/token/0xfed970ACBBf8760941b662E342F83cD6B9ae579D) to show the name, ticker and total supply.
3. In MetaMask, note the FT42 balance of two accounts.
4. Send 10 FT42 from the first account to the second.
5. Open the transaction on Etherscan and check that its status is **Success**.
6. Check that the first balance fell by 10 FT42 and the second rose by 10 FT42.
7. Check that the total supply is still 1,000,000 FT42.

## 5. Example transactions

| Action                       | Transaction                                                                                                           |
| ---------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Deployment                   | [0x9988bb1c…7048](https://sepolia.etherscan.io/tx/0x9988bb1c4d190aa542230c768a0dcba6cdc8de6c79e9295446dd98c9391d7048) |
| Transfer to a second account | [0xb8c58673…21ba](https://sepolia.etherscan.io/tx/0xb8c5867369ba3d2bf80947e4866ead15b47e12cdbcc86ef0b1a1a04c86c821ba) |

## 6. Deploy your own copy

You need Node.js 24, a Sepolia RPC URL, and a test wallet with Sepolia ETH.

```bash
npm install
npx hardhat keystore set SEPOLIA_RPC_URL
npx hardhat keystore set SEPOLIA_PRIVATE_KEY
npx hardhat keystore set ETHERSCAN_API_KEY
```

The keystore encrypts these values and stores them outside the repository. Use a wallet that holds no real funds.

This repository already records a Sepolia deployment. Use a new deployment ID to create a separate copy:

```bash
npx hardhat ignition deploy deployment/modules/Forteetwo42.ts --network sepolia --deployment-id my-ft42
```

Your new contract address is printed at the end.

## 7. Security

- **No owner or admin.** Nobody has special rights over the contract.
- **Fixed supply.** No tokens can be created after deployment.
- **Tested library.** The token logic comes from OpenZeppelin.
- **No secrets in the repository.** The private key and RPC URL are kept in an encrypted keystore.

### Known limits

- The deployer received the whole supply. Losing that wallet's key would lose the tokens it still holds.
- The contract cannot be changed or paused, so a mistaken transfer cannot be reversed.
- An approved spender can use its full allowance at any time. Only approve accounts you trust. Set the allowance to `0` to cancel it.
