// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IFlashableLP
 * @notice Interface for a flash-loanable LP token.
 * @dev This interface defines the standard for executing atomic flash loans on LP tokens.
 */
interface IFlashableLP {
    /**
     * @notice Executes a flash loan.
     * @param lpAmount The amount of LP tokens to borrow.
     * @param executor The address of the contract that will execute the logic.
     * @param data The calldata to pass to the executor.
     * @dev The executor contract MUST implement an `execute` function that will be called by this function.
     *      The `execute` function must repay the loan plus any fees.
     */
    function flashLP(
        uint256 lpAmount,
        address executor,
        bytes calldata data
    ) external;
}