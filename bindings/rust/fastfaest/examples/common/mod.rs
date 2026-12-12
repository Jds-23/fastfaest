use std::fs;
use std::path::PathBuf;

use fastfaest::rand_core::{Rng, SeedableRng};
use fastfaest::{
    KeyPair, PUBLIC_KEY_LENGTH_BYTES, RANDOMNESS_LENGTH_BYTES, SECRET_KEY_LENGTH_BYTES,
    SIGNATURE_LENGTH_BYTES,
};
use nist_pqc_seeded_rng::NistPqcAes256CtrRng;

pub const KAT_ENTRY_COUNT: usize = 100;
pub const DRBG_SEED_LENGTH_BYTES: usize = 48;
const KAT_HEADER: &str = "# faest_em_128f";

#[derive(Default)]
pub struct KatEntry {
    pub count: usize,
    pub seed: Vec<u8>,
    pub message: Vec<u8>,
    pub public_key: Vec<u8>,
    pub secret_key: Vec<u8>,
    pub signature: Vec<u8>,
}

pub fn repository_path(relative: &str) -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../..")
        .join(relative)
}

pub fn read_kat_file() -> Vec<KatEntry> {
    let text = fs::read_to_string(repository_path("vectors/PQCsignKAT_faest_em_128f.rsp"))
        .expect("KAT file readable");
    let mut lines = text.lines();
    assert_eq!(lines.next(), Some(KAT_HEADER));
    let mut entries = Vec::with_capacity(KAT_ENTRY_COUNT);
    let mut entry = KatEntry::default();
    let mut message_length_bytes = 0;
    let mut signed_message_length_bytes = 0;
    for line in lines.filter(|line| !line.is_empty()) {
        let (kind, value) = line.split_once(" = ").expect("KAT line is kind = value");
        match kind {
            "count" => entry.count = value.parse().expect("count"),
            "seed" => entry.seed = hex::decode(value).expect("seed hex"),
            "mlen" => message_length_bytes = value.parse().expect("mlen"),
            "msg" => entry.message = hex::decode(value).expect("msg hex"),
            "pk" => entry.public_key = hex::decode(value).expect("pk hex"),
            "sk" => entry.secret_key = hex::decode(value).expect("sk hex"),
            "smlen" => signed_message_length_bytes = value.parse().expect("smlen"),
            "sm" => {
                let signed_message = hex::decode(value).expect("sm hex");
                assert_eq!(signed_message.len(), signed_message_length_bytes);
                assert_eq!(entry.message.len(), message_length_bytes);
                let (message, signature) = signed_message.split_at(message_length_bytes);
                assert_eq!(message, entry.message.as_slice());
                entry.signature = signature.to_vec();
                check_entry(&entry, entries.len());
                entries.push(std::mem::take(&mut entry));
            }
            _ => panic!("unknown KAT field {kind}"),
        }
    }
    assert_eq!(entries.len(), KAT_ENTRY_COUNT);
    entries
}

fn check_entry(entry: &KatEntry, index: usize) {
    assert_eq!(entry.count, index);
    assert_eq!(entry.seed.len(), DRBG_SEED_LENGTH_BYTES);
    assert_eq!(entry.public_key.len(), PUBLIC_KEY_LENGTH_BYTES);
    assert_eq!(entry.secret_key.len(), SECRET_KEY_LENGTH_BYTES);
    assert_eq!(entry.signature.len(), SIGNATURE_LENGTH_BYTES);
}

pub fn replay_drbg(entry: &KatEntry) -> (KeyPair, [u8; RANDOMNESS_LENGTH_BYTES]) {
    let seed: [u8; DRBG_SEED_LENGTH_BYTES] = entry.seed.as_slice().try_into().expect("seed length");
    let mut drbg = NistPqcAes256CtrRng::from_seed(seed.into());
    let key_pair = fastfaest::keygen(&mut drbg);
    let mut randomness = [0u8; RANDOMNESS_LENGTH_BYTES];
    drbg.fill_bytes(&mut randomness);
    (key_pair, randomness)
}
