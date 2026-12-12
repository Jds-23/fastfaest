pragma solidity ^0.8.24;

import {FaestAccount} from "./FaestAccount.sol";
import {IStakingRegistry} from "./IStakingRegistry.sol";

contract FaestAccountFactory {
    bytes1 internal constant CREATE2_PREFIX = 0xff;

    IStakingRegistry public immutable stakingRegistry;
    uint32 public immutable unstakeDelaySec;
    uint256 public immutable accountStake;

    event AccountCreated(address indexed account, bytes32 indexed publicKey);

    error StakingRegistryZero();
    error UnstakeDelayZero();
    error AccountStakeZero();
    error ValueBelowStake(uint256 value, uint256 stake);
    error AccountExists(address account);
    error AccountAddressMismatch(address expected, address actual);

    constructor(IStakingRegistry stakingRegistry_, uint32 unstakeDelaySec_, uint256 accountStake_) {
        if (address(stakingRegistry_) == address(0)) revert StakingRegistryZero();
        if (unstakeDelaySec_ == 0) revert UnstakeDelayZero();
        if (accountStake_ == 0) revert AccountStakeZero();
        stakingRegistry = stakingRegistry_;
        unstakeDelaySec = unstakeDelaySec_;
        accountStake = accountStake_;
    }

    function createAccount(bytes32 publicKey) external payable returns (FaestAccount account) {
        if (msg.value < accountStake) revert ValueBelowStake(msg.value, accountStake);
        address expected = addressOf(publicKey);
        if (expected.code.length != 0) revert AccountExists(expected);
        account = new FaestAccount{salt: publicKey, value: msg.value}(
            publicKey, stakingRegistry, unstakeDelaySec, accountStake
        );
        if (address(account) != expected) revert AccountAddressMismatch(expected, address(account));
        emit AccountCreated(address(account), publicKey);
    }

    function addressOf(bytes32 publicKey) public view returns (address) {
        bytes32 initCodeHash = keccak256(
            abi.encodePacked(
                type(FaestAccount).creationCode, abi.encode(publicKey, stakingRegistry, unstakeDelaySec, accountStake)
            )
        );
        return
            address(
                uint160(uint256(keccak256(abi.encodePacked(CREATE2_PREFIX, address(this), publicKey, initCodeHash))))
            );
    }
}
