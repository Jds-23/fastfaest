pragma solidity ^0.8.24;

import {HegotaSupport, Devnet, Scope, TxParam} from "@forshtat/hegota-support/contracts/HegotaSupport.sol";

interface IStakingRegistry {
    function addStake(uint32 unstakeDelaySec) external payable;
    function unlockStake() external;
    function withdrawStake(address payable withdrawAddress) external;
}

contract SponsorPaymaster is HegotaSupport(Devnet.ERC8421_WORKSHOP) {
    address public immutable owner;
    uint256 public immutable maxTransactionCost;
    IStakingRegistry public immutable stakingRegistry;

    error OwnerZero();
    error MaxTransactionCostZero();
    error StakingRegistryZero();
    error CallerNotOwner(address caller);
    error TransactionCostExceeded(uint256 cost, uint256 maxCost);
    error WithdrawFailed(address to, uint256 amount);

    constructor(address owner_, uint256 maxTransactionCost_, IStakingRegistry stakingRegistry_) payable {
        if (owner_ == address(0)) revert OwnerZero();
        if (maxTransactionCost_ == 0) revert MaxTransactionCostZero();
        if (address(stakingRegistry_) == address(0)) revert StakingRegistryZero();
        owner = owner_;
        maxTransactionCost = maxTransactionCost_;
        stakingRegistry = stakingRegistry_;
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert CallerNotOwner(msg.sender);
        _;
    }

    fallback() external {
        uint256 cost = txparam(TxParam.MAX_COST);
        if (cost > maxTransactionCost) revert TransactionCostExceeded(cost, maxTransactionCost);
        approve(Scope.PAYMENT);
    }

    function deposit() external payable {}

    function withdraw(address payable to, uint256 amount) external onlyOwner {
        (bool success,) = to.call{value: amount}("");
        if (!success) revert WithdrawFailed(to, amount);
    }

    function addStake(uint32 unstakeDelaySec) external payable onlyOwner {
        stakingRegistry.addStake{value: msg.value}(unstakeDelaySec);
    }

    function unlockStake() external onlyOwner {
        stakingRegistry.unlockStake();
    }

    function withdrawStake(address payable to) external onlyOwner {
        stakingRegistry.withdrawStake(to);
    }
}
