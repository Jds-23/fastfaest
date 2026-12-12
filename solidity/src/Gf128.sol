pragma solidity ^0.8.24;

library Gf128 {
    uint256 internal constant BITS = 128;
    uint256 internal constant BYTES = 16;
    uint256 internal constant MASK = (1 << 128) - 1;
    uint256 internal constant GF64_BITS = 64;
    uint256 internal constant GF64_BYTES = 8;
    uint256 internal constant GF64_MASK = (1 << 64) - 1;
    uint256 internal constant WINDOW_BITS = 4;
    uint256 internal constant WINDOW_MASK = 15;
    uint256 internal constant WINDOW_ENTRIES = 16;
    uint256 internal constant BYTE_BITS = 8;
    uint256 internal constant ALPHAS = 7;
    uint256 internal constant BETA_SQUARES = 5;
    uint256 internal constant BETA_CUBES = 4;
    uint256 internal constant SIGMAS = 9;

    function carrylessMultiply(uint256 a, uint256 b, uint256 bits) internal pure returns (uint256 product) {
        assembly ("memory-safe") {
            let table := mload(0x40)
            mstore(table, 0)
            mstore(add(table, 0x20), a)
            for { let entry := 2 } lt(entry, WINDOW_ENTRIES) { entry := add(entry, 2) } {
                let doubled := shl(1, mload(add(table, shl(4, entry))))
                mstore(add(table, shl(5, entry)), doubled)
                mstore(add(table, shl(5, add(entry, 1))), xor(doubled, a))
            }
            for { let shift := 0 } lt(shift, bits) { shift := add(shift, WINDOW_BITS) } {
                let window := and(shr(shift, b), WINDOW_MASK)
                product := xor(product, shl(shift, mload(add(table, shl(5, window)))))
            }
        }
    }

    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 product = carrylessMultiply(a, b, BITS);
        uint256 high = product >> BITS;
        uint256 folded = high ^ (high << 1) ^ (high << 2) ^ (high << 7);
        uint256 overflow = folded >> BITS;
        return (product ^ folded ^ overflow ^ (overflow << 1) ^ (overflow << 2) ^ (overflow << 7)) & MASK;
    }

    function square(uint256 a) internal pure returns (uint256) {
        return mul(a, a);
    }

    function mulGf64(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 product = carrylessMultiply(a, b, GF64_BITS);
        uint256 high = product >> GF64_BITS;
        uint256 folded = high ^ (high << 1) ^ (high << 3) ^ (high << 4);
        uint256 overflow = folded >> GF64_BITS;
        return (product ^ folded ^ overflow ^ (overflow << 1) ^ (overflow << 3) ^ (overflow << 4)) & GF64_MASK;
    }

    function fromLittleEndian(bytes memory data, uint256 offset, uint256 length) internal pure returns (uint256 value) {
        for (uint256 index = 0; index < length; index++) {
            value |= uint256(uint8(data[offset + index])) << (BYTE_BITS * index);
        }
    }

    function fromLittleEndianCalldata(bytes calldata data, uint256 offset, uint256 length)
        internal
        pure
        returns (uint256 value)
    {
        for (uint256 index = 0; index < length; index++) {
            value |= uint256(uint8(data[offset + index])) << (BYTE_BITS * index);
        }
    }

    function toLittleEndian(uint256 value, bytes memory data, uint256 offset, uint256 length) internal pure {
        for (uint256 index = 0; index < length; index++) {
            data[offset + index] = bytes1(uint8(value >> (BYTE_BITS * index)));
        }
    }

    function alphas() internal pure returns (uint256[ALPHAS] memory) {
        return [
            uint256(0x053d8555a9979a1ca13fe8ac5560ce0d),
            0x4cf4b7439cbfbb84ec7759ca3488aee1,
            0x35ad604f7d51d2c6bfcf02ae363946a8,
            0x0dcb364640a222fe6b8330483c2e9849,
            0x549810e11a88dea5252b49277b1b82b4,
            0xd681a5686c0c1f75c72bf2ef2521ff22,
            0x0950311a4fb78fe07a7a8e94e136f9bc
        ];
    }

    function betaSquares() internal pure returns (uint256[BETA_SQUARES] memory) {
        return [
            uint256(0xdb4a932e2cae3d8baca8c2a7190f676b),
            0x500317bd159d73bb34d2f7fba603e341,
            0xf210539fd8dd2772cbc26e38bdbd6c62,
            0x7959d70ce1ee694253b85b6402b1e849,
            0xdb4a932e2cae3d8baca8c2a7190f676b
        ];
    }

    function betaCubes() internal pure returns (uint256[BETA_CUBES] memory) {
        return [
            uint256(0x7959d70ce1ee694253b85b6402b1e849),
            0xdb4a932e2cae3d8baca8c2a7190f676b,
            0x500317bd159d73bb34d2f7fba603e341,
            0xf210539fd8dd2772cbc26e38bdbd6c62
        ];
    }

    function sigmas() internal pure returns (uint256[SIGMAS] memory) {
        return [
            uint256(0x4cf4b7439cbfbb84ec7759ca3488aee0),
            0x35ad604f7d51d2c6bfcf02ae363946a9,
            0xb32fd29a04c0be084c3607bab51b5aca,
            0x186ca7a286376521c95c10ed4f932c54,
            0xca760596e52ed74a1f8e5cdeb7aab282,
            0x00000000000000000000000000000001,
            0x1cf7a0fe8922c83fd8a5ae31928b4da1,
            0x7534634307ce7cbe88fd3d5cb6e7dff9,
            0x872430dcdf135bcc433f53640b5ab39a
        ];
    }

    function sigmaSquares() internal pure returns (uint256[SIGMAS] memory) {
        return [
            uint256(0x0dcb364640a222fe6b8330483c2e9848),
            0xd681a5686c0c1f75c72bf2ef2521ff23,
            0x49c93216352821984d48b16661e860ed,
            0xf68b54c3d7c88a6cda3bd0e460a50d97,
            0x9283a13819861c13e1e073c178e70787,
            0x00000000000000000000000000000001,
            0xffdb65d9987f058ca0415e708193f42a,
            0xa3b5c62b6bc263cb4fd6cfb393c620db,
            0xdaec11278a2c0a891c6e94d79177c893
        ];
    }

    function byteCombine(uint256[BYTE_BITS] memory bits) internal pure returns (uint256 combined) {
        uint256[ALPHAS] memory alpha = alphas();
        combined = bits[0];
        for (uint256 index = 1; index < BYTE_BITS; index++) {
            combined ^= mul(alpha[index - 1], bits[index]);
        }
    }

    function byteCombineBits(uint256 value) internal pure returns (uint256 combined) {
        uint256[ALPHAS] memory alpha = alphas();
        combined = value & 1;
        for (uint256 index = 1; index < BYTE_BITS; index++) {
            if ((value >> index) & 1 == 1) {
                combined ^= alpha[index - 1];
            }
        }
    }

    function squareByte(uint256[BYTE_BITS] memory x) internal pure returns (uint256[BYTE_BITS] memory squared) {
        squared[0] = x[0] ^ x[4] ^ x[6];
        squared[2] = x[1] ^ x[5];
        squared[4] = x[2] ^ x[4] ^ x[7];
        squared[5] = x[5] ^ x[6];
        squared[6] = x[3] ^ x[5];
        squared[7] = x[6] ^ x[7];
        squared[1] = x[4] ^ squared[7];
        squared[3] = x[5] ^ squared[1];
    }

    function byteCombineSquared(uint256[BYTE_BITS] memory bits) internal pure returns (uint256) {
        return byteCombine(squareByte(bits));
    }
}
