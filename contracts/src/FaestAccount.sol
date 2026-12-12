pragma solidity ^0.8.24;

import {
    HegotaSupport,
    Devnet,
    Scope,
    TxParam,
    FrameParam,
    SigParam
} from "@forshtat/hegota-support/contracts/HegotaSupport.sol";
import {IStakingRegistry} from "./IStakingRegistry.sol";

contract FaestAccount is HegotaSupport(Devnet.ERC8421_WORKSHOP) {
    struct Call {
        address target;
        uint256 value;
        bytes data;
    }

    address internal constant FAEST_VERIFY = 0x00000000000000000000000000000000000001fa;
    uint256 internal constant FAEST_VERIFY_GAS = 340_000;
    uint256 internal constant FAEST_VERIFY_OUTPUT_BYTES = 32;
    uint256 internal constant FAEST_VERIFY_VALID = 1;
    uint256 internal constant SIGNATURE_BYTES = 5060;
    uint256 internal constant SIGNATURE_INDEX = 0;
    uint256 internal constant SIG_SCHEME_ARBITRARY = 0;
    uint256 internal constant BATCH_CALLS_MAX = 32;
    bytes4 internal constant ERC1271_VALID = 0x1626ba7e;
    bytes4 internal constant ERC1271_INVALID = 0xffffffff;

    bytes32 public immutable publicKey;

    error PublicKeyZero();
    error StakingRegistryZero();
    error UnstakeDelayZero();
    error StakeZero();
    error SignatureSchemeNotArbitrary(uint256 scheme);
    error SignatureLengthInvalid(uint256 length);
    error SignatureInvalid();
    error ScopeNotExecution(uint256 scope);
    error CallerNotSelf(address caller);
    error BatchEmpty();
    error BatchTooLong(uint256 length);
    error CallFailed(uint256 index, bytes reason);

    constructor(bytes32 publicKey_, IStakingRegistry stakingRegistry_, uint32 unstakeDelaySec_, uint256 stake_)
        payable {
        if (publicKey_ == bytes32(0)) revert PublicKeyZero();
        if (address(stakingRegistry_) == address(0)) revert StakingRegistryZero();
        if (unstakeDelaySec_ == 0) revert UnstakeDelayZero();
        if (stake_ == 0) revert StakeZero();
        publicKey = publicKey_;
        stakingRegistry_.addStake{value: stake_}(unstakeDelaySec_);
    }

    fallback() external {
        uint256 scheme = sigparam(SIGNATURE_INDEX, SigParam.SCHEME);
        if (scheme != SIG_SCHEME_ARBITRARY) revert SignatureSchemeNotArbitrary(scheme);
        uint256 length = sigparam(SIGNATURE_INDEX, SigParam.SIGNATURE_LENGTH);
        if (length != SIGNATURE_BYTES) revert SignatureLengthInvalid(length);
        bytes32 sigHash = bytes32(txparam(TxParam.SIG_HASH));
        bytes memory signature = sigdatacopy(0, SIGNATURE_BYTES, SIGNATURE_INDEX);
        if (!_verify(sigHash, signature)) revert SignatureInvalid();
        uint256 scope = frameparam(txparam(TxParam.CURRENT_FRAME_INDEX), FrameParam.ALLOWED_SCOPE);
        if (scope != uint256(Scope.EXECUTION) && scope != uint256(Scope.EXECUTION_AND_PAYMENT)) {
            revert ScopeNotExecution(scope);
        }
        approve(Scope(scope));
    }

    function execute(address target, uint256 value, bytes calldata data) external {
        if (msg.sender != address(this)) revert CallerNotSelf(msg.sender);
        _call(0, target, value, data);
    }

    function executeBatch(Call[] calldata calls) external {
        if (msg.sender != address(this)) revert CallerNotSelf(msg.sender);
        if (calls.length == 0) revert BatchEmpty();
        if (calls.length > BATCH_CALLS_MAX) revert BatchTooLong(calls.length);
        for (uint256 index = 0; index < calls.length; index++) {
            _call(index, calls[index].target, calls[index].value, calls[index].data);
        }
    }

    function isValidSignature(bytes32 hash, bytes calldata signature) external view returns (bytes4) {
        if (signature.length != SIGNATURE_BYTES) return ERC1271_INVALID;
        if (!_verify(hash, signature)) return ERC1271_INVALID;
        return ERC1271_VALID;
    }

    function _call(uint256 index, address target, uint256 value, bytes calldata data) internal {
        (bool success, bytes memory reason) = target.call{value: value}(data);
        if (!success) revert CallFailed(index, reason);
    }

    function _verify(bytes32 message, bytes memory signature) internal view returns (bool) {
        assert(signature.length == SIGNATURE_BYTES);
        (bool success, bytes memory output) =
            FAEST_VERIFY.staticcall{gas: FAEST_VERIFY_GAS}(abi.encodePacked(publicKey, message, signature));
        if (!success) return false;
        if (output.length != FAEST_VERIFY_OUTPUT_BYTES) return false;
        return abi.decode(output, (uint256)) == FAEST_VERIFY_VALID;
    }
}
