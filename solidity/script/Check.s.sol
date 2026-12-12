pragma solidity ^0.8.24;

import {FAESTCore} from "../src/FAESTCore.sol";
import {FAESTReference} from "../src/FAESTReference.sol";
import {FAESTVerifier, IERC7913SignatureVerifier} from "../src/FAESTVerifier.sol";

interface Vm {
    function readFile(string calldata path) external view returns (string memory);
    function keyExistsJson(string calldata json, string calldata key) external view returns (bool);
    function parseJsonString(string calldata json, string calldata key) external pure returns (string memory);
    function parseBytes(string calldata value) external pure returns (bytes memory);
    function toString(uint256 value) external pure returns (string memory);
}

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

contract Check {
    Vm internal constant VM = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal constant CONSOLE = 0x000000000000000000636F6e736F6c652e6c6f67;
    string internal constant FIXTURES = "../vectors/fixtures/em128f.json";
    uint256 internal constant MAX_FIXTURES = 64;
    uint256 internal constant SIGNATURE_MUTATION_OFFSET = 1000;
    uint256 internal constant SIGNATURE_GRIND_OFFSET = 5039;
    uint256 internal constant PUBLIC_KEY_MUTATION_OFFSET = 20;
    bytes1 internal constant FLIP = 0x01;

    Harness internal harness;
    FAESTVerifier internal verifier;

    function log(string memory text) internal view {
        (bool logged,) = CONSOLE.staticcall(abi.encodeWithSignature("log(string)", text));
        if (!logged) {
            revert("console unavailable");
        }
    }

    function field(string memory json, uint256 index, string memory name) internal pure returns (bytes memory) {
        string memory key = string.concat(".[", VM.toString(index), "].", name);
        return VM.parseBytes(VM.parseJsonString(json, key));
    }

    function expect(
        string memory label,
        bytes memory publicKey,
        bytes memory message,
        bytes memory signature,
        bool expected
    ) internal view {
        (bool referenceValid, uint256 referenceGas) = harness.verifyReference(publicKey, message, signature);
        (bool coreValid, uint256 coreGas) = harness.verifyCore(publicKey, message, signature);
        if (referenceValid != expected) {
            revert(string.concat(label, ": reference mismatch"));
        }
        if (coreValid != expected) {
            revert(string.concat(label, ": core mismatch"));
        }
        log(string.concat(label, " reference ", VM.toString(referenceGas), " core ", VM.toString(coreGas)));
    }

    function truncated(bytes memory data, uint256 length) internal pure returns (bytes memory result) {
        result = new bytes(length);
        for (uint256 index = 0; index < length && index < data.length; index++) {
            result[index] = data[index];
        }
    }

    function checkFixture(uint256 index, bytes memory publicKey, bytes memory message, bytes memory signature)
        internal
        view
    {
        string memory label = string.concat("fixture ", VM.toString(index));
        expect(string.concat(label, " valid"), publicKey, message, signature, true);
        if (!verifier.verify(publicKey, message, signature)) {
            revert(string.concat(label, ": verifier rejected"));
        }
        if (verifier.verify(publicKey, keccak256(message), signature) != bytes4(0xffffffff)) {
            revert(string.concat(label, ": erc7913 accepted"));
        }
        signature[SIGNATURE_MUTATION_OFFSET] ^= FLIP;
        expect(string.concat(label, " signature mutated"), publicKey, message, signature, false);
        signature[SIGNATURE_MUTATION_OFFSET] ^= FLIP;
        signature[SIGNATURE_GRIND_OFFSET] ^= FLIP;
        expect(string.concat(label, " grind mutated"), publicKey, message, signature, false);
        signature[SIGNATURE_GRIND_OFFSET] ^= FLIP;
        message[message.length - 1] ^= FLIP;
        expect(string.concat(label, " message mutated"), publicKey, message, signature, false);
        message[message.length - 1] ^= FLIP;
        publicKey[PUBLIC_KEY_MUTATION_OFFSET] ^= FLIP;
        expect(string.concat(label, " public key mutated"), publicKey, message, signature, false);
        publicKey[PUBLIC_KEY_MUTATION_OFFSET] ^= FLIP;
        expect(
            string.concat(label, " short signature"),
            publicKey,
            message,
            truncated(signature, signature.length - 1),
            false
        );
        expect(
            string.concat(label, " long signature"),
            publicKey,
            message,
            truncated(signature, signature.length + 1),
            false
        );
        expect(
            string.concat(label, " short public key"),
            truncated(publicKey, publicKey.length - 1),
            message,
            signature,
            false
        );
        expect(
            string.concat(label, " long public key"),
            truncated(publicKey, publicKey.length + 1),
            message,
            signature,
            false
        );
    }

    function run() external {
        harness = new Harness();
        verifier = new FAESTVerifier();
        string memory json = VM.readFile(FIXTURES);
        uint256 count = 0;
        for (; count < MAX_FIXTURES; count++) {
            if (!VM.keyExistsJson(json, string.concat(".[", VM.toString(count), "]"))) {
                break;
            }
            checkFixture(
                count, field(json, count, "publicKey"), field(json, count, "message"), field(json, count, "signature")
            );
        }
        if (count == 0) {
            revert("no fixtures");
        }
        expect("empty inputs", "", "", "", false);
        log(string.concat("solidity: ", VM.toString(count), " fixtures checked"));
    }
}
