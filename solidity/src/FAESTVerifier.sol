pragma solidity ^0.8.24;

import {FAEST_EM128f} from "./FAEST_EM128f.sol";

interface IERC7913SignatureVerifier {
    function verify(bytes calldata key, bytes32 hash, bytes calldata signature) external view returns (bytes4);
}

contract FAESTVerifier is IERC7913SignatureVerifier {
    bytes4 internal constant ERC7913_INVALID = 0xffffffff;

    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        pure
        returns (bool)
    {
        return FAEST_EM128f.verify(publicKey, message, signature);
    }

    function verify(bytes calldata key, bytes32 hash, bytes calldata signature) external pure returns (bytes4) {
        if (FAEST_EM128f.verifyMemory(key, abi.encodePacked(hash), signature)) {
            return IERC7913SignatureVerifier.verify.selector;
        }
        return ERC7913_INVALID;
    }
}
