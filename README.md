# Forteetwo42 (FT42)

Forteetwo42 is an ERC-20 token deployed on the Ethereum Sepolia test network. It was made for the 42 project _Tokenizer_. It has no monetary value.

## Deployed token

|                  |                                                                                                               |
| ---------------- | ------------------------------------------------------------------------------------------------------------- |
| Name             | Forteetwo42                                                                                                   |
| Ticker           | FT42                                                                                                          |
| Standard         | ERC-20                                                                                                        |
| Network          | Ethereum Sepolia (chain ID 11155111)                                                                          |
| Contract address | `0xfed970ACBBf8760941b662E342F83cD6B9ae579D`                                                                  |
| Total supply     | 1,000,000 FT42 (fixed)                                                                                        |
| Decimals         | 18                                                                                                            |
| Explorer         | [View on Etherscan](https://sepolia.etherscan.io/address/0xfed970ACBBf8760941b662E342F83cD6B9ae579D)          |
| Source code      | [Verified on Etherscan](https://sepolia.etherscan.io/address/0xfed970ACBBf8760941b662E342F83cD6B9ae579D#code) |

## Choices and reasons

| Choice                        | Reason                                                                                                          |
| ----------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Name: Forteetwo42             | "Forteetwo" is a playful spelling of forty-two. The digits `42` meet the project's naming rule.                 |
| Ticker: FT42                  | Short for **F**orty-**T**wo, followed by 42.                                                                    |
| Ethereum instead of BNB Chain | The subject allows any blockchain. ERC-20 was created for Ethereum, and its tools and documentation are mature. |
| Sepolia                       | A public test network, so no real money is needed.                                                              |
| Solidity                      | The most widely used language for Ethereum smart contracts.                                                     |
| OpenZeppelin ERC20            | A widely used and audited implementation. Safer than writing the token logic by hand.                           |
| Hardhat                       | Compiles, tests and deploys the contract with one tool.                                                         |
| Fixed supply                  | No tokens can be created after deployment, so holders cannot be diluted.                                        |
| No owner                      | Nobody can mint, pause, freeze or take tokens. There is no privileged account to attack.                        |
| 18 decimals                   | The usual ERC-20 value, supported by wallets by default.                                                        |

## Repository structure

```text
.
├── README.md            Overview and choices
├── code/
│   ├── contracts/       Token smart contract
│   └── test/            Automated tests
├── deployment/
│   ├── modules/         Deployment script
│   └── deployments/     Record of the Sepolia deployment
├── documentation/       How the token works and how to use it
├── hardhat.config.ts    Hardhat configuration
└── package.json         Dependencies
```

## Quick start

Requires Node.js 24.

```bash
npm install
npx hardhat test
```

Practice deployment on a temporary local blockchain:

```bash
npx hardhat ignition deploy deployment/modules/Forteetwo42.ts
```

See the [documentation](documentation/DOCUMENTATION.md) to use the token or deploy your own copy.
