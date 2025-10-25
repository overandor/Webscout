// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IFlashableLP.sol";
import "./IERC20.sol";

/**
 * @title FlashLPWrapper
 * @notice A wrapper for standard LP tokens to make them flash-loanable.
 * @dev This contract holds the underlying LP tokens and mints a wrapped version that implements IFlashableLP.
 */
contract FlashLPWrapper is IFlashableLP, IERC20 {
    string public name = "Flashable LP Token";
    string public symbol = "fLP";
    uint8 public decimals = 18;
    uint256 public override totalSupply;

    mapping(address => uint256) public override balanceOf;
    mapping(address => mapping(address => uint256)) public override allowance;

    IERC20 public underlying;

    constructor(address _underlying) {
        underlying = IERC20(_underlying);
    }

    /**
     * @notice Deposits underlying LP tokens and mints fLP tokens.
     * @param amount The amount of underlying tokens to deposit.
     */
    function deposit(uint256 amount) external {
        require(amount > 0, "Deposit amount must be greater than 0");
        underlying.transferFrom(msg.sender, address(this), amount);
        balanceOf[msg.sender] += amount;
        totalSupply += amount;
        emit Transfer(address(0), msg.sender, amount);
    }

    /**
     * @notice Withdraws underlying LP tokens by burning fLP tokens.
     * @param amount The amount of fLP tokens to burn.
     */
    function withdraw(uint256 amount) external {
        require(amount > 0, "Withdraw amount must be greater than 0");
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        balanceOf[msg.sender] -= amount;
        totalSupply -= amount;
        underlying.transfer(msg.sender, amount);
        emit Transfer(msg.sender, address(0), amount);
    }

    function transfer(address recipient, uint256 amount) external override returns (bool) {
        require(balanceOf[msg.sender] >= amount, "ERC20: transfer amount exceeds balance");
        balanceOf[msg.sender] -= amount;
        balanceOf[recipient] += amount;
        emit Transfer(msg.sender, recipient, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address sender, address recipient, uint256 amount) external override returns (bool) {
        require(allowance[sender][msg.sender] >= amount, "ERC20: transfer amount exceeds allowance");
        allowance[sender][msg.sender] -= amount;
        balanceOf[sender] -= amount;
        balanceOf[recipient] += amount;
        emit Transfer(sender, recipient, amount);
        return true;
    }

    /**
     * @notice Executes a flash loan.
     * @param lpAmount The amount of LP tokens to borrow.
     * @param executor The address of the contract that will execute the logic.
     * @param data The calldata to pass to the executor.
     */
    function flashLP(uint256 lpAmount, address executor, bytes calldata data) external override {
        require(lpAmount > 0, "Flash loan amount must be greater than 0");
        uint256 balanceBefore = underlying.balanceOf(address(this));
        require(balanceBefore >= lpAmount, "Insufficient liquidity for flash loan");

        underlying.transfer(executor, lpAmount);

        // Call the executor contract
        (bool success, ) = executor.call(data);
        require(success, "Flash loan execution failed");

        uint256 balanceAfter = underlying.balanceOf(address(this));
        require(balanceAfter >= balanceBefore, "Flash loan not repaid");
    }
}