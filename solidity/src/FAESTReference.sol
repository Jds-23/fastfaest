pragma solidity ^0.8.24;

import {Aes128} from "./Aes128.sol";
import {Gf128} from "./Gf128.sol";
import {Keccak} from "./Keccak.sol";

library FAESTReference {
    uint256 internal constant LAMBDA = 128;
    uint256 internal constant LAMBDA_BYTES = 16;
    uint256 internal constant TAU = 16;
    uint256 internal constant TAU_1 = 8;
    uint256 internal constant K = 8;
    uint256 internal constant LEAVES = 3072;
    uint256 internal constant INTERNAL_NODES = LEAVES - 1;
    uint256 internal constant TREE_NODES = 2 * LEAVES - 1;
    uint256 internal constant T_OPEN = 112;
    uint256 internal constant W_GRIND = 8;
    uint256 internal constant COMMITMENT_BYTES = 2 * LAMBDA_BYTES;
    uint256 internal constant WITNESS_BITS = 960;
    uint256 internal constant WITNESS_BYTES = WITNESS_BITS / 8;
    uint256 internal constant B_BYTES = 2;
    uint256 internal constant VOLE_ROW_BYTES = WITNESS_BYTES + 3 * LAMBDA_BYTES + B_BYTES;
    uint256 internal constant VOLE_HASH_BYTES = LAMBDA_BYTES + B_BYTES;
    uint256 internal constant VOLE_HASH_INPUT_BYTES = VOLE_ROW_BYTES - VOLE_HASH_BYTES;
    uint256 internal constant VOLE_HASH_BLOCKS = (VOLE_HASH_INPUT_BYTES + LAMBDA_BYTES - 1) / LAMBDA_BYTES;
    uint256 internal constant GF64_BYTES = 8;
    uint256 internal constant CHALLENGE_1_BYTES = 5 * LAMBDA_BYTES + GF64_BYTES;
    uint256 internal constant CHALLENGE_2_BYTES = 3 * LAMBDA_BYTES + GF64_BYTES;
    uint256 internal constant CHALLENGE_3_BYTES = LAMBDA_BYTES;
    uint256 internal constant IV_BYTES = 16;
    uint256 internal constant MU_BYTES = 2 * LAMBDA_BYTES;
    uint256 internal constant COUNTER_BYTES = 4;
    uint256 internal constant OWF_INPUT_BYTES = 16;
    uint256 internal constant OWF_OUTPUT_BYTES = 16;
    uint256 internal constant PUBLIC_KEY_BYTES = OWF_INPUT_BYTES + OWF_OUTPUT_BYTES;

    uint256 internal constant CORRECTIONS_OFFSET = 0;
    uint256 internal constant CORRECTIONS_BYTES = VOLE_ROW_BYTES * (TAU - 1);
    uint256 internal constant U_TILDE_OFFSET = CORRECTIONS_OFFSET + CORRECTIONS_BYTES;
    uint256 internal constant D_OFFSET = U_TILDE_OFFSET + VOLE_HASH_BYTES;
    uint256 internal constant A1_OFFSET = D_OFFSET + WITNESS_BYTES;
    uint256 internal constant A2_OFFSET = A1_OFFSET + LAMBDA_BYTES;
    uint256 internal constant DECOM_OFFSET = A2_OFFSET + LAMBDA_BYTES;
    uint256 internal constant DECOM_NODES_OFFSET = DECOM_OFFSET + TAU * COMMITMENT_BYTES;
    uint256 internal constant CHALLENGE_3_OFFSET = DECOM_NODES_OFFSET + T_OPEN * LAMBDA_BYTES;
    uint256 internal constant IV_PRE_OFFSET = CHALLENGE_3_OFFSET + CHALLENGE_3_BYTES;
    uint256 internal constant COUNTER_OFFSET = IV_PRE_OFFSET + IV_BYTES;
    uint256 internal constant SIGNATURE_BYTES = COUNTER_OFFSET + COUNTER_BYTES;

    uint8 internal constant H1 = 1;
    uint8 internal constant H2_0 = 8;
    uint8 internal constant H2_1 = 9;
    uint8 internal constant H2_2 = 10;
    uint8 internal constant H2_3 = 11;
    uint8 internal constant H4 = 4;
    uint256 internal constant VOLE_TWEAK_OFFSET = 1 << 31;

    uint256 internal constant AES_ROUNDS = 10;
    uint256 internal constant ROUND_KEYS = AES_ROUNDS + 1;
    uint256 internal constant BETA_SQUARES = 5;
    uint256 internal constant BETA_CUBES = 4;
    uint256 internal constant SIGMAS = 9;
    uint256 internal constant STATE_BYTES = 16;
    uint256 internal constant STATE_BITS = 128;
    uint256 internal constant COLUMNS = 4;
    uint256 internal constant ROWS = 4;
    uint256 internal constant BYTE_BITS = 8;
    uint256 internal constant KEY_WITNESS_BITS = 128;
    uint256 internal constant INVERSE_NORM_BITS = STATE_BITS / 2;
    uint256 internal constant INVERSE_NORM_BITS_PER_BYTE = 4;
    uint256 internal constant ROUND_PAIR_WITNESS_BITS = INVERSE_NORM_BITS + STATE_BITS;
    uint256 internal constant ROUND_PAIRS = AES_ROUNDS / 2;
    uint256 internal constant FIELD_ELEMENTS = WITNESS_BITS + 2 * LAMBDA;
    uint256 internal constant MASK_STAR_0_OFFSET = WITNESS_BITS;
    uint256 internal constant MASK_STAR_1_OFFSET = WITNESS_BITS + LAMBDA;

    struct Context {
        bytes tables;
        uint256[ROUND_KEYS] roundKeys;
        uint256 iv;
    }

    struct ZKHasher {
        uint256 h0;
        uint256 h1;
        uint256 s;
        uint256 t;
        uint256 r0;
        uint256 r1;
        uint256 delta;
        uint256 deltaSquared;
    }

    function verify(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal
        pure
        returns (bool)
    {
        if (publicKey.length != PUBLIC_KEY_BYTES) {
            return false;
        }
        if (signature.length != SIGNATURE_BYTES) {
            return false;
        }
        bytes memory chall3 = signature[CHALLENGE_3_OFFSET:CHALLENGE_3_OFFSET + CHALLENGE_3_BYTES];
        if (!challenge3IsGround(chall3)) {
            return false;
        }
        bytes memory mu = hash(abi.encodePacked(publicKey, message), H2_0, MU_BYTES);
        (bool reconstructed, bytes memory chall1, bytes memory q) = commitments(mu, signature, chall3);
        if (!reconstructed) {
            return false;
        }
        return verifyChallenges(chall1, q, publicKey, signature, chall3);
    }

    function newContext(bytes memory iv) internal pure returns (Context memory context) {
        context.tables = Aes128.newTables();
        context.iv = uint128(bytes16(iv));
    }

    function commitments(bytes memory mu, bytes calldata signature, bytes memory chall3)
        internal
        pure
        returns (bool reconstructed, bytes memory chall1, bytes memory q)
    {
        bytes memory iv = hash(signature[IV_PRE_OFFSET:IV_PRE_OFFSET + IV_BYTES], H4, IV_BYTES);
        Context memory context = newContext(iv);
        uint256[TAU] memory iDelta = decodeChallenge3(chall3);
        bytes memory hcom;
        uint256[] memory keys;
        (reconstructed, hcom, keys) = bavcReconstruct(context, signature, iDelta);
        if (!reconstructed) {
            return (false, chall1, q);
        }
        q = voleReconstruct(context, signature, iDelta, keys);
        chall1 =
            hash(abi.encodePacked(mu, hcom, signature[CORRECTIONS_OFFSET:U_TILDE_OFFSET], iv), H2_1, CHALLENGE_1_BYTES);
    }

    function verifyChallenges(
        bytes memory chall1,
        bytes memory q,
        bytes calldata publicKey,
        bytes calldata signature,
        bytes memory chall3
    ) internal pure returns (bool) {
        bytes memory chall2 = challenge2(chall1, q, signature, chall3);
        uint256 a0Tilde = aesVerify(q, signature, publicKey, chall2, chall3);
        bytes memory a0Bytes = new bytes(LAMBDA_BYTES);
        Gf128.toLittleEndian(a0Tilde, a0Bytes, 0, LAMBDA_BYTES);
        bytes memory chall3Prime = hash(
            abi.encodePacked(chall2, a0Bytes, signature[A1_OFFSET:DECOM_OFFSET], signature[COUNTER_OFFSET:]),
            H2_3,
            CHALLENGE_3_BYTES
        );
        return keccak256(chall3Prime) == keccak256(chall3);
    }

    function hash(bytes memory input, uint8 separator, uint256 outputLength) internal pure returns (bytes memory) {
        return Keccak.shake128(abi.encodePacked(input, separator), outputLength);
    }

    function bitAt(bytes memory data, uint256 index) internal pure returns (uint256) {
        return (uint8(data[index / BYTE_BITS]) >> (index % BYTE_BITS)) & 1;
    }

    function challenge3IsGround(bytes memory chall3) internal pure returns (bool) {
        for (uint256 index = LAMBDA - W_GRIND; index < LAMBDA; index++) {
            if (bitAt(chall3, index) != 0) {
                return false;
            }
        }
        return true;
    }

    function treeDepth(uint256 tree) internal pure returns (uint256) {
        return tree < TAU_1 ? K : K - 1;
    }

    function decodeChallenge3(bytes memory chall3) internal pure returns (uint256[TAU] memory iDelta) {
        uint256 start = 0;
        for (uint256 tree = 0; tree < TAU; tree++) {
            uint256 depth = treeDepth(tree);
            for (uint256 bit = 0; bit < depth; bit++) {
                iDelta[tree] |= bitAt(chall3, start + bit) << bit;
            }
            start += depth;
        }
    }

    function posInTree(uint256 tree, uint256 leaf) internal pure returns (uint256) {
        uint256 half = 1 << (K - 1);
        if (leaf < half) {
            return INTERNAL_NODES + TAU * leaf + tree;
        }
        return INTERNAL_NODES + TAU * half + TAU_1 * (leaf % half) + tree;
    }

    function prg(Context memory context, uint256 key, uint256 tweak, bytes memory output) internal pure {
        Aes128.expandKey(context.tables, key, context.roundKeys);
        Aes128.prg(context.tables, context.roundKeys, context.iv, tweak, output);
    }

    function slice16(bytes memory data, uint256 offset) internal pure returns (bytes16 value) {
        assembly ("memory-safe") {
            value := mload(add(add(data, 32), offset))
        }
    }

    function reconstructKeys(Context memory context, bytes calldata signature, uint256[TAU] memory iDelta)
        internal
        pure
        returns (bool, bool[] memory marked, uint256[] memory keys)
    {
        marked = new bool[](TREE_NODES);
        keys = new uint256[](TREE_NODES);
        for (uint256 tree = 0; tree < TAU; tree++) {
            marked[posInTree(tree, iDelta[tree])] = true;
        }
        uint256 opened = 0;
        for (uint256 node = INTERNAL_NODES; node > 0; node--) {
            uint256 parent = node - 1;
            bool left = marked[2 * parent + 1];
            bool right = marked[2 * parent + 2];
            if (left || right) {
                marked[parent] = true;
            }
            if (left != right) {
                if (opened == T_OPEN) {
                    return (false, marked, keys);
                }
                uint256 offset = DECOM_NODES_OFFSET + opened * LAMBDA_BYTES;
                keys[2 * parent + (left ? 2 : 1)] = uint128(bytes16(signature[offset:offset + LAMBDA_BYTES]));
                opened++;
            }
        }
        for (; opened < T_OPEN; opened++) {
            uint256 offset = DECOM_NODES_OFFSET + opened * LAMBDA_BYTES;
            if (uint128(bytes16(signature[offset:offset + LAMBDA_BYTES])) != 0) {
                return (false, marked, keys);
            }
        }
        bytes memory children = new bytes(2 * LAMBDA_BYTES);
        for (uint256 node = 0; node < INTERNAL_NODES; node++) {
            if (!marked[node]) {
                prg(context, keys[node], node, children);
                keys[2 * node + 1] = uint128(slice16(children, 0));
                keys[2 * node + 2] = uint128(slice16(children, LAMBDA_BYTES));
            }
        }
        return (true, marked, keys);
    }

    function treeHash(
        Context memory context,
        bytes calldata signature,
        bool[] memory marked,
        uint256[] memory keys,
        uint256 tree
    ) internal pure returns (bytes memory) {
        uint256 leaves = 1 << treeDepth(tree);
        bytes memory leafCommitments = new bytes(leaves * COMMITMENT_BYTES);
        bytes memory commitment = new bytes(COMMITMENT_BYTES);
        for (uint256 leaf = 0; leaf < leaves; leaf++) {
            uint256 node = posInTree(tree, leaf);
            if (marked[node]) {
                uint256 offset = DECOM_OFFSET + tree * COMMITMENT_BYTES;
                commitment = signature[offset:offset + COMMITMENT_BYTES];
            } else {
                prg(context, keys[node], tree + INTERNAL_NODES, commitment);
            }
            copyInto(leafCommitments, leaf * COMMITMENT_BYTES, commitment);
        }
        return hash(leafCommitments, H1, COMMITMENT_BYTES);
    }

    function bavcReconstruct(Context memory context, bytes calldata signature, uint256[TAU] memory iDelta)
        internal
        pure
        returns (bool, bytes memory hcom, uint256[] memory keys)
    {
        bool reconstructed;
        bool[] memory marked;
        (reconstructed, marked, keys) = reconstructKeys(context, signature, iDelta);
        if (!reconstructed) {
            return (false, hcom, keys);
        }
        bytes memory treeHashes = new bytes(TAU * COMMITMENT_BYTES);
        for (uint256 tree = 0; tree < TAU; tree++) {
            copyInto(treeHashes, tree * COMMITMENT_BYTES, treeHash(context, signature, marked, keys, tree));
        }
        hcom = hash(treeHashes, H1, COMMITMENT_BYTES);
        return (true, hcom, keys);
    }

    function copyInto(bytes memory target, uint256 offset, bytes memory source) internal pure {
        assert(offset + source.length <= target.length);
        assembly ("memory-safe") {
            mcopy(add(add(target, 32), offset), add(source, 32), mload(source))
        }
    }

    function xorInto(bytes memory target, uint256 offset, bytes memory source) internal pure {
        assembly ("memory-safe") {
            let length := mload(source)
            let destination := add(add(target, 32), offset)
            let from := add(source, 32)
            for { let index := 0 } lt(index, length) { index := add(index, 32) } {
                let word := mload(add(from, index))
                let remaining := sub(length, index)
                if lt(remaining, 32) { word := and(word, not(shr(shl(3, remaining), not(0)))) }
                mstore(add(destination, index), xor(mload(add(destination, index)), word))
            }
        }
    }

    function convertToVole(
        Context memory context,
        bytes memory q,
        uint256[] memory keys,
        uint256 tree,
        uint256 delta,
        uint256 column
    ) internal pure {
        uint256 depth = treeDepth(tree);
        bytes memory expansion = new bytes(VOLE_ROW_BYTES);
        for (uint256 leaf = 0; leaf < 1 << depth; leaf++) {
            if (leaf == delta) {
                continue;
            }
            prg(context, keys[posInTree(tree, leaf)], VOLE_TWEAK_OFFSET + tree, expansion);
            uint256 shifted = leaf ^ delta;
            for (uint256 bit = 0; bit < depth; bit++) {
                if ((shifted >> bit) & 1 == 1) {
                    xorInto(q, (column + bit) * VOLE_ROW_BYTES, expansion);
                }
            }
        }
    }

    function voleReconstruct(
        Context memory context,
        bytes calldata signature,
        uint256[TAU] memory iDelta,
        uint256[] memory keys
    ) internal pure returns (bytes memory q) {
        q = new bytes(LAMBDA * VOLE_ROW_BYTES);
        uint256 column = 0;
        for (uint256 tree = 0; tree < TAU; tree++) {
            convertToVole(context, q, keys, tree, iDelta[tree], column);
            if (tree > 0) {
                uint256 offset = CORRECTIONS_OFFSET + (tree - 1) * VOLE_ROW_BYTES;
                bytes memory correction = signature[offset:offset + VOLE_ROW_BYTES];
                for (uint256 bit = 0; bit < treeDepth(tree); bit++) {
                    if ((iDelta[tree] >> bit) & 1 == 1) {
                        xorInto(q, (column + bit) * VOLE_ROW_BYTES, correction);
                    }
                }
            }
            column += treeDepth(tree);
        }
    }

    function voleHash(bytes memory chall1, bytes memory q, uint256 row) internal pure returns (bytes memory digest) {
        uint256 s = Gf128.fromLittleEndian(chall1, 4 * LAMBDA_BYTES, LAMBDA_BYTES);
        uint256 t = Gf128.fromLittleEndian(chall1, 5 * LAMBDA_BYTES, GF64_BYTES);
        bytes memory input = new bytes(VOLE_HASH_BLOCKS * LAMBDA_BYTES);
        for (uint256 index = 0; index < VOLE_HASH_INPUT_BYTES; index++) {
            input[index] = q[row * VOLE_ROW_BYTES + index];
        }
        uint256 h0 = 0;
        uint256 h1 = 0;
        for (uint256 blockIndex = 0; blockIndex < VOLE_HASH_BLOCKS; blockIndex++) {
            uint256 offset = blockIndex * LAMBDA_BYTES;
            h0 = Gf128.mul(h0, s) ^ Gf128.fromLittleEndian(input, offset, LAMBDA_BYTES);
            h1 = Gf128.mulGf64(h1, t) ^ Gf128.fromLittleEndian(input, offset, GF64_BYTES);
            h1 = Gf128.mulGf64(h1, t) ^ Gf128.fromLittleEndian(input, offset + GF64_BYTES, GF64_BYTES);
        }
        uint256 h2 = Gf128.mul(Gf128.fromLittleEndian(chall1, 0, LAMBDA_BYTES), h0)
            ^ Gf128.mul(Gf128.fromLittleEndian(chall1, LAMBDA_BYTES, LAMBDA_BYTES), h1);
        uint256 h3 = Gf128.mul(Gf128.fromLittleEndian(chall1, 2 * LAMBDA_BYTES, LAMBDA_BYTES), h0)
            ^ Gf128.mul(Gf128.fromLittleEndian(chall1, 3 * LAMBDA_BYTES, LAMBDA_BYTES), h1);
        digest = new bytes(VOLE_HASH_BYTES);
        Gf128.toLittleEndian(h2, digest, 0, LAMBDA_BYTES);
        Gf128.toLittleEndian(h3, digest, LAMBDA_BYTES, B_BYTES);
        for (uint256 index = 0; index < VOLE_HASH_BYTES; index++) {
            digest[index] ^= q[row * VOLE_ROW_BYTES + VOLE_HASH_INPUT_BYTES + index];
        }
    }

    function challenge2(bytes memory chall1, bytes memory q, bytes calldata signature, bytes memory chall3)
        internal
        pure
        returns (bytes memory)
    {
        bytes memory uTilde = signature[U_TILDE_OFFSET:D_OFFSET];
        bytes memory qTildes = new bytes(LAMBDA * VOLE_HASH_BYTES);
        for (uint256 row = 0; row < LAMBDA; row++) {
            bytes memory qTilde = voleHash(chall1, q, row);
            if (bitAt(chall3, row) == 1) {
                xorInto(qTilde, 0, uTilde);
            }
            copyInto(qTildes, row * VOLE_HASH_BYTES, qTilde);
        }
        return hash(abi.encodePacked(chall1, uTilde, qTildes, signature[D_OFFSET:A1_OFFSET]), H2_2, CHALLENGE_2_BYTES);
    }

    function newZKHasher(bytes memory chall2, uint256 delta) internal pure returns (ZKHasher memory hasher) {
        hasher.r0 = Gf128.fromLittleEndian(chall2, 0, LAMBDA_BYTES);
        hasher.r1 = Gf128.fromLittleEndian(chall2, LAMBDA_BYTES, LAMBDA_BYTES);
        hasher.s = Gf128.fromLittleEndian(chall2, 2 * LAMBDA_BYTES, LAMBDA_BYTES);
        hasher.t = Gf128.fromLittleEndian(chall2, 3 * LAMBDA_BYTES, GF64_BYTES);
        hasher.delta = delta;
        hasher.deltaSquared = Gf128.square(delta);
    }

    function zkUpdate(ZKHasher memory hasher, uint256 value) internal pure {
        hasher.h0 = Gf128.mul(hasher.h0, hasher.s) ^ value;
        hasher.h1 = Gf128.mul(hasher.h1, hasher.t) ^ value;
    }

    function zkFinalize(ZKHasher memory hasher, uint256 value) internal pure returns (uint256) {
        return Gf128.mul(hasher.r0, hasher.h0) ^ Gf128.mul(hasher.r1, hasher.h1) ^ value;
    }

    function sumPoly(uint256[] memory field, uint256 start) internal pure returns (uint256 sum) {
        sum = field[start + LAMBDA - 1];
        for (uint256 index = LAMBDA - 1; index > 0; index--) {
            sum = Gf128.mul(sum, 2) ^ field[start + index - 1];
        }
    }

    function voleToField(bytes memory q, bytes calldata signature, uint256 delta)
        internal
        pure
        returns (uint256[] memory field)
    {
        field = new uint256[](FIELD_ELEMENTS);
        for (uint256 row = 0; row < LAMBDA; row++) {
            for (uint256 column = 0; column < FIELD_ELEMENTS / BYTE_BITS; column++) {
                uint256 value = uint8(q[row * VOLE_ROW_BYTES + column]);
                for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                    field[BYTE_BITS * column + bit] |= ((value >> bit) & 1) << row;
                }
            }
        }
        bytes memory d = signature[D_OFFSET:A1_OFFSET];
        for (uint256 index = 0; index < WITNESS_BITS; index++) {
            if (bitAt(d, index) == 1) {
                field[index] ^= delta;
            }
        }
    }

    function aesVerify(
        bytes memory q,
        bytes calldata signature,
        bytes calldata publicKey,
        bytes memory chall2,
        bytes memory chall3
    ) internal pure returns (uint256) {
        uint256 delta = Gf128.fromLittleEndian(chall3, 0, LAMBDA_BYTES);
        uint256[] memory field = voleToField(q, signature, delta);
        uint256 qStar = Gf128.mul(delta, sumPoly(field, MASK_STAR_1_OFFSET)) ^ sumPoly(field, MASK_STAR_0_OFFSET);
        ZKHasher memory hasher = newZKHasher(chall2, delta);
        owfConstraints(hasher, field, publicKey);
        uint256 qTilde = zkFinalize(hasher, qStar);
        uint256 a1 = Gf128.fromLittleEndianCalldata(signature, A1_OFFSET, LAMBDA_BYTES);
        uint256 a2 = Gf128.fromLittleEndianCalldata(signature, A2_OFFSET, LAMBDA_BYTES);
        return qTilde ^ Gf128.mul(delta, a1) ^ Gf128.mul(hasher.deltaSquared, a2);
    }

    function constantCommitments(uint256 value, uint256 delta) internal pure returns (uint256[] memory bits) {
        bits = new uint256[](STATE_BITS);
        for (uint256 index = 0; index < STATE_BITS; index++) {
            uint256 byteValue = (value >> (BYTE_BITS * (STATE_BYTES - 1 - index / BYTE_BITS))) & 0xff;
            if ((byteValue >> (index % BYTE_BITS)) & 1 == 1) {
                bits[index] = delta;
            }
        }
    }

    function addBits(uint256[] memory left, uint256[] memory right) internal pure returns (uint256[] memory sum) {
        sum = new uint256[](STATE_BITS);
        for (uint256 index = 0; index < STATE_BITS; index++) {
            sum[index] = left[index] ^ right[index];
        }
    }

    function slice(uint256[] memory field, uint256 start, uint256 length)
        internal
        pure
        returns (uint256[] memory part)
    {
        part = new uint256[](length);
        for (uint256 index = 0; index < length; index++) {
            part[index] = field[start + index];
        }
    }

    function byteBits(uint256[] memory bits, uint256 byteIndex)
        internal
        pure
        returns (uint256[BYTE_BITS] memory result)
    {
        for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
            result[bit] = bits[BYTE_BITS * byteIndex + bit];
        }
    }

    function owfConstraints(ZKHasher memory hasher, uint256[] memory field, bytes calldata publicKey) internal pure {
        zkUpdate(hasher, Gf128.mul(Gf128.mul(hasher.delta, field[0]), field[1]));
        uint256[ROUND_KEYS] memory roundKeys;
        Aes128.expandKey(Aes128.newTables(), uint128(bytes16(publicKey[:OWF_INPUT_BYTES])), roundKeys);
        uint256[] memory key = slice(field, 0, KEY_WITNESS_BITS);
        uint256[] memory output =
            addBits(key, constantCommitments(uint128(bytes16(publicKey[OWF_INPUT_BYTES:])), hasher.delta));
        uint256[] memory state = addBits(key, constantCommitments(roundKeys[0], hasher.delta));
        for (uint256 pair = 0; pair < ROUND_PAIRS; pair++) {
            (uint256[STATE_BYTES] memory st0, uint256[STATE_BYTES] memory st1) =
                roundPairSBoxOutputs(hasher, state, field, roundKeys[2 * pair + 1], pair);
            uint256[] memory nextKey = constantCommitments(roundKeys[2 * pair + 2], hasher.delta);
            if (pair != ROUND_PAIRS - 1) {
                uint256 sTildeOffset = KEY_WITNESS_BITS + ROUND_PAIR_WITNESS_BITS * pair + INVERSE_NORM_BITS;
                uint256[] memory sTilde = slice(field, sTildeOffset, STATE_BITS);
                encryptionOddRound(hasher, sTilde, st0, st1);
                state = addBits(bytewiseMixColumns(sTilde), nextKey);
            } else {
                encryptionOddRound(hasher, addBits(output, nextKey), st0, st1);
            }
        }
    }

    function roundPairSBoxOutputs(
        ZKHasher memory hasher,
        uint256[] memory state,
        uint256[] memory field,
        uint256 roundKeyValue,
        uint256 pair
    ) internal pure returns (uint256[STATE_BYTES] memory st0, uint256[STATE_BYTES] memory st1) {
        uint256 witnessOffset = KEY_WITNESS_BITS + ROUND_PAIR_WITNESS_BITS * pair;
        uint256[] memory statePrime = encryptionEvenRound(hasher, state, field, witnessOffset);
        uint256[STATE_BYTES] memory roundKey = roundKeyBytes(constantCommitments(roundKeyValue, hasher.delta));
        uint256[STATE_BYTES] memory roundKeySquared;
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            roundKeySquared[index] = Gf128.square(roundKey[index]);
        }
        st0 = aesRound(hasher, statePrime, roundKey, false);
        st1 = aesRound(hasher, statePrime, roundKeySquared, true);
    }

    function roundKeyBytes(uint256[] memory bits) internal pure returns (uint256[STATE_BYTES] memory result) {
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            result[index] = Gf128.byteCombine(byteBits(bits, index));
        }
    }

    function f256F2Conjugates(uint256[BYTE_BITS] memory x)
        internal
        pure
        returns (uint256[BYTE_BITS] memory conjugates)
    {
        for (uint256 index = 0; index < BYTE_BITS - 1; index++) {
            conjugates[index] = Gf128.byteCombine(x);
            x = Gf128.squareByte(x);
        }
        conjugates[BYTE_BITS - 1] = Gf128.byteCombine(x);
    }

    function invNormToConjugates(uint256[] memory field, uint256 offset)
        internal
        pure
        returns (uint256[INVERSE_NORM_BITS_PER_BYTE] memory ys)
    {
        uint256[BETA_SQUARES] memory betaSquares = Gf128.betaSquares();
        uint256[BETA_CUBES] memory betaCubes = Gf128.betaCubes();
        for (uint256 index = 0; index < INVERSE_NORM_BITS_PER_BYTE; index++) {
            ys[index] = field[offset] ^ Gf128.mul(betaSquares[index], field[offset + 1])
                ^ Gf128.mul(betaSquares[index + 1], field[offset + 2]) ^ Gf128.mul(betaCubes[index], field[offset + 3]);
        }
    }

    function encryptionEvenRound(
        ZKHasher memory hasher,
        uint256[] memory state,
        uint256[] memory field,
        uint256 witnessOffset
    ) internal pure returns (uint256[] memory statePrime) {
        statePrime = new uint256[](STATE_BITS);
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            uint256[BYTE_BITS] memory conjugates = f256F2Conjugates(byteBits(state, index));
            uint256[INVERSE_NORM_BITS_PER_BYTE] memory ys =
                invNormToConjugates(field, witnessOffset + INVERSE_NORM_BITS_PER_BYTE * index);
            zkUpdate(
                hasher,
                Gf128.mul(Gf128.mul(ys[0], conjugates[1]), conjugates[4])
                    ^ Gf128.mul(hasher.deltaSquared, conjugates[0])
            );
            for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                statePrime[BYTE_BITS * index + bit] = Gf128.mul(
                    conjugates[(bit + INVERSE_NORM_BITS_PER_BYTE) % BYTE_BITS], ys[bit % INVERSE_NORM_BITS_PER_BYTE]
                );
            }
        }
    }

    function sBoxAffine(ZKHasher memory hasher, uint256[] memory statePrime, bool squared)
        internal
        pure
        returns (uint256[STATE_BYTES] memory result)
    {
        uint256[SIGMAS] memory sigma = squared ? Gf128.sigmaSquares() : Gf128.sigmas();
        uint256 rotation = squared ? 1 : 0;
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            uint256 value = Gf128.mul(sigma[BYTE_BITS], hasher.deltaSquared);
            for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                value ^= Gf128.mul(statePrime[BYTE_BITS * index + (bit + rotation) % BYTE_BITS], sigma[bit]);
            }
            result[index] = value;
        }
    }

    function shiftRows(uint256[STATE_BYTES] memory state) internal pure returns (uint256[STATE_BYTES] memory result) {
        for (uint256 row = 0; row < ROWS; row++) {
            for (uint256 column = 0; column < COLUMNS; column++) {
                result[ROWS * column + row] = state[ROWS * ((column + row) % COLUMNS) + row];
            }
        }
    }

    function mixColumns(uint256[STATE_BYTES] memory state, bool squared) internal pure {
        uint256 alpha = Gf128.alphas()[squared ? 1 : 0];
        uint256 two = alpha;
        uint256 three = alpha ^ 1;
        for (uint256 column = 0; column < COLUMNS; column++) {
            uint256 a0 = state[ROWS * column];
            uint256 a1 = state[ROWS * column + 1];
            uint256 a2 = state[ROWS * column + 2];
            uint256 a3 = state[ROWS * column + 3];
            state[ROWS * column] = Gf128.mul(a0, two) ^ Gf128.mul(a1, three) ^ a2 ^ a3;
            state[ROWS * column + 1] = Gf128.mul(a1, two) ^ Gf128.mul(a2, three) ^ a0 ^ a3;
            state[ROWS * column + 2] = Gf128.mul(a2, two) ^ Gf128.mul(a3, three) ^ a0 ^ a1;
            state[ROWS * column + 3] = Gf128.mul(a0, three) ^ Gf128.mul(a3, two) ^ a1 ^ a2;
        }
    }

    function aesRound(
        ZKHasher memory hasher,
        uint256[] memory statePrime,
        uint256[STATE_BYTES] memory roundKey,
        bool squared
    ) internal pure returns (uint256[STATE_BYTES] memory state) {
        state = shiftRows(sBoxAffine(hasher, statePrime, squared));
        mixColumns(state, squared);
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            state[index] ^= squared ? roundKey[index] : Gf128.mul(roundKey[index], hasher.delta);
        }
    }

    function inverseShiftRows(uint256[] memory state) internal pure returns (uint256[] memory result) {
        result = new uint256[](STATE_BITS);
        for (uint256 row = 0; row < ROWS; row++) {
            for (uint256 column = 0; column < COLUMNS; column++) {
                uint256 source = ROWS * ((COLUMNS + column - row) % COLUMNS) + row;
                for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                    result[BYTE_BITS * (ROWS * column + row) + bit] = state[BYTE_BITS * source + bit];
                }
            }
        }
    }

    function inverseAffine(ZKHasher memory hasher, uint256[] memory state) internal pure {
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            uint256[BYTE_BITS] memory x = byteBits(state, index);
            for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                uint256 value = x[(bit + 7) % BYTE_BITS] ^ x[(bit + 5) % BYTE_BITS] ^ x[(bit + 2) % BYTE_BITS];
                if (bit == 0 || bit == 2) {
                    value ^= hasher.delta;
                }
                state[BYTE_BITS * index + bit] = value;
            }
        }
    }

    function encryptionOddRound(
        ZKHasher memory hasher,
        uint256[] memory sTilde,
        uint256[STATE_BYTES] memory st0,
        uint256[STATE_BYTES] memory st1
    ) internal pure {
        uint256[] memory s = inverseShiftRows(sTilde);
        inverseAffine(hasher, s);
        for (uint256 index = 0; index < STATE_BYTES; index++) {
            uint256[BYTE_BITS] memory bits = byteBits(s, index);
            uint256 si = Gf128.byteCombine(bits);
            uint256 siSquared = Gf128.byteCombineSquared(bits);
            zkUpdate(hasher, Gf128.mul(hasher.deltaSquared, si) ^ Gf128.mul(siSquared, st0[index]));
            zkUpdate(hasher, Gf128.mul(hasher.delta, st0[index]) ^ Gf128.mul(si, st1[index]));
        }
    }

    function bytewiseMixColumns(uint256[] memory state) internal pure returns (uint256[] memory result) {
        result = new uint256[](STATE_BITS);
        for (uint256 column = 0; column < COLUMNS; column++) {
            for (uint256 row = 0; row < ROWS; row++) {
                uint256 offset = STATE_BITS / COLUMNS * column + BYTE_BITS * row;
                uint256[BYTE_BITS] memory a;
                for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                    a[bit] = state[offset + bit];
                }
                uint256[BYTE_BITS] memory b = [a[7], a[0] ^ a[7], a[1], a[2] ^ a[7], a[3] ^ a[7], a[4], a[5], a[6]];
                for (uint256 shift = 0; shift < 2; shift++) {
                    uint256 target = STATE_BITS / COLUMNS * column + BYTE_BITS * ((ROWS + row - shift) % ROWS);
                    for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                        result[target + bit] ^= b[bit];
                    }
                }
                for (uint256 shift = 1; shift < ROWS; shift++) {
                    uint256 target = STATE_BITS / COLUMNS * column + BYTE_BITS * ((row + shift) % ROWS);
                    for (uint256 bit = 0; bit < BYTE_BITS; bit++) {
                        result[target + bit] ^= a[bit];
                    }
                }
            }
        }
    }
}
