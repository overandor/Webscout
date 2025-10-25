# Flash Loanization of Dormant Liquidity

This project introduces a novel approach to unlocking dormant liquidity in DeFi by allowing idle LP tokens to be used for atomic flash loans. This "Flash Loanization" of LPs provides a new layer of capital efficiency without requiring LPs to unstake or move their assets.

## How it Works

The system is composed of three main components:

1.  **Smart Contracts**: A set of Solidity smart contracts that form the backbone of the system.
    *   `IFlashableLP.sol`: An interface that defines the standard for flash-loanable LP tokens.
    *   `FlashLPWrapper.sol`: A contract that wraps standard LP tokens to make them compliant with the `IFlashableLP` interface.
    *   `LPFlashLoaner.sol`: The main entry point for users to execute flash loans.

2.  **Python Integration Layer**: A Python client that allows for easy interaction with the smart contracts.
    *   `flashloan/client.py`: Contains the `FlashLoanClient` class for wrapping LPs, executing flash loans, and checking balances.

3.  **Command-Line Interface (CLI)**: A user-friendly CLI for interacting with the system.
    *   `flashloan/cli.py`: Provides commands for all major functionalities.

## CLI Usage

To use the CLI, you will need to have an Ethereum node provider URL and a private key with funds to pay for gas.

### Commands

*   **`wrap-lp`**: Wrap your existing LP tokens to make them flash-loanable.
    ```bash
    python -m flashloan.cli wrap-lp --wrapper-address <WRAPPER_ADDRESS> --amount <AMOUNT> --private-key <YOUR_PRIVATE_KEY>
    ```

*   **`flash-loan`**: Execute a flash loan using the wrapped LP tokens.
    ```bash
    python -m flashloan.cli flash-loan --lp-token-address <LP_TOKEN_ADDRESS> --amount <AMOUNT> --executor-data <EXECUTOR_DATA> --private-key <YOUR_PRIVATE_KEY>
    ```

*   **`get-balance`**: Check your balance of wrapped LP tokens.
    ```bash
    python -m flashloan.cli get-balance --wrapper-address <WRAPPER_ADDRESS> --user-address <USER_ADDRESS>
    ```

## Smart Contracts Overview

### `FlashLPWrapper.sol`

This contract is an ERC20 token that wraps an underlying LP token. Users can deposit their LP tokens and receive an equivalent amount of `fLP` (flash-loanable LP) tokens. These `fLP` tokens can then be used to execute flash loans.

### `LPFlashLoaner.sol`

This contract is the main entry point for executing flash loans. It takes the address of the `fLP` token, the amount to borrow, and the calldata for the executor contract. It then calls the `flashLP` function on the `fLP` token contract to initiate the loan.

## Getting Started

Before you can use this tool, you need to compile and deploy the smart contracts.

1.  **Compile the contracts**: Use a Solidity compiler (like `solc`) or a development framework (like Hardhat or Foundry) to compile the contracts in the `contracts/` directory.
2.  **Deploy the contracts**: Deploy the `FlashLPWrapper` and `LPFlashLoaner` contracts to your desired Ethereum network. You will need to provide the address of the underlying LP token when deploying the `FlashLPWrapper`.
3.  **Update the client**: Once the contracts are deployed, you need to update the `flashloan/client.py` file with the compiled ABIs and the deployed contract addresses.

## Disclaimer

This is a proof-of-concept implementation and has not been audited. Use at your own risk.