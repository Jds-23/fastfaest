pragma solidity ^0.8.24;

library FAESTCore {
    uint256 internal constant PUBLIC_KEY_BYTES = 32;
    uint256 internal constant OWF_INPUT_BYTES = 16;
    uint256 internal constant SIGNATURE_BYTES = 5060;
    uint256 internal constant LAMBDA = 128;
    uint256 internal constant LAMBDA_BYTES = 16;
    uint256 internal constant TAU = 16;
    uint256 internal constant TAU_1 = 8;
    uint256 internal constant K = 8;
    uint256 internal constant HALF_TREE_LEAVES = 128;
    uint256 internal constant INTERNAL_NODES = 3071;
    uint256 internal constant T_OPEN = 112;
    uint256 internal constant COMMITMENT_BYTES = 32;
    uint256 internal constant VOLE_ROW_BYTES = 170;
    uint256 internal constant VOLE_ROW_STRIDE = 192;
    uint256 internal constant VOLE_ROW_WORDS = 6;
    uint256 internal constant VOLE_BLOCKS = 11;
    uint256 internal constant VOLE_HASH_BYTES = 18;
    uint256 internal constant VOLE_HASH_FULL_BLOCKS = 9;
    uint256 internal constant VOLE_HASH_PARTIAL_OFFSET = 144;
    uint256 internal constant VOLE_HASH_INPUT_BYTES = 152;
    uint256 internal constant CHALLENGE_1_BYTES = 88;
    uint256 internal constant CHALLENGE_1_WORDS = 3;
    uint256 internal constant CHALLENGE_2_BYTES = 56;
    uint256 internal constant CHALLENGE_2_WORDS = 2;
    uint256 internal constant WITNESS_BITS = 960;
    uint256 internal constant WITNESS_BYTES = 120;
    uint256 internal constant FIELD_ELEMENTS = 1216;
    uint256 internal constant MASK_STAR_0_ELEMENT = 960;
    uint256 internal constant MASK_STAR_1_ELEMENT = 1088;
    uint256 internal constant TRANSPOSE_BLOCKS = 5;
    uint256 internal constant KEY_WITNESS_BITS = 128;
    uint256 internal constant INVERSE_NORM_BITS = 64;
    uint256 internal constant ROUND_PAIR_WITNESS_BITS = 192;
    uint256 internal constant ROUND_PAIRS = 5;
    uint256 internal constant STATE_BYTES = 16;
    uint256 internal constant STATE_BITS = 128;

    uint256 internal constant CORRECTIONS_OFFSET = 0;
    uint256 internal constant CORRECTIONS_BYTES = 2550;
    uint256 internal constant U_TILDE_OFFSET = 2550;
    uint256 internal constant D_OFFSET = 2568;
    uint256 internal constant A1_OFFSET = 2688;
    uint256 internal constant A2_OFFSET = 2704;
    uint256 internal constant DECOM_OFFSET = 2720;
    uint256 internal constant DECOM_NODES_OFFSET = 3232;
    uint256 internal constant CHALLENGE_3_SIGNATURE_OFFSET = 5024;
    uint256 internal constant CHALLENGE_3_LAST_BYTE_OFFSET = 5039;
    uint256 internal constant IV_PRE_OFFSET = 5040;
    uint256 internal constant COUNTER_OFFSET = 5056;
    uint256 internal constant COUNTER_BYTES = 4;
    uint256 internal constant IV_BYTES = 16;

    uint256 internal constant H1 = 1;
    uint256 internal constant H2_0 = 8;
    uint256 internal constant H2_1 = 9;
    uint256 internal constant H2_2 = 10;
    uint256 internal constant H2_3 = 11;
    uint256 internal constant H4 = 4;
    uint256 internal constant VOLE_TWEAK_OFFSET = 0x80000000;

    uint256 internal constant RATE_BYTES = 168;
    uint256 internal constant RATE_WORDS = 5;
    uint256 internal constant LANES = 25;
    uint256 internal constant SPONGE_CONSTANTS_OFFSET = 1600;
    uint256 internal constant SPONGE_BUFFER_OFFSET = 2368;
    uint256 internal constant SPONGE_POSITION_OFFSET = 2592;
    uint256 internal constant SHAKE_PADDING = 0x1f;
    uint256 internal constant PADDING_LAST_BIT = 0x80;

    uint256 internal constant TABLE_BYTES = 8192;
    uint256 internal constant TABLE_ENTRIES = 256;
    uint256 internal constant AES_POSITIONS = 16;
    uint256 internal constant AES_REDUCTION = 0x11b;
    uint256 internal constant AES_AFFINE_CONSTANT = 0x63;
    uint256 internal constant GENERATOR_ORDER = 255;
    uint256 internal constant GF128_REDUCTION = 0x87;
    uint256 internal constant MASK_32 = 0xffffffff;
    uint256 internal constant MASK_64 = 0xffffffffffffffff;
    uint256 internal constant MASK_96 = 0xffffffffffffffffffffffff;
    uint256 internal constant MASK_128 = 0xffffffffffffffffffffffffffffffff;
    uint256 internal constant BYTE_MASK_8 = 0x00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff;
    uint256 internal constant BYTE_MASK_16 = 0x0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff;
    uint256 internal constant BYTE_MASK_32 = 0x00000000ffffffff00000000ffffffff00000000ffffffff00000000ffffffff;

    uint256 internal constant TABLES_OFFSET = 0;
    uint256 internal constant SBOX_OFFSET = 131072;
    uint256 internal constant SPONGE_OFFSET = 139264;
    uint256 internal constant ROUND_KEYS_OFFSET = 141952;
    uint256 internal constant EXPANSION_OFFSET = 142304;
    uint256 internal constant SCRATCH_OFFSET = 142528;
    uint256 internal constant MU_OFFSET = 142656;
    uint256 internal constant IV_BUFFER_OFFSET = 142720;
    uint256 internal constant HCOM_OFFSET = 142784;
    uint256 internal constant CHALLENGE_1_OFFSET = 142848;
    uint256 internal constant CHALLENGE_2_OFFSET = 142976;
    uint256 internal constant CHALLENGE_3_OFFSET = 143072;
    uint256 internal constant TREE_HASHES_OFFSET = 143136;
    uint256 internal constant MULTIPLY_OFFSET = 143648;
    uint256 internal constant MARKS_OFFSET = 144160;
    uint256 internal constant MARKS_WORDS = 24;
    uint256 internal constant DELTAS_OFFSET = 144928;
    uint256 internal constant ALPHA_OFFSET = 145440;
    uint256 internal constant SIGMA_OFFSET = 145664;
    uint256 internal constant SIGMA_SQUARED_OFFSET = 145952;
    uint256 internal constant BETA_SQUARED_OFFSET = 146240;
    uint256 internal constant BETA_CUBED_OFFSET = 146400;
    uint256 internal constant HASHER_OFFSET = 146528;
    uint256 internal constant OWF_ROUND_KEYS_OFFSET = 146784;
    uint256 internal constant X8_OFFSET = 147136;
    uint256 internal constant Y8_OFFSET = 147392;
    uint256 internal constant SQUARED8_OFFSET = 147648;
    uint256 internal constant CONJUGATES_OFFSET = 147904;
    uint256 internal constant YS_OFFSET = 148160;
    uint256 internal constant SBOX_OUT_OFFSET = 148288;
    uint256 internal constant STATE_OFFSET = 148800;
    uint256 internal constant STATE_PRIME_OFFSET = 152896;
    uint256 internal constant ST0_OFFSET = 156992;
    uint256 internal constant ST1_OFFSET = 157504;
    uint256 internal constant S_BITS_OFFSET = 158016;
    uint256 internal constant KEY_BITS_OFFSET = 162112;
    uint256 internal constant OUTPUT_BITS_OFFSET = 166208;
    uint256 internal constant ROUND_KEY_BYTES_OFFSET = 170304;
    uint256 internal constant ROUND_KEY_SQUARES_OFFSET = 170816;
    uint256 internal constant Q_OFFSET = 171328;
    uint256 internal constant Q_BYTES = 24576;
    uint256 internal constant FIELD_OFFSET = 195904;
    uint256 internal constant TRANSPOSE_OFFSET = 234816;
    uint256 internal constant KEYS_OFFSET = 243008;

    uint256 internal constant HASHER_S = 64;
    uint256 internal constant HASHER_T = 96;
    uint256 internal constant HASHER_R0 = 128;
    uint256 internal constant HASHER_R1 = 160;
    uint256 internal constant HASHER_DELTA = 192;
    uint256 internal constant HASHER_DELTA_SQUARED = 224;

    function verify(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal
        pure
        returns (bool valid)
    {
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

            function bswap64x4(x) -> y {
                y := or(and(shr(8, x), BYTE_MASK_8), shl(8, and(x, BYTE_MASK_8)))
                y := or(and(shr(16, y), BYTE_MASK_16), shl(16, and(y, BYTE_MASK_16)))
                y := or(and(shr(32, y), BYTE_MASK_32), shl(32, and(y, BYTE_MASK_32)))
            }

            function reverse128(value) -> reversed {
                reversed := bswap64x4(or(shl(64, and(value, MASK_64)), shr(64, value)))
            }

            function littleEndian128(pointer) -> value {
                value := reverse128(shr(128, mload(pointer)))
            }

            function littleEndian64(pointer) -> value {
                value := bswap64x4(shr(192, mload(pointer)))
            }

            function spongeReset(sponge) {
                for { let lane := 0 } lt(lane, LANES) { lane := add(lane, 1) } { mstore(add(sponge, shl(5, lane)), 0) }
                mstore(add(sponge, SPONGE_POSITION_OFFSET), 0)
            }

            function absorbBlock(sponge) {
                let buffer := add(sponge, SPONGE_BUFFER_OFFSET)
                for { let word := 0 } lt(word, RATE_WORDS) { word := add(word, 1) } {
                    let x := bswap64x4(mload(add(buffer, shl(5, word))))
                    let lane := add(sponge, shl(7, word))
                    mstore(lane, xor(mload(lane), shr(192, x)))
                    mstore(add(lane, 32), xor(mload(add(lane, 32)), and(shr(128, x), MASK_64)))
                    mstore(add(lane, 64), xor(mload(add(lane, 64)), and(shr(64, x), MASK_64)))
                    mstore(add(lane, 96), xor(mload(add(lane, 96)), and(x, MASK_64)))
                }
                let last := add(sponge, 640)
                mstore(last, xor(mload(last), shr(192, bswap64x4(mload(add(buffer, 160))))))
                keccakF1600(sponge)
            }

            function absorbMemory(sponge, pointer, length) {
                let position := mload(add(sponge, SPONGE_POSITION_OFFSET))
                for {} length {} {
                    let count := sub(RATE_BYTES, position)
                    if lt(length, count) { count := length }
                    mcopy(add(add(sponge, SPONGE_BUFFER_OFFSET), position), pointer, count)
                    position := add(position, count)
                    pointer := add(pointer, count)
                    length := sub(length, count)
                    if eq(position, RATE_BYTES) {
                        absorbBlock(sponge)
                        position := 0
                    }
                }
                mstore(add(sponge, SPONGE_POSITION_OFFSET), position)
            }

            function absorbCalldata(sponge, offset, length) {
                let position := mload(add(sponge, SPONGE_POSITION_OFFSET))
                for {} length {} {
                    let count := sub(RATE_BYTES, position)
                    if lt(length, count) { count := length }
                    calldatacopy(add(add(sponge, SPONGE_BUFFER_OFFSET), position), offset, count)
                    position := add(position, count)
                    offset := add(offset, count)
                    length := sub(length, count)
                    if eq(position, RATE_BYTES) {
                        absorbBlock(sponge)
                        position := 0
                    }
                }
                mstore(add(sponge, SPONGE_POSITION_OFFSET), position)
            }

            function spongeFinish(sponge, separator) {
                let buffer := add(sponge, SPONGE_BUFFER_OFFSET)
                let position := mload(add(sponge, SPONGE_POSITION_OFFSET))
                mstore8(add(buffer, position), separator)
                position := add(position, 1)
                if eq(position, RATE_BYTES) {
                    absorbBlock(sponge)
                    position := 0
                }
                for { let index := position } lt(index, RATE_BYTES) { index := add(index, 32) } {
                    mstore(add(buffer, index), 0)
                }
                mstore8(add(buffer, position), SHAKE_PADDING)
                let last := add(buffer, sub(RATE_BYTES, 1))
                mstore8(last, or(byte(0, mload(last)), PADDING_LAST_BIT))
                absorbBlock(sponge)
            }

            function squeeze(sponge, output, words) {
                for { let word := 0 } lt(word, words) { word := add(word, 1) } {
                    let lane := add(sponge, shl(7, word))
                    let x := or(shl(192, mload(lane)), shl(128, mload(add(lane, 32))))
                    x := or(x, or(shl(64, mload(add(lane, 64))), mload(add(lane, 96))))
                    mstore(add(output, shl(5, word)), bswap64x4(x))
                }
            }

            function xtime(value) -> doubled {
                doubled := shl(1, value)
                if gt(doubled, 0xff) { doubled := xor(doubled, AES_REDUCTION) }
            }

            function rotateLeft8(value, bits) -> rotated {
                rotated := and(or(shl(bits, value), shr(sub(8, bits), value)), 0xff)
            }

            function buildTables(base) {
                let exponents := add(base, TRANSPOSE_OFFSET)
                let logarithms := add(base, FIELD_OFFSET)
                let power := 1
                for { let index := 0 } lt(index, GENERATOR_ORDER) { index := add(index, 1) } {
                    mstore(add(exponents, shl(5, index)), power)
                    mstore(add(logarithms, shl(5, power)), index)
                    power := xor(power, xtime(power))
                }
                let sbox := add(base, SBOX_OFFSET)
                mstore(sbox, AES_AFFINE_CONSTANT)
                for { let value := 1 } lt(value, TABLE_ENTRIES) { value := add(value, 1) } {
                    let exponent := mod(sub(GENERATOR_ORDER, mload(add(logarithms, shl(5, value)))), GENERATOR_ORDER)
                    let inverse := mload(add(exponents, shl(5, exponent)))
                    let substituted := xor(inverse, xor(rotateLeft8(inverse, 1), rotateLeft8(inverse, 2)))
                    substituted := xor(substituted, xor(rotateLeft8(inverse, 3), rotateLeft8(inverse, 4)))
                    mstore(add(sbox, shl(5, value)), xor(substituted, AES_AFFINE_CONSTANT))
                }
                let tables := add(base, TABLES_OFFSET)
                for { let value := 0 } lt(value, TABLE_ENTRIES) { value := add(value, 1) } {
                    let substituted := mload(add(sbox, shl(5, value)))
                    let doubled := xtime(substituted)
                    let entry :=
                        or(
                            or(shl(24, doubled), shl(16, substituted)),
                            or(shl(8, substituted), xor(doubled, substituted))
                        )
                    for { let position := 0 } lt(position, AES_POSITIONS) { position := add(position, 1) } {
                        let row := and(position, 3)
                        let column := and(sub(add(shr(2, position), 4), row), 3)
                        let rotation := shl(3, row)
                        let rotated := or(shr(rotation, entry), and(shl(sub(32, rotation), entry), MASK_32))
                        let target := add(tables, add(mul(position, TABLE_BYTES), shl(5, value)))
                        mstore(target, shl(sub(96, shl(5, column)), rotated))
                    }
                }
            }

            function aesExpand(sbox, roundKeys, key) {
                let roundKey := key
                mstore(roundKeys, roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x1000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 32), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x2000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 64), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x4000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 96), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x8000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 128), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x10000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 160), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x20000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 192), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x40000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 224), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x80000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 256), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x1b000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 288), roundKey)
                {
                    let word :=
                        or(
                            shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                            mload(add(sbox, shl(5, byte(28, roundKey))))
                        )
                    word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                    word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                    roundKey := xor(roundKey, shl(96, xor(word, 0x36000000)))
                }
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, 320), roundKey)
            }

            function aesPartial(tables, roundKeys, block) -> partial {
                let s := xor(block, mload(roundKeys))
                let c1 :=
                    xor(
                        xor(
                            mload(add(tables, add(32768, shl(5, byte(20, s))))),
                            mload(add(tables, add(40960, shl(5, byte(21, s)))))
                        ),
                        xor(
                            mload(add(tables, add(49152, shl(5, byte(22, s))))),
                            mload(add(tables, add(57344, shl(5, byte(23, s)))))
                        )
                    )
                let c2 :=
                    xor(
                        xor(
                            mload(add(tables, add(65536, shl(5, byte(24, s))))),
                            mload(add(tables, add(73728, shl(5, byte(25, s)))))
                        ),
                        xor(
                            mload(add(tables, add(81920, shl(5, byte(26, s))))),
                            mload(add(tables, add(90112, shl(5, byte(27, s)))))
                        )
                    )
                let c3 :=
                    xor(
                        xor(
                            mload(add(tables, add(98304, shl(5, byte(28, s))))),
                            mload(add(tables, add(106496, shl(5, byte(29, s)))))
                        ),
                        xor(
                            mload(add(tables, add(114688, shl(5, byte(30, s))))),
                            mload(add(tables, add(122880, shl(5, byte(31, s)))))
                        )
                    )
                partial := xor(mload(add(roundKeys, 32)), xor(c1, xor(c2, c3)))
            }

            function aesFinish(tables, sbox, roundKeys, block, partial) -> out {
                let s := xor(block, mload(roundKeys))
                s := xor(
                    partial,
                    xor(
                        xor(
                            mload(add(tables, shl(5, byte(16, s)))),
                            mload(add(tables, add(8192, shl(5, byte(17, s)))))
                        ),
                        xor(
                            mload(add(tables, add(16384, shl(5, byte(18, s))))),
                            mload(add(tables, add(24576, shl(5, byte(19, s)))))
                        )
                    )
                )
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 64)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 96)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 128)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 160)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 192)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 224)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 256)), xor(xor(c0, c1), xor(c2, c3)))
                }
                {
                    let c0 :=
                        xor(
                            xor(
                                mload(add(tables, shl(5, byte(16, s)))),
                                mload(add(tables, add(8192, shl(5, byte(17, s)))))
                            ),
                            xor(
                                mload(add(tables, add(16384, shl(5, byte(18, s))))),
                                mload(add(tables, add(24576, shl(5, byte(19, s)))))
                            )
                        )
                    let c1 :=
                        xor(
                            xor(
                                mload(add(tables, add(32768, shl(5, byte(20, s))))),
                                mload(add(tables, add(40960, shl(5, byte(21, s)))))
                            ),
                            xor(
                                mload(add(tables, add(49152, shl(5, byte(22, s))))),
                                mload(add(tables, add(57344, shl(5, byte(23, s)))))
                            )
                        )
                    let c2 :=
                        xor(
                            xor(
                                mload(add(tables, add(65536, shl(5, byte(24, s))))),
                                mload(add(tables, add(73728, shl(5, byte(25, s)))))
                            ),
                            xor(
                                mload(add(tables, add(81920, shl(5, byte(26, s))))),
                                mload(add(tables, add(90112, shl(5, byte(27, s)))))
                            )
                        )
                    let c3 :=
                        xor(
                            xor(
                                mload(add(tables, add(98304, shl(5, byte(28, s))))),
                                mload(add(tables, add(106496, shl(5, byte(29, s)))))
                            ),
                            xor(
                                mload(add(tables, add(114688, shl(5, byte(30, s))))),
                                mload(add(tables, add(122880, shl(5, byte(31, s)))))
                            )
                        )
                    s := xor(mload(add(roundKeys, 288)), xor(xor(c0, c1), xor(c2, c3)))
                }
                out := mload(add(roundKeys, 320))
                out := xor(out, shl(120, mload(add(sbox, shl(5, byte(16, s))))))
                out := xor(out, shl(16, mload(add(sbox, shl(5, byte(17, s))))))
                out := xor(out, shl(40, mload(add(sbox, shl(5, byte(18, s))))))
                out := xor(out, shl(64, mload(add(sbox, shl(5, byte(19, s))))))
                out := xor(out, shl(88, mload(add(sbox, shl(5, byte(20, s))))))
                out := xor(out, shl(112, mload(add(sbox, shl(5, byte(21, s))))))
                out := xor(out, shl(8, mload(add(sbox, shl(5, byte(22, s))))))
                out := xor(out, shl(32, mload(add(sbox, shl(5, byte(23, s))))))
                out := xor(out, shl(56, mload(add(sbox, shl(5, byte(24, s))))))
                out := xor(out, shl(80, mload(add(sbox, shl(5, byte(25, s))))))
                out := xor(out, shl(104, mload(add(sbox, shl(5, byte(26, s))))))
                out := xor(out, mload(add(sbox, shl(5, byte(27, s)))))
                out := xor(out, shl(24, mload(add(sbox, shl(5, byte(28, s))))))
                out := xor(out, shl(48, mload(add(sbox, shl(5, byte(29, s))))))
                out := xor(out, shl(72, mload(add(sbox, shl(5, byte(30, s))))))
                out := xor(out, shl(96, mload(add(sbox, shl(5, byte(31, s))))))
            }

            function bswap32(word) -> swapped {
                swapped := or(
                    or(shl(24, and(word, 0xff)), shl(8, and(word, 0xff00))),
                    or(and(shr(8, word), 0xff00), shr(24, word))
                )
            }

            function counterBlock(iv, tweak, counter) -> counterValue {
                let low := and(add(bswap32(and(iv, MASK_32)), tweak), MASK_32)
                counterValue := or(and(iv, not(MASK_32)), bswap32(low))
                let high := and(add(bswap32(shr(96, counterValue)), counter), MASK_32)
                counterValue := or(and(counterValue, MASK_96), shl(96, bswap32(high)))
            }

            function multiplyTable(table, a) {
                mstore(table, 0)
                mstore(add(table, 32), a)
                let a2 := shl(1, a)
                mstore(add(table, 64), a2)
                mstore(add(table, 96), xor(a2, a))
                let a4 := shl(2, a)
                mstore(add(table, 128), a4)
                mstore(add(table, 160), xor(a4, a))
                mstore(add(table, 192), xor(a4, a2))
                mstore(add(table, 224), xor(xor(a4, a2), a))
                let a8 := shl(3, a)
                mstore(add(table, 256), a8)
                mstore(add(table, 288), xor(a8, a))
                mstore(add(table, 320), xor(a8, a2))
                mstore(add(table, 352), xor(xor(a8, a2), a))
                mstore(add(table, 384), xor(a8, a4))
                mstore(add(table, 416), xor(xor(a8, a4), a))
                mstore(add(table, 448), xor(xor(a8, a4), a2))
                mstore(add(table, 480), xor(xor(xor(a8, a4), a2), a))
            }

            function gmul(base, a, b) -> r {
                let table := add(base, MULTIPLY_OFFSET)
                multiplyTable(table, a)
                let product := mload(add(table, shl(5, and(b, 15))))
                product := xor(product, shl(4, mload(add(table, shl(5, and(shr(4, b), 15))))))
                product := xor(product, shl(8, mload(add(table, shl(5, and(shr(8, b), 15))))))
                product := xor(product, shl(12, mload(add(table, shl(5, and(shr(12, b), 15))))))
                product := xor(product, shl(16, mload(add(table, shl(5, and(shr(16, b), 15))))))
                product := xor(product, shl(20, mload(add(table, shl(5, and(shr(20, b), 15))))))
                product := xor(product, shl(24, mload(add(table, shl(5, and(shr(24, b), 15))))))
                product := xor(product, shl(28, mload(add(table, shl(5, and(shr(28, b), 15))))))
                product := xor(product, shl(32, mload(add(table, shl(5, and(shr(32, b), 15))))))
                product := xor(product, shl(36, mload(add(table, shl(5, and(shr(36, b), 15))))))
                product := xor(product, shl(40, mload(add(table, shl(5, and(shr(40, b), 15))))))
                product := xor(product, shl(44, mload(add(table, shl(5, and(shr(44, b), 15))))))
                product := xor(product, shl(48, mload(add(table, shl(5, and(shr(48, b), 15))))))
                product := xor(product, shl(52, mload(add(table, shl(5, and(shr(52, b), 15))))))
                product := xor(product, shl(56, mload(add(table, shl(5, and(shr(56, b), 15))))))
                product := xor(product, shl(60, mload(add(table, shl(5, and(shr(60, b), 15))))))
                product := xor(product, shl(64, mload(add(table, shl(5, and(shr(64, b), 15))))))
                product := xor(product, shl(68, mload(add(table, shl(5, and(shr(68, b), 15))))))
                product := xor(product, shl(72, mload(add(table, shl(5, and(shr(72, b), 15))))))
                product := xor(product, shl(76, mload(add(table, shl(5, and(shr(76, b), 15))))))
                product := xor(product, shl(80, mload(add(table, shl(5, and(shr(80, b), 15))))))
                product := xor(product, shl(84, mload(add(table, shl(5, and(shr(84, b), 15))))))
                product := xor(product, shl(88, mload(add(table, shl(5, and(shr(88, b), 15))))))
                product := xor(product, shl(92, mload(add(table, shl(5, and(shr(92, b), 15))))))
                product := xor(product, shl(96, mload(add(table, shl(5, and(shr(96, b), 15))))))
                product := xor(product, shl(100, mload(add(table, shl(5, and(shr(100, b), 15))))))
                product := xor(product, shl(104, mload(add(table, shl(5, and(shr(104, b), 15))))))
                product := xor(product, shl(108, mload(add(table, shl(5, and(shr(108, b), 15))))))
                product := xor(product, shl(112, mload(add(table, shl(5, and(shr(112, b), 15))))))
                product := xor(product, shl(116, mload(add(table, shl(5, and(shr(116, b), 15))))))
                product := xor(product, shl(120, mload(add(table, shl(5, and(shr(120, b), 15))))))
                product := xor(product, shl(124, mload(add(table, shl(5, and(shr(124, b), 15))))))
                let high := shr(128, product)
                let folded := xor(xor(high, shl(1, high)), xor(shl(2, high), shl(7, high)))
                let overflow := shr(128, folded)
                r := xor(
                    xor(product, folded),
                    xor(xor(overflow, shl(1, overflow)), xor(shl(2, overflow), shl(7, overflow)))
                )
                r := and(r, MASK_128)
            }

            function gmul64(base, a, b) -> r {
                let table := add(base, MULTIPLY_OFFSET)
                multiplyTable(table, a)
                let product := mload(add(table, shl(5, and(b, 15))))
                product := xor(product, shl(4, mload(add(table, shl(5, and(shr(4, b), 15))))))
                product := xor(product, shl(8, mload(add(table, shl(5, and(shr(8, b), 15))))))
                product := xor(product, shl(12, mload(add(table, shl(5, and(shr(12, b), 15))))))
                product := xor(product, shl(16, mload(add(table, shl(5, and(shr(16, b), 15))))))
                product := xor(product, shl(20, mload(add(table, shl(5, and(shr(20, b), 15))))))
                product := xor(product, shl(24, mload(add(table, shl(5, and(shr(24, b), 15))))))
                product := xor(product, shl(28, mload(add(table, shl(5, and(shr(28, b), 15))))))
                product := xor(product, shl(32, mload(add(table, shl(5, and(shr(32, b), 15))))))
                product := xor(product, shl(36, mload(add(table, shl(5, and(shr(36, b), 15))))))
                product := xor(product, shl(40, mload(add(table, shl(5, and(shr(40, b), 15))))))
                product := xor(product, shl(44, mload(add(table, shl(5, and(shr(44, b), 15))))))
                product := xor(product, shl(48, mload(add(table, shl(5, and(shr(48, b), 15))))))
                product := xor(product, shl(52, mload(add(table, shl(5, and(shr(52, b), 15))))))
                product := xor(product, shl(56, mload(add(table, shl(5, and(shr(56, b), 15))))))
                product := xor(product, shl(60, mload(add(table, shl(5, and(shr(60, b), 15))))))
                let high := shr(64, product)
                let folded := xor(xor(high, shl(1, high)), xor(shl(3, high), shl(4, high)))
                let overflow := shr(64, folded)
                r := xor(
                    xor(product, folded),
                    xor(xor(overflow, shl(1, overflow)), xor(shl(3, overflow), shl(4, overflow)))
                )
                r := and(r, MASK_64)
            }

            function isMarked(base, node) -> marked {
                marked := and(shr(and(node, 255), mload(add(add(base, MARKS_OFFSET), shl(5, shr(8, node))))), 1)
            }

            function mark(base, node) {
                let slot := add(add(base, MARKS_OFFSET), shl(5, shr(8, node)))
                mstore(slot, or(mload(slot), shl(and(node, 255), 1)))
            }

            function treeDepth(tree) -> depth {
                depth := K
                if iszero(lt(tree, TAU_1)) { depth := sub(K, 1) }
            }

            function posInTree(tree, leaf) -> node {
                switch lt(leaf, HALF_TREE_LEAVES)
                case 1 { node := add(INTERNAL_NODES, add(mul(TAU, leaf), tree)) }
                default {
                    node := add(add(INTERNAL_NODES, mul(TAU, HALF_TREE_LEAVES)), add(mul(TAU_1, and(leaf, 127)), tree))
                }
            }

            function challengeBit(signatureOffset, index) -> bit {
                let value :=
                    shr(248, calldataload(add(add(signatureOffset, CHALLENGE_3_SIGNATURE_OFFSET), shr(3, index))))
                bit := and(shr(and(index, 7), value), 1)
            }

            function decodeChallenge(base, signatureOffset) {
                let start := 0
                for { let tree := 0 } lt(tree, TAU) { tree := add(tree, 1) } {
                    let depth := treeDepth(tree)
                    let window :=
                        shr(240, calldataload(add(add(signatureOffset, CHALLENGE_3_SIGNATURE_OFFSET), shr(3, start))))
                    window := or(shr(8, window), shl(8, and(window, 0xff)))
                    let delta := and(shr(and(start, 7), window), sub(shl(depth, 1), 1))
                    mstore(add(add(base, DELTAS_OFFSET), shl(5, tree)), delta)
                    start := add(start, depth)
                }
            }

            function reconstructKeys(base, signatureOffset) -> ok {
                for { let word := 0 } lt(word, MARKS_WORDS) { word := add(word, 1) } {
                    mstore(add(add(base, MARKS_OFFSET), shl(5, word)), 0)
                }
                for { let tree := 0 } lt(tree, TAU) { tree := add(tree, 1) } {
                    mark(base, posInTree(tree, mload(add(add(base, DELTAS_OFFSET), shl(5, tree)))))
                }
                let keys := add(base, KEYS_OFFSET)
                let opened := 0
                for { let node := INTERNAL_NODES } node { node := sub(node, 1) } {
                    let parent := sub(node, 1)
                    let left := isMarked(base, add(shl(1, parent), 1))
                    let right := isMarked(base, add(shl(1, parent), 2))
                    if or(left, right) { mark(base, parent) }
                    if xor(left, right) {
                        if eq(opened, T_OPEN) { leave }
                        let offset := add(add(signatureOffset, DECOM_NODES_OFFSET), shl(4, opened))
                        let child := add(add(shl(1, parent), 1), left)
                        mstore(add(keys, shl(5, child)), shr(128, calldataload(offset)))
                        opened := add(opened, 1)
                    }
                }
                for {} lt(opened, T_OPEN) { opened := add(opened, 1) } {
                    if shr(128, calldataload(add(add(signatureOffset, DECOM_NODES_OFFSET), shl(4, opened)))) { leave }
                }
                ok := 1
            }

            function expandTree(base, iv) {
                let tables := add(base, TABLES_OFFSET)
                let sbox := add(base, SBOX_OFFSET)
                let roundKeys := add(base, ROUND_KEYS_OFFSET)
                let keys := add(base, KEYS_OFFSET)
                for { let node := 0 } lt(node, INTERNAL_NODES) { node := add(node, 1) } {
                    if iszero(isMarked(base, node)) {
                        aesExpand(sbox, roundKeys, mload(add(keys, shl(5, node))))
                        let child := add(keys, shl(6, node))
                        let first := counterBlock(iv, node, 0)
                        let partial := aesPartial(tables, roundKeys, first)
                        mstore(add(child, 32), aesFinish(tables, sbox, roundKeys, first, partial))
                        mstore(add(child, 64), aesFinish(tables, sbox, roundKeys, counterBlock(iv, node, 1), partial))
                    }
                }
            }

            function xorRow(row, source) {
                for { let word := 0 } lt(word, VOLE_ROW_STRIDE) { word := add(word, 32) } {
                    mstore(add(row, word), xor(mload(add(row, word)), mload(add(source, word))))
                }
            }

            function leafCommitment(base, iv, tree) {
                let tables := add(base, TABLES_OFFSET)
                let sbox := add(base, SBOX_OFFSET)
                let roundKeys := add(base, ROUND_KEYS_OFFSET)
                let tweak := add(tree, INTERNAL_NODES)
                let first := counterBlock(iv, tweak, 0)
                let partial := aesPartial(tables, roundKeys, first)
                let commitment := shl(128, aesFinish(tables, sbox, roundKeys, first, partial))
                commitment := or(commitment, aesFinish(tables, sbox, roundKeys, counterBlock(iv, tweak, 1), partial))
                mstore(add(base, SCRATCH_OFFSET), commitment)
                absorbMemory(add(base, SPONGE_OFFSET), add(base, SCRATCH_OFFSET), COMMITMENT_BYTES)
            }

            function leafVole(base, iv, tree) {
                let tables := add(base, TABLES_OFFSET)
                let sbox := add(base, SBOX_OFFSET)
                let roundKeys := add(base, ROUND_KEYS_OFFSET)
                let expansion := add(base, EXPANSION_OFFSET)
                let tweak := add(VOLE_TWEAK_OFFSET, tree)
                let partial := aesPartial(tables, roundKeys, counterBlock(iv, tweak, 0))
                for { let counter := 0 } lt(counter, VOLE_BLOCKS) { counter := add(counter, 1) } {
                    let keystream := aesFinish(tables, sbox, roundKeys, counterBlock(iv, tweak, counter), partial)
                    mstore(add(expansion, shl(4, counter)), shl(128, keystream))
                }
            }

            function leafExpansion(base, iv, tree, leaf, column, delta) {
                let key := mload(add(add(base, KEYS_OFFSET), shl(5, posInTree(tree, leaf))))
                aesExpand(add(base, SBOX_OFFSET), add(base, ROUND_KEYS_OFFSET), key)
                leafCommitment(base, iv, tree)
                leafVole(base, iv, tree)
                let shifted := xor(leaf, delta)
                for { let bit := 0 } lt(bit, treeDepth(tree)) { bit := add(bit, 1) } {
                    if and(shr(bit, shifted), 1) {
                        let row := add(add(base, Q_OFFSET), mul(add(column, bit), VOLE_ROW_STRIDE))
                        xorRow(row, add(base, EXPANSION_OFFSET))
                    }
                }
            }

            function commitTree(base, signatureOffset, iv, tree, column) {
                let sponge := add(base, SPONGE_OFFSET)
                spongeReset(sponge)
                let delta := mload(add(add(base, DELTAS_OFFSET), shl(5, tree)))
                let leaves := shl(treeDepth(tree), 1)
                for { let leaf := 0 } lt(leaf, leaves) { leaf := add(leaf, 1) } {
                    switch eq(leaf, delta)
                    case 1 {
                        let offset := add(add(signatureOffset, DECOM_OFFSET), shl(5, tree))
                        absorbCalldata(sponge, offset, COMMITMENT_BYTES)
                    }
                    default { leafExpansion(base, iv, tree, leaf, column, delta) }
                }
                spongeFinish(sponge, H1)
                squeeze(sponge, add(add(base, TREE_HASHES_OFFSET), shl(5, tree)), 1)
                if tree {
                    let correction := add(base, EXPANSION_OFFSET)
                    mstore(add(correction, 160), 0)
                    calldatacopy(correction, add(signatureOffset, mul(sub(tree, 1), VOLE_ROW_BYTES)), VOLE_ROW_BYTES)
                    for { let bit := 0 } lt(bit, treeDepth(tree)) { bit := add(bit, 1) } {
                        if and(shr(bit, delta), 1) {
                            xorRow(add(add(base, Q_OFFSET), mul(add(column, bit), VOLE_ROW_STRIDE)), correction)
                        }
                    }
                }
            }

            function voleHash(base, row) -> digest {
                let challenge := add(base, CHALLENGE_1_OFFSET)
                let s := littleEndian128(add(challenge, 64))
                let t := littleEndian64(add(challenge, 80))
                let h0 := 0
                let h1 := 0
                for { let offset := 0 } lt(offset, VOLE_HASH_PARTIAL_OFFSET) { offset := add(offset, 16) } {
                    h0 := xor(gmul(base, h0, s), littleEndian128(add(row, offset)))
                    h1 := xor(gmul64(base, h1, t), littleEndian64(add(row, offset)))
                    h1 := xor(gmul64(base, h1, t), littleEndian64(add(row, add(offset, 8))))
                }
                let partial := littleEndian64(add(row, VOLE_HASH_PARTIAL_OFFSET))
                h0 := xor(gmul(base, h0, s), partial)
                h1 := xor(gmul64(base, h1, t), partial)
                h1 := gmul64(base, h1, t)
                let h2 :=
                    xor(gmul(base, littleEndian128(challenge), h0), gmul(base, littleEndian128(add(challenge, 16)), h1))
                let h3 :=
                    xor(
                        gmul(base, littleEndian128(add(challenge, 32)), h0),
                        gmul(base, littleEndian128(add(challenge, 48)), h1)
                    )
                digest := or(shl(128, reverse128(h2)), or(shl(120, and(h3, 0xff)), shl(112, and(shr(8, h3), 0xff))))
                digest := xor(digest, and(mload(add(row, VOLE_HASH_INPUT_BYTES)), not(sub(shl(112, 1), 1))))
            }

            function challenge2(base, signatureOffset) {
                let sponge := add(base, SPONGE_OFFSET)
                spongeReset(sponge)
                absorbMemory(sponge, add(base, CHALLENGE_1_OFFSET), CHALLENGE_1_BYTES)
                absorbCalldata(sponge, add(signatureOffset, U_TILDE_OFFSET), VOLE_HASH_BYTES)
                let uTilde := and(calldataload(add(signatureOffset, U_TILDE_OFFSET)), not(sub(shl(112, 1), 1)))
                let scratch := add(base, SCRATCH_OFFSET)
                for { let row := 0 } lt(row, LAMBDA) { row := add(row, 1) } {
                    let digest := voleHash(base, add(add(base, Q_OFFSET), mul(row, VOLE_ROW_STRIDE)))
                    if challengeBit(signatureOffset, row) { digest := xor(digest, uTilde) }
                    mstore(scratch, digest)
                    absorbMemory(sponge, scratch, VOLE_HASH_BYTES)
                }
                absorbCalldata(sponge, add(signatureOffset, D_OFFSET), WITNESS_BYTES)
                spongeFinish(sponge, H2_2)
                squeeze(sponge, add(base, CHALLENGE_2_OFFSET), CHALLENGE_2_WORDS)
            }

            function transposeMatrix(matrix) {
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 128)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 4096)
                        let t := and(xor(shr(128, mload(top)), mload(bottom)), 0xffffffffffffffffffffffffffffffff)
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(128, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 64)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 2048)
                        let t :=
                            and(
                                xor(shr(64, mload(top)), mload(bottom)),
                                0xffffffffffffffff0000000000000000ffffffffffffffff
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(64, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 32)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 1024)
                        let t :=
                            and(
                                xor(shr(32, mload(top)), mload(bottom)),
                                0xffffffff00000000ffffffff00000000ffffffff00000000ffffffff
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(32, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 16)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 512)
                        let t :=
                            and(
                                xor(shr(16, mload(top)), mload(bottom)),
                                0xffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(16, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 8)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 256)
                        let t :=
                            and(
                                xor(shr(8, mload(top)), mload(bottom)),
                                0xff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff00ff
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(8, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 4)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 128)
                        let t :=
                            and(
                                xor(shr(4, mload(top)), mload(bottom)),
                                0xf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(4, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 2)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 64)
                        let t :=
                            and(
                                xor(shr(2, mload(top)), mload(bottom)),
                                0x3333333333333333333333333333333333333333333333333333333333333333
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(2, t)))
                    }
                }
                for { let j := 0 } lt(j, 256) { j := add(j, 1) } {
                    if iszero(and(j, 1)) {
                        let top := add(matrix, shl(5, j))
                        let bottom := add(top, 32)
                        let t :=
                            and(
                                xor(shr(1, mload(top)), mload(bottom)),
                                0x5555555555555555555555555555555555555555555555555555555555555555
                            )
                        mstore(bottom, xor(mload(bottom), t))
                        mstore(top, xor(mload(top), shl(1, t)))
                    }
                }
            }

            function voleToField(base, signatureOffset, delta) {
                let matrix := add(base, TRANSPOSE_OFFSET)
                let field := add(base, FIELD_OFFSET)
                for { let part := 0 } lt(part, TRANSPOSE_BLOCKS) { part := add(part, 1) } {
                    for { let row := 0 } lt(row, LAMBDA) { row := add(row, 1) } {
                        let source := add(add(base, Q_OFFSET), add(mul(row, VOLE_ROW_STRIDE), shl(5, part)))
                        mstore(add(matrix, shl(5, row)), mload(source))
                        mstore(add(matrix, shl(5, add(row, LAMBDA))), 0)
                    }
                    transposeMatrix(matrix)
                    for { let bit := 0 } lt(bit, 256) { bit := add(bit, 1) } {
                        let element := add(shl(3, add(shl(5, part), sub(31, shr(3, bit)))), and(bit, 7))
                        if lt(element, FIELD_ELEMENTS) {
                            mstore(add(field, shl(5, element)), mload(add(matrix, shl(5, bit))))
                        }
                    }
                }
                for { let element := 0 } lt(element, WITNESS_BITS) { element := add(element, 1) } {
                    let value := shr(248, calldataload(add(add(signatureOffset, D_OFFSET), shr(3, element))))
                    if and(shr(and(element, 7), value), 1) {
                        let slot := add(field, shl(5, element))
                        mstore(slot, xor(mload(slot), delta))
                    }
                }
            }

            function doubleField(a) -> doubled {
                doubled := and(xor(shl(1, a), mul(shr(127, a), GF128_REDUCTION)), MASK_128)
            }

            function sumPoly(field, start) -> sum {
                let first := add(field, shl(5, start))
                sum := mload(add(first, shl(5, sub(LAMBDA, 1))))
                for { let index := sub(LAMBDA, 1) } index { index := sub(index, 1) } {
                    sum := xor(doubleField(sum), mload(add(first, shl(5, sub(index, 1)))))
                }
            }

            function zkUpdate(base, value) {
                let hasher := add(base, HASHER_OFFSET)
                mstore(hasher, xor(gmul(base, mload(hasher), mload(add(hasher, HASHER_S))), value))
                let h1 := add(hasher, 32)
                mstore(h1, xor(gmul(base, mload(h1), mload(add(hasher, HASHER_T))), value))
            }

            function hasherDelta(base) -> value {
                value := mload(add(base, add(HASHER_OFFSET, HASHER_DELTA)))
            }

            function hasherDeltaSquared(base) -> value {
                value := mload(add(base, add(HASHER_OFFSET, HASHER_DELTA_SQUARED)))
            }

            function byteCombine(base, bits) -> combined {
                let alpha := add(base, ALPHA_OFFSET)
                combined := mload(bits)
                for { let index := 1 } lt(index, 8) { index := add(index, 1) } {
                    combined := xor(
                        combined,
                        gmul(base, mload(add(alpha, shl(5, sub(index, 1)))), mload(add(bits, shl(5, index))))
                    )
                }
            }

            function byteCombineBits(base, value) -> combined {
                let alpha := add(base, ALPHA_OFFSET)
                combined := and(value, 1)
                for { let index := 1 } lt(index, 8) { index := add(index, 1) } {
                    if and(shr(index, value), 1) { combined := xor(combined, mload(add(alpha, shl(5, sub(index, 1))))) }
                }
            }

            function squareByte(x, squared) {
                let x4 := mload(add(x, 128))
                let x5 := mload(add(x, 160))
                let x6 := mload(add(x, 192))
                let x7 := mload(add(x, 224))
                let s7 := xor(x6, x7)
                let s1 := xor(x4, s7)
                mstore(squared, xor(mload(x), xor(x4, x6)))
                mstore(add(squared, 32), s1)
                mstore(add(squared, 64), xor(mload(add(x, 32)), x5))
                mstore(add(squared, 96), xor(x5, s1))
                mstore(add(squared, 128), xor(mload(add(x, 64)), xor(x4, x7)))
                mstore(add(squared, 160), xor(x5, x6))
                mstore(add(squared, 192), xor(mload(add(x, 96)), x5))
                mstore(add(squared, 224), s7)
            }

            function copyWords(target, source, words) {
                mcopy(target, source, shl(5, words))
            }

            function constantBits(base, target, value) {
                let d := hasherDelta(base)
                for { let index := 0 } lt(index, STATE_BITS) { index := add(index, 1) } {
                    let bit := and(shr(add(sub(120, shl(3, shr(3, index))), and(index, 7)), value), 1)
                    mstore(add(target, shl(5, index)), mul(bit, d))
                }
            }

            function addBits(target, left, right) {
                for { let index := 0 } lt(index, STATE_BITS) { index := add(index, 1) } {
                    let offset := shl(5, index)
                    mstore(add(target, offset), xor(mload(add(left, offset)), mload(add(right, offset))))
                }
            }

            function conjugatesOf(base, bits) {
                let x := add(base, X8_OFFSET)
                let y := add(base, Y8_OFFSET)
                let conjugates := add(base, CONJUGATES_OFFSET)
                copyWords(x, bits, 8)
                for { let j := 0 } lt(j, 7) { j := add(j, 1) } {
                    mstore(add(conjugates, shl(5, j)), byteCombine(base, x))
                    squareByte(x, y)
                    copyWords(x, y, 8)
                }
                mstore(add(conjugates, 224), byteCombine(base, x))
            }

            function inverseNormConjugates(base, w) {
                let ys := add(base, YS_OFFSET)
                let betaSquared := add(base, BETA_SQUARED_OFFSET)
                let betaCubed := add(base, BETA_CUBED_OFFSET)
                for { let j := 0 } lt(j, 4) { j := add(j, 1) } {
                    let value := xor(mload(w), gmul(base, mload(add(betaSquared, shl(5, j))), mload(add(w, 32))))
                    value := xor(value, gmul(base, mload(add(betaSquared, shl(5, add(j, 1)))), mload(add(w, 64))))
                    value := xor(value, gmul(base, mload(add(betaCubed, shl(5, j))), mload(add(w, 96))))
                    mstore(add(ys, shl(5, j)), value)
                }
            }

            function evenRound(base, state, witness, statePrime) {
                let conjugates := add(base, CONJUGATES_OFFSET)
                let ys := add(base, YS_OFFSET)
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    conjugatesOf(base, add(state, shl(8, index)))
                    inverseNormConjugates(base, add(witness, shl(7, index)))
                    let norm :=
                        gmul(base, gmul(base, mload(ys), mload(add(conjugates, 32))), mload(add(conjugates, 128)))
                    zkUpdate(base, xor(norm, gmul(base, hasherDeltaSquared(base), mload(conjugates))))
                    for { let j := 0 } lt(j, 8) { j := add(j, 1) } {
                        let product :=
                            gmul(
                                base,
                                mload(add(conjugates, shl(5, and(add(j, 4), 7)))),
                                mload(add(ys, shl(5, and(j, 3))))
                            )
                        mstore(add(statePrime, shl(5, add(shl(3, index), j))), product)
                    }
                }
            }

            function sBoxAffine(base, statePrime, squared) {
                let sigma := add(base, SIGMA_OFFSET)
                if squared { sigma := add(base, SIGMA_SQUARED_OFFSET) }
                let constant := gmul(base, mload(add(sigma, 256)), hasherDeltaSquared(base))
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    let value := constant
                    for { let bit := 0 } lt(bit, 8) { bit := add(bit, 1) } {
                        let element := mload(add(statePrime, shl(5, add(shl(3, index), and(add(bit, squared), 7)))))
                        value := xor(value, gmul(base, element, mload(add(sigma, shl(5, bit)))))
                    }
                    mstore(add(add(base, SBOX_OUT_OFFSET), shl(5, index)), value)
                }
            }

            function mixColumns(base, output, squared) {
                let two := mload(add(add(base, ALPHA_OFFSET), shl(5, squared)))
                for { let column := 0 } lt(column, 4) { column := add(column, 1) } {
                    let pointer := add(output, shl(7, column))
                    let a0 := mload(pointer)
                    let a1 := mload(add(pointer, 32))
                    let a2 := mload(add(pointer, 64))
                    let a3 := mload(add(pointer, 96))
                    mstore(pointer, xor(xor(gmul(base, a0, two), gmul(base, a1, xor(two, 1))), xor(a2, a3)))
                    mstore(add(pointer, 32), xor(xor(gmul(base, a1, two), gmul(base, a2, xor(two, 1))), xor(a0, a3)))
                    mstore(add(pointer, 64), xor(xor(gmul(base, a2, two), gmul(base, a3, xor(two, 1))), xor(a0, a1)))
                    mstore(add(pointer, 96), xor(xor(gmul(base, a0, xor(two, 1)), gmul(base, a3, two)), xor(a1, a2)))
                }
            }

            function aesRoundConstraints(base, statePrime, roundKey, squared, output) {
                sBoxAffine(base, statePrime, squared)
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    let source := add(shl(2, and(add(shr(2, index), and(index, 3)), 3)), and(index, 3))
                    mstore(add(output, shl(5, index)), mload(add(add(base, SBOX_OUT_OFFSET), shl(5, source))))
                }
                mixColumns(base, output, squared)
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    let slot := add(output, shl(5, index))
                    let key := mload(add(roundKey, shl(5, index)))
                    if iszero(squared) { key := gmul(base, key, hasherDelta(base)) }
                    mstore(slot, xor(mload(slot), key))
                }
            }

            function inverseShiftRows(base, sTilde) {
                let s := add(base, S_BITS_OFFSET)
                for { let row := 0 } lt(row, 4) { row := add(row, 1) } {
                    for { let column := 0 } lt(column, 4) { column := add(column, 1) } {
                        let source := add(shl(2, and(sub(add(column, 4), row), 3)), row)
                        copyWords(add(s, shl(8, add(shl(2, column), row))), add(sTilde, shl(8, source)), 8)
                    }
                }
            }

            function inverseAffine(base, bits) {
                let x := add(base, X8_OFFSET)
                let d := hasherDelta(base)
                copyWords(x, bits, 8)
                for { let bit := 0 } lt(bit, 8) { bit := add(bit, 1) } {
                    let value :=
                        xor(mload(add(x, shl(5, and(add(bit, 7), 7)))), mload(add(x, shl(5, and(add(bit, 5), 7)))))
                    value := xor(value, mload(add(x, shl(5, and(add(bit, 2), 7)))))
                    if or(eq(bit, 0), eq(bit, 2)) { value := xor(value, d) }
                    mstore(add(bits, shl(5, bit)), value)
                }
            }

            function oddByteConstraints(base, bits, t0, t1) {
                let si := byteCombine(base, bits)
                squareByte(bits, add(base, SQUARED8_OFFSET))
                let siSquared := byteCombine(base, add(base, SQUARED8_OFFSET))
                zkUpdate(base, xor(gmul(base, hasherDeltaSquared(base), si), gmul(base, siSquared, t0)))
                zkUpdate(base, xor(gmul(base, hasherDelta(base), t0), gmul(base, si, t1)))
            }

            function oddRound(base, sTilde, st0, st1) {
                inverseShiftRows(base, sTilde)
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    let bits := add(add(base, S_BITS_OFFSET), shl(8, index))
                    inverseAffine(base, bits)
                    oddByteConstraints(base, bits, mload(add(st0, shl(5, index))), mload(add(st1, shl(5, index))))
                }
            }

            function bytewiseMixColumns(source, target) {
                for { let index := 0 } lt(index, STATE_BITS) { index := add(index, 1) } {
                    mstore(add(target, shl(5, index)), 0)
                }
                for { let column := 0 } lt(column, 4) { column := add(column, 1) } {
                    for { let row := 0 } lt(row, 4) { row := add(row, 1) } {
                        let a := add(source, shl(5, add(shl(5, column), shl(3, row))))
                        let a7 := mload(add(a, 224))
                        for { let shift := 0 } lt(shift, 2) { shift := add(shift, 1) } {
                            let out := add(target, shl(5, add(shl(5, column), shl(3, and(sub(add(row, 4), shift), 3)))))
                            mstore(out, xor(mload(out), a7))
                            mstore(add(out, 32), xor(mload(add(out, 32)), xor(mload(a), a7)))
                            mstore(add(out, 64), xor(mload(add(out, 64)), mload(add(a, 32))))
                            mstore(add(out, 96), xor(mload(add(out, 96)), xor(mload(add(a, 64)), a7)))
                            mstore(add(out, 128), xor(mload(add(out, 128)), xor(mload(add(a, 96)), a7)))
                            mstore(add(out, 160), xor(mload(add(out, 160)), mload(add(a, 128))))
                            mstore(add(out, 192), xor(mload(add(out, 192)), mload(add(a, 160))))
                            mstore(add(out, 224), xor(mload(add(out, 224)), mload(add(a, 192))))
                        }
                        for { let shift := 1 } lt(shift, 4) { shift := add(shift, 1) } {
                            let out := add(target, shl(5, add(shl(5, column), shl(3, and(add(row, shift), 3)))))
                            for { let bit := 0 } lt(bit, 256) { bit := add(bit, 32) } {
                                mstore(add(out, bit), xor(mload(add(out, bit)), mload(add(a, bit))))
                            }
                        }
                    }
                }
            }

            function roundKeyBytes(base, roundKey) {
                let bytes := add(base, ROUND_KEY_BYTES_OFFSET)
                let squares := add(base, ROUND_KEY_SQUARES_OFFSET)
                let d := hasherDelta(base)
                for { let index := 0 } lt(index, STATE_BYTES) { index := add(index, 1) } {
                    let value := gmul(base, d, byteCombineBits(base, byte(add(16, index), roundKey)))
                    mstore(add(bytes, shl(5, index)), value)
                    mstore(add(squares, shl(5, index)), gmul(base, value, value))
                }
            }

            function roundPair(base, pair) {
                let field := add(base, FIELD_OFFSET)
                let roundKeys := add(base, OWF_ROUND_KEYS_OFFSET)
                let witness := add(KEY_WITNESS_BITS, mul(ROUND_PAIR_WITNESS_BITS, pair))
                evenRound(base, add(base, STATE_OFFSET), add(field, shl(5, witness)), add(base, STATE_PRIME_OFFSET))
                roundKeyBytes(base, mload(add(roundKeys, shl(5, add(shl(1, pair), 1)))))
                let st0 := add(base, ST0_OFFSET)
                let st1 := add(base, ST1_OFFSET)
                aesRoundConstraints(base, add(base, STATE_PRIME_OFFSET), add(base, ROUND_KEY_BYTES_OFFSET), 0, st0)
                aesRoundConstraints(base, add(base, STATE_PRIME_OFFSET), add(base, ROUND_KEY_SQUARES_OFFSET), 1, st1)
                let keyBits := add(base, KEY_BITS_OFFSET)
                constantBits(base, keyBits, mload(add(roundKeys, shl(5, add(shl(1, pair), 2)))))
                switch lt(pair, sub(ROUND_PAIRS, 1))
                case 1 {
                    let sTilde := add(field, shl(5, add(witness, INVERSE_NORM_BITS)))
                    oddRound(base, sTilde, st0, st1)
                    bytewiseMixColumns(sTilde, add(base, STATE_OFFSET))
                    addBits(add(base, STATE_OFFSET), add(base, STATE_OFFSET), keyBits)
                }
                default {
                    addBits(keyBits, add(base, OUTPUT_BITS_OFFSET), keyBits)
                    oddRound(base, keyBits, st0, st1)
                }
            }

            function owfConstraints(base, publicKeyOffset) {
                let field := add(base, FIELD_OFFSET)
                zkUpdate(base, gmul(base, gmul(base, hasherDelta(base), mload(field)), mload(add(field, 32))))
                let roundKeys := add(base, OWF_ROUND_KEYS_OFFSET)
                aesExpand(add(base, SBOX_OFFSET), roundKeys, shr(128, calldataload(publicKeyOffset)))
                let keyBits := add(base, KEY_BITS_OFFSET)
                constantBits(base, keyBits, shr(128, calldataload(add(publicKeyOffset, OWF_INPUT_BYTES))))
                addBits(add(base, OUTPUT_BITS_OFFSET), field, keyBits)
                constantBits(base, keyBits, mload(roundKeys))
                addBits(add(base, STATE_OFFSET), field, keyBits)
                for { let pair := 0 } lt(pair, ROUND_PAIRS) { pair := add(pair, 1) } { roundPair(base, pair) }
            }

            function aesVerify(base, publicKeyOffset, signatureOffset) -> a0 {
                let d := reverse128(shr(128, calldataload(add(signatureOffset, CHALLENGE_3_SIGNATURE_OFFSET))))
                voleToField(base, signatureOffset, d)
                let field := add(base, FIELD_OFFSET)
                let qStar :=
                    xor(gmul(base, d, sumPoly(field, MASK_STAR_1_ELEMENT)), sumPoly(field, MASK_STAR_0_ELEMENT))
                let hasher := add(base, HASHER_OFFSET)
                let challenge := add(base, CHALLENGE_2_OFFSET)
                mstore(hasher, 0)
                mstore(add(hasher, 32), 0)
                mstore(add(hasher, HASHER_R0), littleEndian128(challenge))
                mstore(add(hasher, HASHER_R1), littleEndian128(add(challenge, 16)))
                mstore(add(hasher, HASHER_S), littleEndian128(add(challenge, 32)))
                mstore(add(hasher, HASHER_T), littleEndian64(add(challenge, 48)))
                mstore(add(hasher, HASHER_DELTA), d)
                mstore(add(hasher, HASHER_DELTA_SQUARED), gmul(base, d, d))
                owfConstraints(base, publicKeyOffset)
                let qTilde := xor(gmul(base, mload(add(hasher, HASHER_R0)), mload(hasher)), qStar)
                qTilde := xor(qTilde, gmul(base, mload(add(hasher, HASHER_R1)), mload(add(hasher, 32))))
                let a1 := reverse128(shr(128, calldataload(add(signatureOffset, A1_OFFSET))))
                let a2 := reverse128(shr(128, calldataload(add(signatureOffset, A2_OFFSET))))
                a0 := xor(qTilde, xor(gmul(base, d, a1), gmul(base, hasherDeltaSquared(base), a2)))
            }

            function verifyFaest(base, publicKeyOffset, messagePointer, signatureOffset) -> ok {
                if byte(0, calldataload(add(signatureOffset, CHALLENGE_3_LAST_BYTE_OFFSET))) { leave }
                buildTables(base)
                {
                    let table := add(base, ALPHA_OFFSET)
                    mstore(add(table, 0), 0x053d8555a9979a1ca13fe8ac5560ce0d)
                    mstore(add(table, 32), 0x4cf4b7439cbfbb84ec7759ca3488aee1)
                    mstore(add(table, 64), 0x35ad604f7d51d2c6bfcf02ae363946a8)
                    mstore(add(table, 96), 0x0dcb364640a222fe6b8330483c2e9849)
                    mstore(add(table, 128), 0x549810e11a88dea5252b49277b1b82b4)
                    mstore(add(table, 160), 0xd681a5686c0c1f75c72bf2ef2521ff22)
                    mstore(add(table, 192), 0x0950311a4fb78fe07a7a8e94e136f9bc)
                }
                {
                    let table := add(base, SIGMA_OFFSET)
                    mstore(add(table, 0), 0x4cf4b7439cbfbb84ec7759ca3488aee0)
                    mstore(add(table, 32), 0x35ad604f7d51d2c6bfcf02ae363946a9)
                    mstore(add(table, 64), 0xb32fd29a04c0be084c3607bab51b5aca)
                    mstore(add(table, 96), 0x186ca7a286376521c95c10ed4f932c54)
                    mstore(add(table, 128), 0xca760596e52ed74a1f8e5cdeb7aab282)
                    mstore(add(table, 160), 0x00000000000000000000000000000001)
                    mstore(add(table, 192), 0x1cf7a0fe8922c83fd8a5ae31928b4da1)
                    mstore(add(table, 224), 0x7534634307ce7cbe88fd3d5cb6e7dff9)
                    mstore(add(table, 256), 0x872430dcdf135bcc433f53640b5ab39a)
                }
                {
                    let table := add(base, SIGMA_SQUARED_OFFSET)
                    mstore(add(table, 0), 0x0dcb364640a222fe6b8330483c2e9848)
                    mstore(add(table, 32), 0xd681a5686c0c1f75c72bf2ef2521ff23)
                    mstore(add(table, 64), 0x49c93216352821984d48b16661e860ed)
                    mstore(add(table, 96), 0xf68b54c3d7c88a6cda3bd0e460a50d97)
                    mstore(add(table, 128), 0x9283a13819861c13e1e073c178e70787)
                    mstore(add(table, 160), 0x00000000000000000000000000000001)
                    mstore(add(table, 192), 0xffdb65d9987f058ca0415e708193f42a)
                    mstore(add(table, 224), 0xa3b5c62b6bc263cb4fd6cfb393c620db)
                    mstore(add(table, 256), 0xdaec11278a2c0a891c6e94d79177c893)
                }
                {
                    let table := add(base, BETA_SQUARED_OFFSET)
                    mstore(add(table, 0), 0xdb4a932e2cae3d8baca8c2a7190f676b)
                    mstore(add(table, 32), 0x500317bd159d73bb34d2f7fba603e341)
                    mstore(add(table, 64), 0xf210539fd8dd2772cbc26e38bdbd6c62)
                    mstore(add(table, 96), 0x7959d70ce1ee694253b85b6402b1e849)
                    mstore(add(table, 128), 0xdb4a932e2cae3d8baca8c2a7190f676b)
                }
                {
                    let table := add(base, BETA_CUBED_OFFSET)
                    mstore(add(table, 0), 0x7959d70ce1ee694253b85b6402b1e849)
                    mstore(add(table, 32), 0xdb4a932e2cae3d8baca8c2a7190f676b)
                    mstore(add(table, 64), 0x500317bd159d73bb34d2f7fba603e341)
                    mstore(add(table, 96), 0xf210539fd8dd2772cbc26e38bdbd6c62)
                }
                {
                    let constants := add(base, add(SPONGE_OFFSET, SPONGE_CONSTANTS_OFFSET))
                    mstore(add(constants, 0), 0x0000000000000001)
                    mstore(add(constants, 32), 0x0000000000008082)
                    mstore(add(constants, 64), 0x800000000000808a)
                    mstore(add(constants, 96), 0x8000000080008000)
                    mstore(add(constants, 128), 0x000000000000808b)
                    mstore(add(constants, 160), 0x0000000080000001)
                    mstore(add(constants, 192), 0x8000000080008081)
                    mstore(add(constants, 224), 0x8000000000008009)
                    mstore(add(constants, 256), 0x000000000000008a)
                    mstore(add(constants, 288), 0x0000000000000088)
                    mstore(add(constants, 320), 0x0000000080008009)
                    mstore(add(constants, 352), 0x000000008000000a)
                    mstore(add(constants, 384), 0x000000008000808b)
                    mstore(add(constants, 416), 0x800000000000008b)
                    mstore(add(constants, 448), 0x8000000000008089)
                    mstore(add(constants, 480), 0x8000000000008003)
                    mstore(add(constants, 512), 0x8000000000008002)
                    mstore(add(constants, 544), 0x8000000000000080)
                    mstore(add(constants, 576), 0x000000000000800a)
                    mstore(add(constants, 608), 0x800000008000000a)
                    mstore(add(constants, 640), 0x8000000080008081)
                    mstore(add(constants, 672), 0x8000000000008080)
                    mstore(add(constants, 704), 0x0000000080000001)
                    mstore(add(constants, 736), 0x8000000080008008)
                }
                let sponge := add(base, SPONGE_OFFSET)
                spongeReset(sponge)
                absorbCalldata(sponge, publicKeyOffset, PUBLIC_KEY_BYTES)
                absorbMemory(sponge, add(messagePointer, 32), mload(messagePointer))
                spongeFinish(sponge, H2_0)
                squeeze(sponge, add(base, MU_OFFSET), 1)
                spongeReset(sponge)
                absorbCalldata(sponge, add(signatureOffset, IV_PRE_OFFSET), IV_BYTES)
                spongeFinish(sponge, H4)
                squeeze(sponge, add(base, IV_BUFFER_OFFSET), 1)
                let iv := shr(128, mload(add(base, IV_BUFFER_OFFSET)))
                decodeChallenge(base, signatureOffset)
                if iszero(reconstructKeys(base, signatureOffset)) { leave }
                expandTree(base, iv)
                let q := add(base, Q_OFFSET)
                for { let offset := 0 } lt(offset, Q_BYTES) { offset := add(offset, 32) } { mstore(add(q, offset), 0) }
                let column := 0
                for { let tree := 0 } lt(tree, TAU) { tree := add(tree, 1) } {
                    commitTree(base, signatureOffset, iv, tree, column)
                    column := add(column, treeDepth(tree))
                }
                spongeReset(sponge)
                absorbMemory(sponge, add(base, TREE_HASHES_OFFSET), mul(TAU, COMMITMENT_BYTES))
                spongeFinish(sponge, H1)
                squeeze(sponge, add(base, HCOM_OFFSET), 1)
                spongeReset(sponge)
                absorbMemory(sponge, add(base, MU_OFFSET), COMMITMENT_BYTES)
                absorbMemory(sponge, add(base, HCOM_OFFSET), COMMITMENT_BYTES)
                absorbCalldata(sponge, add(signatureOffset, CORRECTIONS_OFFSET), CORRECTIONS_BYTES)
                absorbMemory(sponge, add(base, IV_BUFFER_OFFSET), IV_BYTES)
                spongeFinish(sponge, H2_1)
                squeeze(sponge, add(base, CHALLENGE_1_OFFSET), CHALLENGE_1_WORDS)
                challenge2(base, signatureOffset)
                let a0 := aesVerify(base, publicKeyOffset, signatureOffset)
                spongeReset(sponge)
                absorbMemory(sponge, add(base, CHALLENGE_2_OFFSET), CHALLENGE_2_BYTES)
                let scratch := add(base, SCRATCH_OFFSET)
                mstore(scratch, shl(128, reverse128(a0)))
                absorbMemory(sponge, scratch, LAMBDA_BYTES)
                absorbCalldata(sponge, add(signatureOffset, A1_OFFSET), shl(1, LAMBDA_BYTES))
                absorbCalldata(sponge, add(signatureOffset, COUNTER_OFFSET), COUNTER_BYTES)
                spongeFinish(sponge, H2_3)
                squeeze(sponge, add(base, CHALLENGE_3_OFFSET), 1)
                let expected := shr(128, calldataload(add(signatureOffset, CHALLENGE_3_SIGNATURE_OFFSET)))
                ok := eq(shr(128, mload(add(base, CHALLENGE_3_OFFSET))), expected)
            }

            if and(eq(publicKey.length, PUBLIC_KEY_BYTES), eq(signature.length, SIGNATURE_BYTES)) {
                let base := and(add(mload(0x40), 31), not(31))
                valid := verifyFaest(base, publicKey.offset, message, signature.offset)
            }
        }
    }
}
