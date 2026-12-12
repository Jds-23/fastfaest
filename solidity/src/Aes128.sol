pragma solidity ^0.8.24;

library Aes128 {
    uint256 internal constant BLOCK_BYTES = 16;
    uint256 internal constant ROUNDS = 10;
    uint256 internal constant ROUND_KEYS = ROUNDS + 1;
    uint256 internal constant WORD_BITS = 32;
    uint256 internal constant WORD_MASK = 0xffffffff;
    uint256 internal constant BLOCK_MASK = (1 << 128) - 1;
    uint256 internal constant REDUCTION_POLYNOMIAL = 0x11b;
    uint256 internal constant BYTE_OVERFLOW = 0x100;
    uint256 internal constant FIRST_ROUND_CONSTANT = 1;
    uint256 internal constant TABLE_ENTRIES = 256;
    uint256 internal constant TABLE_BYTES = 8192;
    uint256 internal constant ROUND_TABLES = 4;
    uint256 internal constant SBOX_TABLE = ROUND_TABLES;
    uint256 internal constant TABLES_BYTES = (ROUND_TABLES + 1) * TABLE_BYTES;
    uint256 internal constant COUNTER_SHIFT = 96;

    bytes internal constant SBOX = hex"637c777bf26b6fc53001672bfed7ab76ca82c97dfa5947f0add4a2af9ca472c0"
        hex"b7fd9326363ff7cc34a5e5f171d8311504c723c31896059a071280e2eb27b275"
        hex"09832c1a1b6e5aa0523bd6b329e32f8453d100ed20fcb15b6acbbe394a4c58cf"
        hex"d0efaafb434d338545f9027f503c9fa851a3408f929d38f5bcb6da2110fff3d2"
        hex"cd0c13ec5f974417c4a77e3d645d197360814fdc222a908846eeb814de5e0bdb"
        hex"e0323a0a4906245cc2d3ac629195e479e7c8376d8dd54ea96c56f4ea657aae08"
        hex"ba78252e1ca6b4c6e8dd741f4bbd8b8a703eb5664803f60e613557b986c11d9e"
        hex"e1f8981169d98e949b1e87e9ce5528df8ca1890dbfe6426841992d0fb054bb16";

    function xtime(uint256 value) internal pure returns (uint256) {
        value <<= 1;
        if (value & BYTE_OVERFLOW != 0) {
            value ^= REDUCTION_POLYNOMIAL;
        }
        return value;
    }

    function rotateRight8(uint256 word) internal pure returns (uint256) {
        return ((word >> 8) | (word << (WORD_BITS - 8))) & WORD_MASK;
    }

    function storeEntry(bytes memory tables, uint256 table, uint256 index, uint256 value) private pure {
        assembly ("memory-safe") {
            mstore(add(add(tables, 32), add(mul(table, TABLE_BYTES), shl(5, index))), value)
        }
    }

    function newTables() internal pure returns (bytes memory tables) {
        tables = new bytes(TABLES_BYTES);
        bytes memory sbox = SBOX;
        for (uint256 index = 0; index < TABLE_ENTRIES; index++) {
            uint256 substituted = uint8(sbox[index]);
            uint256 doubled = xtime(substituted);
            uint256 entry = (doubled << 24) | (substituted << 16) | (substituted << 8) | (doubled ^ substituted);
            for (uint256 table = 0; table < ROUND_TABLES; table++) {
                storeEntry(tables, table, index, entry);
                entry = rotateRight8(entry);
            }
            storeEntry(tables, SBOX_TABLE, index, substituted);
        }
    }

    function expandKey(bytes memory tables, uint256 key, uint256[ROUND_KEYS] memory roundKeys) internal pure {
        assembly ("memory-safe") {
            let sbox := add(add(tables, 32), mul(SBOX_TABLE, TABLE_BYTES))
            let roundKey := key
            mstore(roundKeys, roundKey)
            let roundConstant := FIRST_ROUND_CONSTANT
            for { let round := 1 } lt(round, add(ROUNDS, 1)) { round := add(round, 1) } {
                let word :=
                    or(
                        shl(24, mload(add(sbox, shl(5, byte(29, roundKey))))),
                        mload(add(sbox, shl(5, byte(28, roundKey))))
                    )
                word := or(word, shl(16, mload(add(sbox, shl(5, byte(30, roundKey))))))
                word := or(word, shl(8, mload(add(sbox, shl(5, byte(31, roundKey))))))
                roundKey := xor(roundKey, shl(96, xor(word, shl(24, roundConstant))))
                roundKey := xor(roundKey, shr(32, roundKey))
                roundKey := xor(roundKey, shr(64, roundKey))
                mstore(add(roundKeys, shl(5, round)), roundKey)
                roundConstant := shl(1, roundConstant)
                if and(roundConstant, BYTE_OVERFLOW) { roundConstant := xor(roundConstant, REDUCTION_POLYNOMIAL) }
            }
        }
    }

    function encryptBlock(bytes memory tables, uint256[ROUND_KEYS] memory roundKeys, uint256 plaintext)
        internal
        pure
        returns (uint256 ciphertext)
    {
        assembly ("memory-safe") {
            let t0 := add(tables, 32)
            let t1 := add(t0, TABLE_BYTES)
            let t2 := add(t1, TABLE_BYTES)
            let t3 := add(t2, TABLE_BYTES)
            let s := xor(plaintext, mload(roundKeys))
            for { let round := 1 } lt(round, ROUNDS) { round := add(round, 1) } {
                let c0 := xor(mload(add(t0, shl(5, byte(16, s)))), mload(add(t1, shl(5, byte(21, s)))))
                c0 := xor(c0, xor(mload(add(t2, shl(5, byte(26, s)))), mload(add(t3, shl(5, byte(31, s))))))
                let c1 := xor(mload(add(t0, shl(5, byte(20, s)))), mload(add(t1, shl(5, byte(25, s)))))
                c1 := xor(c1, xor(mload(add(t2, shl(5, byte(30, s)))), mload(add(t3, shl(5, byte(19, s))))))
                let c2 := xor(mload(add(t0, shl(5, byte(24, s)))), mload(add(t1, shl(5, byte(29, s)))))
                c2 := xor(c2, xor(mload(add(t2, shl(5, byte(18, s)))), mload(add(t3, shl(5, byte(23, s))))))
                let c3 := xor(mload(add(t0, shl(5, byte(28, s)))), mload(add(t1, shl(5, byte(17, s)))))
                c3 := xor(c3, xor(mload(add(t2, shl(5, byte(22, s)))), mload(add(t3, shl(5, byte(27, s))))))
                s := xor(or(or(shl(96, c0), shl(64, c1)), or(shl(32, c2), c3)), mload(add(roundKeys, shl(5, round))))
            }
            let sbox := add(t3, TABLE_BYTES)
            let out :=
                or(shl(24, mload(add(sbox, shl(5, byte(16, s))))), shl(16, mload(add(sbox, shl(5, byte(21, s))))))
            out := or(out, or(shl(8, mload(add(sbox, shl(5, byte(26, s))))), mload(add(sbox, shl(5, byte(31, s))))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(20, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(25, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(30, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(19, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(24, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(29, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(18, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(23, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(28, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(17, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(22, s)))))
            out := or(shl(8, out), mload(add(sbox, shl(5, byte(27, s)))))
            ciphertext := xor(out, mload(add(roundKeys, shl(5, ROUNDS))))
        }
    }

    function littleEndian32(uint256 word) internal pure returns (uint256) {
        return ((word & 0xff) << 24) | ((word & 0xff00) << 8) | ((word >> 8) & 0xff00) | ((word >> 24) & 0xff);
    }

    function addLittleEndian32(uint256 block_, uint256 shift, uint256 addend) internal pure returns (uint256) {
        uint256 word = (littleEndian32((block_ >> shift) & WORD_MASK) + addend) & WORD_MASK;
        return (block_ & ~(WORD_MASK << shift)) | (littleEndian32(word) << shift);
    }

    function counterBlock(uint256 iv, uint256 tweak, uint256 counter) internal pure returns (uint256) {
        return addLittleEndian32(addLittleEndian32(iv, 0, tweak), COUNTER_SHIFT, counter);
    }

    function prg(
        bytes memory tables,
        uint256[ROUND_KEYS] memory roundKeys,
        uint256 iv,
        uint256 tweak,
        bytes memory output
    ) internal pure {
        uint256 blocks = (output.length + BLOCK_BYTES - 1) / BLOCK_BYTES;
        for (uint256 counter = 0; counter < blocks; counter++) {
            uint256 keystream = encryptBlock(tables, roundKeys, counterBlock(iv, tweak, counter));
            uint256 offset = counter * BLOCK_BYTES;
            uint256 count = output.length - offset < BLOCK_BYTES ? output.length - offset : BLOCK_BYTES;
            assembly ("memory-safe") {
                let pointer := add(add(output, 32), offset)
                let kept := shr(shl(3, count), not(0))
                mstore(pointer, or(and(shl(128, keystream), not(kept)), and(mload(pointer), kept)))
            }
        }
    }
}
