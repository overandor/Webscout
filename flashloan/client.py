import json
from web3 import Web3

# TODO: Add compiled contract ABIs and contract addresses
LP_FLASH_LOANER_ABI = []
LP_FLASH_LOANER_ADDRESS = "0x..."
FLASH_LP_WRAPPER_ABI = []

class FlashLoanClient:
    def __init__(self, provider_url="http://localhost:8545", private_key=None):
        self.w3 = Web3(Web3.HTTPProvider(provider_url))
        if not self.w3.is_connected():
            raise ConnectionError("Failed to connect to Ethereum node")

        self.account = None
        if private_key:
            self.account = self.w3.eth.account.from_key(private_key)
            self.w3.eth.default_account = self.account.address

        self.loaner_contract = self.w3.eth.contract(
            address=LP_FLASH_LOANER_ADDRESS,
            abi=LP_FLASH_LOANER_ABI
        )

    def get_wrapper_contract(self, wrapper_address):
        return self.w3.eth.contract(
            address=wrapper_address,
            abi=FLASH_LP_WRAPPER_ABI
        )

    def wrap_lp(self, wrapper_address, amount):
        if not self.account:
            raise ValueError("A private key is required to send transactions.")

        wrapper_contract = self.get_wrapper_contract(wrapper_address)
        tx_hash = wrapper_contract.functions.deposit(amount).transact({
            'from': self.account.address,
            'gas': 200000,
            'gasPrice': self.w3.eth.gas_price
        })
        return self.w3.eth.wait_for_transaction_receipt(tx_hash)

    def execute_flash_loan(self, lp_token_address, amount, executor_address, executor_data):
        if not self.account:
            raise ValueError("A private key is required to send transactions.")

        tx_hash = self.loaner_contract.functions.executeFlashLP(
            lp_token_address,
            amount,
            executor_address,
            executor_data
        ).transact({
            'from': self.account.address,
            'gas': 500000, # Higher gas limit for flash loan
            'gasPrice': self.w3.eth.gas_price
        })
        return self.w3.eth.wait_for_transaction_receipt(tx_hash)

    def get_balance(self, wrapper_address, user_address):
        wrapper_contract = self.get_wrapper_contract(wrapper_address)
        return wrapper_contract.functions.balanceOf(user_address).call()