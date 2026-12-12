pragma solidity ^0.8.24;

import {FAESTCore} from "../src/FAESTCore.sol";
import {FAESTReference} from "../src/FAESTReference.sol";
import {FAESTCorePhases} from "./FAESTCorePhases.sol";
import {FAESTCoreProfile} from "./FAESTCoreProfile.sol";

interface Vm {
    function readFile(string calldata path) external view returns (string memory);
    function keyExistsJson(string calldata json, string calldata key) external view returns (bool);
    function parseJsonString(string calldata json, string calldata key) external pure returns (string memory);
    function parseBytes(string calldata value) external pure returns (bytes memory);
    function toString(uint256 value) external pure returns (string memory);
}

uint256 constant PHASE_MARKS = 11;
uint256 constant PROFILE_SLOTS = 12;

contract Harness {
    function verifyReference(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        view
        returns (bool valid, uint256 gasUsed)
    {
        gasUsed = gasleft();
        valid = FAESTReference.verify(publicKey, message, signature);
        gasUsed -= gasleft();
    }

    function verifyCore(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        view
        returns (bool valid, uint256 gasUsed)
    {
        gasUsed = gasleft();
        valid = FAESTCore.verify(publicKey, message, signature);
        gasUsed -= gasleft();
    }
}

contract Phases {
    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        returns (bool valid, uint256[PHASE_MARKS] memory marks)
    {
        assembly ("memory-safe") {
            for { let slot := 0 } lt(slot, PHASE_MARKS) { slot := add(slot, 1) } { tstore(slot, 0) }
        }
        valid = FAESTCorePhases.verify(publicKey, message, signature);
        assembly ("memory-safe") {
            for { let slot := 0 } lt(slot, PHASE_MARKS) { slot := add(slot, 1) } {
                mstore(add(marks, shl(5, slot)), tload(slot))
            }
        }
    }
}

contract Profile {
    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        returns (bool valid, uint256[PROFILE_SLOTS] memory slots)
    {
        assembly ("memory-safe") {
            for { let slot := 0 } lt(slot, PROFILE_SLOTS) { slot := add(slot, 1) } { tstore(slot, 0) }
        }
        valid = FAESTCoreProfile.verify(publicKey, message, signature);
        assembly ("memory-safe") {
            for { let slot := 0 } lt(slot, PROFILE_SLOTS) { slot := add(slot, 1) } {
                mstore(add(slots, shl(5, slot)), tload(slot))
            }
        }
    }
}

contract Gas {
    Vm internal constant VM = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal constant CONSOLE = 0x000000000000000000636F6e736F6c652e6c6f67;
    string internal constant FIXTURES = "../vectors/fixtures/em128f.json";
    uint256 internal constant MAX_FIXTURES = 64;
    uint256 internal constant PROFILED_FIXTURE = 0;
    bytes4 internal constant VERIFY_SELECTOR = bytes4(keccak256("verify(bytes,bytes,bytes)"));

    Harness internal harness;
    Phases internal phases;
    Profile internal profiler;

    function log(string memory text) internal view {
        (bool logged,) = CONSOLE.staticcall(abi.encodeWithSignature("log(string)", text));
        if (!logged) {
            revert("console unavailable");
        }
    }

    function record(string memory key, uint256 index, uint256 value) internal view {
        log(string.concat("gas ", key, " ", VM.toString(index), " ", VM.toString(value)));
    }

    function field(string memory json, uint256 index, string memory name) internal pure returns (bytes memory) {
        string memory key = string.concat(".[", VM.toString(index), "].", name);
        return VM.parseBytes(VM.parseJsonString(json, key));
    }

    function calldataBytes(bytes memory publicKey, bytes memory message, bytes memory signature)
        internal
        view
        returns (uint256 zero, uint256 nonzero)
    {
        bytes memory data = abi.encodeWithSelector(VERIFY_SELECTOR, publicKey, message, signature);
        for (uint256 index = 0; index < data.length; index++) {
            if (data[index] == 0) {
                zero++;
            } else {
                nonzero++;
            }
        }
        record("calldata_zero_bytes", 0, zero);
        record("calldata_nonzero_bytes", 0, nonzero);
    }

    function measure(uint256 index, bytes memory publicKey, bytes memory message, bytes memory signature)
        internal
        view
    {
        (bool referenceValid, uint256 referenceGas) = harness.verifyReference(publicKey, message, signature);
        (bool coreValid, uint256 coreGas) = harness.verifyCore(publicKey, message, signature);
        if (!referenceValid) {
            revert("reference rejected fixture");
        }
        if (!coreValid) {
            revert("core rejected fixture");
        }
        record("reference", index, referenceGas);
        record("core", index, coreGas);
    }

    function profile(bytes memory publicKey, bytes memory message, bytes memory signature) internal {
        (bool phasesValid, uint256[PHASE_MARKS] memory marks) = phases.verify(publicKey, message, signature);
        if (!phasesValid) {
            revert("phases rejected fixture");
        }
        for (uint256 mark = 0; mark < PHASE_MARKS; mark++) {
            record("mark", mark, marks[mark]);
        }
        (bool profileValid, uint256[PROFILE_SLOTS] memory slots) = profiler.verify(publicKey, message, signature);
        if (!profileValid) {
            revert("profile rejected fixture");
        }
        for (uint256 slot = 0; slot < PROFILE_SLOTS; slot++) {
            record("profile", slot, slots[slot]);
        }
    }

    function run() external {
        harness = new Harness();
        phases = new Phases();
        profiler = new Profile();
        string memory json = VM.readFile(FIXTURES);
        uint256 count = 0;
        for (; count < MAX_FIXTURES; count++) {
            if (!VM.keyExistsJson(json, string.concat(".[", VM.toString(count), "]"))) {
                break;
            }
            measure(
                count, field(json, count, "publicKey"), field(json, count, "message"), field(json, count, "signature")
            );
        }
        if (count == 0) {
            revert("no fixtures");
        }
        bytes memory publicKey = field(json, PROFILED_FIXTURE, "publicKey");
        bytes memory message = field(json, PROFILED_FIXTURE, "message");
        bytes memory signature = field(json, PROFILED_FIXTURE, "signature");
        calldataBytes(publicKey, message, signature);
        profile(publicKey, message, signature);
    }
}
