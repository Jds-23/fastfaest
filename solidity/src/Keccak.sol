pragma solidity ^0.8.24;

library Keccak {
    uint256 internal constant LANES = 25;
    uint256 internal constant ROUNDS = 24;
    uint256 internal constant SPONGE_WORDS = 2 * LANES + ROUNDS;
    uint256 internal constant LANE_BYTES = 8;
    uint256 internal constant SHAKE128_RATE_BYTES = 168;
    uint256 internal constant SHAKE128_RATE_LANES = SHAKE128_RATE_BYTES / LANE_BYTES;
    uint8 internal constant SHAKE_PADDING = 0x1f;
    uint8 internal constant PADDING_LAST_BIT = 0x80;

    function roundConstants() private pure returns (uint64[ROUNDS] memory) {
        return [
            0x0000000000000001,
            0x0000000000008082,
            0x800000000000808A,
            0x8000000080008000,
            0x000000000000808B,
            0x0000000080000001,
            0x8000000080008081,
            0x8000000000008009,
            0x000000000000008A,
            0x0000000000000088,
            0x0000000080008009,
            0x000000008000000A,
            0x000000008000808B,
            0x800000000000008B,
            0x8000000000008089,
            0x8000000000008003,
            0x8000000000008002,
            0x8000000000000080,
            0x000000000000800A,
            0x800000008000000A,
            0x8000000080008081,
            0x8000000000008080,
            0x0000000080000001,
            0x8000000080008008
        ];
    }

    function newSponge() internal pure returns (uint256[SPONGE_WORDS] memory sponge) {
        uint64[ROUNDS] memory constants = roundConstants();
        for (uint256 round = 0; round < ROUNDS; round++) {
            sponge[2 * LANES + round] = constants[round];
        }
    }

    function permute(uint256[SPONGE_WORDS] memory sponge) internal pure {
        assembly ("memory-safe") {
            function keccakF1600(state) {
                let end := add(state, 2368)
                for { let constant := add(state, 1600) } lt(constant, end) { constant := add(constant, 64) } {
                    {
                        let d0, d1, d2, d3, d4
                        {
                            let c0 := xor(xor(mload(state), mload(add(state, 160))), mload(add(state, 320)))
                            c0 := xor(xor(c0, mload(add(state, 480))), mload(add(state, 640)))
                            let c1 := xor(xor(mload(add(state, 32)), mload(add(state, 192))), mload(add(state, 352)))
                            c1 := xor(xor(c1, mload(add(state, 512))), mload(add(state, 672)))
                            let c2 := xor(xor(mload(add(state, 64)), mload(add(state, 224))), mload(add(state, 384)))
                            c2 := xor(xor(c2, mload(add(state, 544))), mload(add(state, 704)))
                            let c3 := xor(xor(mload(add(state, 96)), mload(add(state, 256))), mload(add(state, 416)))
                            c3 := xor(xor(c3, mload(add(state, 576))), mload(add(state, 736)))
                            let c4 := xor(xor(mload(add(state, 128)), mload(add(state, 288))), mload(add(state, 448)))
                            c4 := xor(xor(c4, mload(add(state, 608))), mload(add(state, 768)))
                            d0 := xor(c4, or(and(shl(1, c1), 0xffffffffffffffff), shr(63, c1)))
                            d1 := xor(c0, or(and(shl(1, c2), 0xffffffffffffffff), shr(63, c2)))
                            d2 := xor(c1, or(and(shl(1, c3), 0xffffffffffffffff), shr(63, c3)))
                            d3 := xor(c2, or(and(shl(1, c4), 0xffffffffffffffff), shr(63, c4)))
                            d4 := xor(c3, or(and(shl(1, c0), 0xffffffffffffffff), shr(63, c0)))
                        }
                        {
                            let b0
                            {
                                b0 := xor(mload(state), d0)
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 192)), d1)
                                b1 := or(and(shl(44, v), 0xffffffffffffffff), shr(20, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 384)), d2)
                                b2 := or(and(shl(43, v), 0xffffffffffffffff), shr(21, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 576)), d3)
                                b3 := or(and(shl(21, v), 0xffffffffffffffff), shr(43, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 768)), d4)
                                b4 := or(and(shl(14, v), 0xffffffffffffffff), shr(50, v))
                            }
                            mstore(add(state, 800), xor(xor(b0, and(not(b1), b2)), mload(constant)))
                            mstore(add(state, 832), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 864), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 896), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 928), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 96)), d3)
                                b0 := or(and(shl(28, v), 0xffffffffffffffff), shr(36, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 288)), d4)
                                b1 := or(and(shl(20, v), 0xffffffffffffffff), shr(44, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 320)), d0)
                                b2 := or(and(shl(3, v), 0xffffffffffffffff), shr(61, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 512)), d1)
                                b3 := or(and(shl(45, v), 0xffffffffffffffff), shr(19, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 704)), d2)
                                b4 := or(and(shl(61, v), 0xffffffffffffffff), shr(3, v))
                            }
                            mstore(add(state, 960), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 992), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 1024), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 1056), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 1088), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 32)), d1)
                                b0 := or(and(shl(1, v), 0xffffffffffffffff), shr(63, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 224)), d2)
                                b1 := or(and(shl(6, v), 0xffffffffffffffff), shr(58, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 416)), d3)
                                b2 := or(and(shl(25, v), 0xffffffffffffffff), shr(39, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 608)), d4)
                                b3 := or(and(shl(8, v), 0xffffffffffffffff), shr(56, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 640)), d0)
                                b4 := or(and(shl(18, v), 0xffffffffffffffff), shr(46, v))
                            }
                            mstore(add(state, 1120), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 1152), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 1184), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 1216), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 1248), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 128)), d4)
                                b0 := or(and(shl(27, v), 0xffffffffffffffff), shr(37, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 160)), d0)
                                b1 := or(and(shl(36, v), 0xffffffffffffffff), shr(28, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 352)), d1)
                                b2 := or(and(shl(10, v), 0xffffffffffffffff), shr(54, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 544)), d2)
                                b3 := or(and(shl(15, v), 0xffffffffffffffff), shr(49, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 736)), d3)
                                b4 := or(and(shl(56, v), 0xffffffffffffffff), shr(8, v))
                            }
                            mstore(add(state, 1280), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 1312), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 1344), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 1376), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 1408), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 64)), d2)
                                b0 := or(and(shl(62, v), 0xffffffffffffffff), shr(2, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 256)), d3)
                                b1 := or(and(shl(55, v), 0xffffffffffffffff), shr(9, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 448)), d4)
                                b2 := or(and(shl(39, v), 0xffffffffffffffff), shr(25, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 480)), d0)
                                b3 := or(and(shl(41, v), 0xffffffffffffffff), shr(23, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 672)), d1)
                                b4 := or(and(shl(2, v), 0xffffffffffffffff), shr(62, v))
                            }
                            mstore(add(state, 1440), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 1472), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 1504), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 1536), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 1568), xor(b4, and(not(b0), b1)))
                        }
                    }
                    {
                        let d0, d1, d2, d3, d4
                        {
                            let c0 := xor(xor(mload(add(state, 800)), mload(add(state, 960))), mload(add(state, 1120)))
                            c0 := xor(xor(c0, mload(add(state, 1280))), mload(add(state, 1440)))
                            let c1 := xor(xor(mload(add(state, 832)), mload(add(state, 992))), mload(add(state, 1152)))
                            c1 := xor(xor(c1, mload(add(state, 1312))), mload(add(state, 1472)))
                            let c2 := xor(xor(mload(add(state, 864)), mload(add(state, 1024))), mload(add(state, 1184)))
                            c2 := xor(xor(c2, mload(add(state, 1344))), mload(add(state, 1504)))
                            let c3 := xor(xor(mload(add(state, 896)), mload(add(state, 1056))), mload(add(state, 1216)))
                            c3 := xor(xor(c3, mload(add(state, 1376))), mload(add(state, 1536)))
                            let c4 := xor(xor(mload(add(state, 928)), mload(add(state, 1088))), mload(add(state, 1248)))
                            c4 := xor(xor(c4, mload(add(state, 1408))), mload(add(state, 1568)))
                            d0 := xor(c4, or(and(shl(1, c1), 0xffffffffffffffff), shr(63, c1)))
                            d1 := xor(c0, or(and(shl(1, c2), 0xffffffffffffffff), shr(63, c2)))
                            d2 := xor(c1, or(and(shl(1, c3), 0xffffffffffffffff), shr(63, c3)))
                            d3 := xor(c2, or(and(shl(1, c4), 0xffffffffffffffff), shr(63, c4)))
                            d4 := xor(c3, or(and(shl(1, c0), 0xffffffffffffffff), shr(63, c0)))
                        }
                        {
                            let b0
                            {
                                b0 := xor(mload(add(state, 800)), d0)
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 992)), d1)
                                b1 := or(and(shl(44, v), 0xffffffffffffffff), shr(20, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 1184)), d2)
                                b2 := or(and(shl(43, v), 0xffffffffffffffff), shr(21, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 1376)), d3)
                                b3 := or(and(shl(21, v), 0xffffffffffffffff), shr(43, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 1568)), d4)
                                b4 := or(and(shl(14, v), 0xffffffffffffffff), shr(50, v))
                            }
                            mstore(state, xor(xor(b0, and(not(b1), b2)), mload(add(constant, 32))))
                            mstore(add(state, 32), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 64), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 96), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 128), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 896)), d3)
                                b0 := or(and(shl(28, v), 0xffffffffffffffff), shr(36, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 1088)), d4)
                                b1 := or(and(shl(20, v), 0xffffffffffffffff), shr(44, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 1120)), d0)
                                b2 := or(and(shl(3, v), 0xffffffffffffffff), shr(61, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 1312)), d1)
                                b3 := or(and(shl(45, v), 0xffffffffffffffff), shr(19, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 1504)), d2)
                                b4 := or(and(shl(61, v), 0xffffffffffffffff), shr(3, v))
                            }
                            mstore(add(state, 160), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 192), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 224), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 256), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 288), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 832)), d1)
                                b0 := or(and(shl(1, v), 0xffffffffffffffff), shr(63, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 1024)), d2)
                                b1 := or(and(shl(6, v), 0xffffffffffffffff), shr(58, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 1216)), d3)
                                b2 := or(and(shl(25, v), 0xffffffffffffffff), shr(39, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 1408)), d4)
                                b3 := or(and(shl(8, v), 0xffffffffffffffff), shr(56, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 1440)), d0)
                                b4 := or(and(shl(18, v), 0xffffffffffffffff), shr(46, v))
                            }
                            mstore(add(state, 320), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 352), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 384), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 416), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 448), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 928)), d4)
                                b0 := or(and(shl(27, v), 0xffffffffffffffff), shr(37, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 960)), d0)
                                b1 := or(and(shl(36, v), 0xffffffffffffffff), shr(28, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 1152)), d1)
                                b2 := or(and(shl(10, v), 0xffffffffffffffff), shr(54, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 1344)), d2)
                                b3 := or(and(shl(15, v), 0xffffffffffffffff), shr(49, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 1536)), d3)
                                b4 := or(and(shl(56, v), 0xffffffffffffffff), shr(8, v))
                            }
                            mstore(add(state, 480), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 512), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 544), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 576), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 608), xor(b4, and(not(b0), b1)))
                        }
                        {
                            let b0
                            {
                                let v := xor(mload(add(state, 864)), d2)
                                b0 := or(and(shl(62, v), 0xffffffffffffffff), shr(2, v))
                            }
                            let b1
                            {
                                let v := xor(mload(add(state, 1056)), d3)
                                b1 := or(and(shl(55, v), 0xffffffffffffffff), shr(9, v))
                            }
                            let b2
                            {
                                let v := xor(mload(add(state, 1248)), d4)
                                b2 := or(and(shl(39, v), 0xffffffffffffffff), shr(25, v))
                            }
                            let b3
                            {
                                let v := xor(mload(add(state, 1280)), d0)
                                b3 := or(and(shl(41, v), 0xffffffffffffffff), shr(23, v))
                            }
                            let b4
                            {
                                let v := xor(mload(add(state, 1472)), d1)
                                b4 := or(and(shl(2, v), 0xffffffffffffffff), shr(62, v))
                            }
                            mstore(add(state, 640), xor(b0, and(not(b1), b2)))
                            mstore(add(state, 672), xor(b1, and(not(b2), b3)))
                            mstore(add(state, 704), xor(b2, and(not(b3), b4)))
                            mstore(add(state, 736), xor(b3, and(not(b4), b0)))
                            mstore(add(state, 768), xor(b4, and(not(b0), b1)))
                        }
                    }
                }
            }
            keccakF1600(sponge)
        }
    }

    function littleEndianLane(bytes memory data, uint256 offset) internal pure returns (uint256 lane) {
        for (uint256 index = 0; index < LANE_BYTES; index++) {
            lane |= uint256(uint8(data[offset + index])) << (8 * index);
        }
    }

    function shake128(bytes memory input, uint256 outputLength) internal pure returns (bytes memory output) {
        uint256 blocks = input.length / SHAKE128_RATE_BYTES + 1;
        bytes memory padded = new bytes(blocks * SHAKE128_RATE_BYTES);
        for (uint256 index = 0; index < input.length; index++) {
            padded[index] = input[index];
        }
        padded[input.length] ^= bytes1(SHAKE_PADDING);
        padded[padded.length - 1] ^= bytes1(PADDING_LAST_BIT);
        uint256[SPONGE_WORDS] memory sponge = newSponge();
        for (uint256 blockIndex = 0; blockIndex < blocks; blockIndex++) {
            for (uint256 laneIndex = 0; laneIndex < SHAKE128_RATE_LANES; laneIndex++) {
                sponge[laneIndex] ^= littleEndianLane(padded, blockIndex * SHAKE128_RATE_BYTES + laneIndex * LANE_BYTES);
            }
            permute(sponge);
        }
        output = new bytes(outputLength);
        for (uint256 index = 0; index < outputLength; index++) {
            uint256 position = index % SHAKE128_RATE_BYTES;
            if (index > 0 && position == 0) {
                permute(sponge);
            }
            output[index] = bytes1(uint8(sponge[position / LANE_BYTES] >> (8 * (position % LANE_BYTES))));
        }
    }
}
