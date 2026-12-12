pragma solidity ^0.8.24;

import {FaestAccount} from "./FaestAccount.sol";

contract FaestAccountFactory {
    bytes1 internal constant CREATE2_PREFIX = 0xff;

    event AccountCreated(address indexed account, bytes32 indexed publicKey);

    error AccountExists(address account);
    error AccountAddressMismatch(address expected, address actual);

    function createAccount(bytes32 publicKey) external payable returns (FaestAccount account) {
        address expected = addressOf(publicKey);
        if (expected.code.length != 0) revert AccountExists(expected);
        account = new FaestAccount{salt: publicKey, value: msg.value}(publicKey);
        if (address(account) != expected) revert AccountAddressMismatch(expected, address(account));
        emit AccountCreated(address(account), publicKey);
    }

    function addressOf(bytes32 publicKey) public view returns (address) {
        bytes32 initCodeHash = keccak256(abi.encodePacked(type(FaestAccount).creationCode, abi.encode(publicKey)));
        return
            address(
                uint160(uint256(keccak256(abi.encodePacked(CREATE2_PREFIX, address(this), publicKey, initCodeHash))))
            );
    }
}
