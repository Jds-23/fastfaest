pragma solidity ^0.8.24;

import {FAESTCore} from "./FAESTCore.sol";

library FAEST_EM128f {
    uint256 internal constant PUBLIC_KEY_BYTES = 32;
    uint256 internal constant SIGNATURE_BYTES = 5060;

    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        internal
        pure
        returns (bool)
    {
        return FAESTCore.verify(publicKey, message, signature);
    }

    function verifyMemory(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal
        pure
        returns (bool)
    {
        return FAESTCore.verify(publicKey, message, signature);
    }
}
