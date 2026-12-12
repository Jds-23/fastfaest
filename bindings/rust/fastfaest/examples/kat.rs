mod common;

use std::process::ExitCode;

const FLIPPED_BIT: u8 = 1;

fn main() -> ExitCode {
    let entries = common::read_kat_file();
    let mut mismatch_count = 0;
    for entry in &entries {
        if !check_entry(entry) {
            eprintln!("KAT count {} mismatch", entry.count);
            mismatch_count += 1;
        }
    }
    println!(
        "KAT faest_em_128f: {} of {} entries byte-exact",
        entries.len() - mismatch_count,
        entries.len()
    );
    if mismatch_count == 0 {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}

fn check_entry(entry: &common::KatEntry) -> bool {
    let (key_pair, randomness) = common::replay_drbg(entry);
    let keys_match = key_pair.public_key.as_slice() == entry.public_key.as_slice()
        && key_pair.secret_key.as_slice() == entry.secret_key.as_slice();
    let signature_matches = fastfaest::sign(&entry.secret_key, &entry.message, &randomness)
        .is_ok_and(|signature| signature.as_slice() == entry.signature.as_slice());
    let verifies = fastfaest::verify(&entry.public_key, &entry.message, &entry.signature);
    keys_match && signature_matches && verifies && rejects_tampering(entry)
}

fn rejects_tampering(entry: &common::KatEntry) -> bool {
    let middle = entry.signature.len() / 2;
    let mut signature = entry.signature.clone();
    signature[middle] ^= FLIPPED_BIT;
    let mut message = entry.message.clone();
    message[0] ^= FLIPPED_BIT;
    let short_signature = &entry.signature[..entry.signature.len() - 1];
    let short_public_key = &entry.public_key[..entry.public_key.len() - 1];
    !fastfaest::verify(&entry.public_key, &entry.message, &signature)
        && !fastfaest::verify(&entry.public_key, &message, &entry.signature)
        && !fastfaest::verify(&entry.public_key, &entry.message, short_signature)
        && !fastfaest::verify(short_public_key, &entry.message, &entry.signature)
}
