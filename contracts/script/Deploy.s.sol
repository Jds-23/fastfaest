pragma solidity ^0.8.24;

import {FaestAccountFactory} from "../src/FaestAccountFactory.sol";
import {SponsorPaymaster} from "../src/SponsorPaymaster.sol";
import {IStakingRegistry} from "../src/IStakingRegistry.sol";

interface Vm {
    function envAddress(string calldata name) external view returns (address);
    function envUint(string calldata name) external view returns (uint256);
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract Deploy {
    Vm internal constant VM = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    error UnstakeDelayTooLarge(uint256 unstakeDelaySec);

    function run() external returns (FaestAccountFactory factory, SponsorPaymaster paymaster) {
        address owner = VM.envAddress("PAYMASTER_OWNER");
        uint256 maxTransactionCost = VM.envUint("PAYMASTER_MAX_TRANSACTION_COST_WEI");
        uint256 funding = VM.envUint("PAYMASTER_FUNDING_WEI");
        IStakingRegistry stakingRegistry = IStakingRegistry(VM.envAddress("STAKING_REGISTRY"));
        uint256 unstakeDelaySeconds = VM.envUint("UNSTAKE_DELAY_SECONDS");
        if (unstakeDelaySeconds > type(uint32).max) revert UnstakeDelayTooLarge(unstakeDelaySeconds);
        uint32 unstakeDelaySec = uint32(unstakeDelaySeconds);
        uint256 accountStake = VM.envUint("ACCOUNT_STAKE_WEI");
        VM.startBroadcast();
        factory = new FaestAccountFactory(stakingRegistry, unstakeDelaySec, accountStake);
        paymaster = new SponsorPaymaster{value: funding}(owner, maxTransactionCost, stakingRegistry);
        VM.stopBroadcast();
    }
}
