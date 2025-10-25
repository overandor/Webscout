import argparse
import os
from flashloan.client import FlashLoanClient

def main():
    parser = argparse.ArgumentParser(description="Flash Loan CLI")
    parser.add_argument("--provider", default="http://localhost:8545", help="Ethereum node provider URL")
    parser.add_argument("--private-key", help="Private key for signing transactions", default=os.environ.get("PRIVATE_KEY"))

    subparsers = parser.add_subparsers(dest="command", required=True)

    # Wrap LP command
    wrap_parser = subparsers.add_parser("wrap-lp", help="Wrap LP tokens")
    wrap_parser.add_argument("--wrapper-address", required=True, help="Address of the FlashLPWrapper contract")
    wrap_parser.add_argument("--amount", required=True, type=int, help="Amount of LP tokens to wrap")

    # Flash loan command
    loan_parser = subparsers.add_parser("flash-loan", help="Execute a flash loan")
    loan_parser.add_argument("--lp-token-address", required=True, help="Address of the IFlashableLP token")
    loan_parser.add_argument("--amount", required=True, type=int, help="Amount to borrow")
    loan_parser.add_argument("--executor-address", required=True, help="Address of the executor contract")
    loan_parser.add_argument("--executor-data", required=True, help="Hex data for the executor call")

    # Get balance command
    balance_parser = subparsers.add_parser("get-balance", help="Get fLP token balance")
    balance_parser.add_argument("--wrapper-address", required=True, help="Address of the FlashLPWrapper contract")
    balance_parser.add_argument("--user-address", required=True, help="Address of the user")

    args = parser.parse_args()

    client = FlashLoanClient(provider_url=args.provider, private_key=args.private_key)

    if args.command == "wrap-lp":
        receipt = client.wrap_lp(args.wrapper_address, args.amount)
        print(f"Transaction successful. Receipt: {receipt.transactionHash.hex()}")
    elif args.command == "flash-loan":
        receipt = client.execute_flash_loan(args.lp_token_address, args.amount, args.executor_address, args.executor_data)
        print(f"Transaction successful. Receipt: {receipt.transactionHash.hex()}")
    elif args.command == "get-balance":
        balance = client.get_balance(args.wrapper_address, args.user_address)
        print(f"Balance: {balance}")

if __name__ == "__main__":
    main()