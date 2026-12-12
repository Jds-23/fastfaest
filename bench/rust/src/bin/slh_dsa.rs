use std::fs;
use std::hint::black_box;
use std::path::PathBuf;

use getrandom::SysRng;
use slh_dsa::signature::rand_core::UnwrapErr;
use slh_dsa::signature::{Keypair, Signer, Verifier};
use slh_dsa::{Sha2_128s, SigningKey};

#[path = "../timing.rs"]
mod timing;

use timing::median_microseconds;

const KEYGEN_RUNS: usize = 11;
const SIGN_RUNS: usize = 11;
const VERIFY_RUNS: usize = 101;
const MESSAGE_LENGTH_BYTES: usize = 32;
const MESSAGE_BYTE: u8 = 0x5a;
const SIGNATURE_LENGTH_BYTES: usize = 7856;
const PUBLIC_KEY_LENGTH_BYTES: usize = 32;
const SLH_DSA_VERSION: &str = "0.2.0";

fn main() {
    let mut rng = UnwrapErr(SysRng);
    let message = [MESSAGE_BYTE; MESSAGE_LENGTH_BYTES];
    let signing_key = SigningKey::<Sha2_128s>::new(&mut rng);
    let verifying_key = signing_key.verifying_key();
    let signature = signing_key.try_sign(&message).expect("sign");
    let signature_bytes = signature.to_bytes();
    assert_eq!(signature_bytes.len(), SIGNATURE_LENGTH_BYTES);
    assert_eq!(verifying_key.to_bytes().len(), PUBLIC_KEY_LENGTH_BYTES);
    assert!(verifying_key.verify(&message, &signature).is_ok());
    let signature_zero_bytes = signature_bytes.iter().filter(|byte| **byte == 0).count();
    assert!(signature_zero_bytes <= SIGNATURE_LENGTH_BYTES);

    let keygen = median_microseconds(KEYGEN_RUNS, || {
        black_box(SigningKey::<Sha2_128s>::new(&mut rng));
    });
    let sign = median_microseconds(SIGN_RUNS, || {
        black_box(black_box(&signing_key).try_sign(&message).expect("sign"));
    });
    let verify = median_microseconds(VERIFY_RUNS, || {
        assert!(
            black_box(&verifying_key)
                .verify(&message, &signature)
                .is_ok()
        );
    });

    let json = format!(
        "{{\n \"implementation\": \"Rust slh-dsa {}\",\n \"parameter_set\": \"SLH-DSA-SHA2-128s\",\n \"os\": \"{}\",\n \"arch\": \"{}\",\n \"message_bytes\": {},\n \"keygen_runs\": {},\n \"sign_runs\": {},\n \"verify_runs\": {},\n \"keygen_us_median\": {:.1},\n \"sign_us_median\": {:.1},\n \"verify_us_median\": {:.1}\n}}\n",
        SLH_DSA_VERSION,
        std::env::consts::OS,
        std::env::consts::ARCH,
        MESSAGE_LENGTH_BYTES,
        KEYGEN_RUNS,
        SIGN_RUNS,
        VERIFY_RUNS,
        keygen,
        sign,
        verify,
    );
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../results/slh_dsa_native.json");
    fs::write(&path, &json).expect("write bench/results/slh_dsa_native.json");
    print!("{json}");
    eprintln!("signature_zero_bytes {signature_zero_bytes}");
}
