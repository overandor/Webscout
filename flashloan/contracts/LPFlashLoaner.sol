// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IFlashableLP.sol";

/**
 * @title LPFlashLoaner
 * @notice Executes flash loans on flash-loanable LP tokens.
 * @dev This contract is the main entry point for users to take flash loans.
 */
contract LPFlashLoaner {
    /**
     * @notice Executes a flash loan.
     * @param lpToken The address of the IFlashableLP token contract.
     * @param amount The amount of LP tokens to borrow.
     * @param executor The address of the contract that will execute the logic.
     * @param executorData The calldata to pass to the executor.
     */
    function executeFlashLP(
        IFlashableLP lpToken,
        uint256 amount,
        address executor,
        bytes calldata executorData
    ) external {
        lpToken.flashLP(amount, executor, executorData);
    }
}