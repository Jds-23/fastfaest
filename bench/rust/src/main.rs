use std::fs;
use std::hint::black_box;
use std::path::PathBuf;
use std::time::Instant;

use fastfaest::rand_core::UnwrapErr;
use fastfaest::{RANDOMNESS_LENGTH_BYTES, SIGNATURE_LENGTH_BYTES};
use getrandom::SysRng;

const KEYGEN_RUNS: usize = 1001;
const SIGN_RUNS: usize = 101;
const VERIFY_RUNS: usize = 101;
const WARMUP_RUNS: usize = 5;
const MESSAGE_LENGTH_BYTES: usize = 32;
const MESSAGE_BYTE: u8 = 0x5a;
const MICROSECONDS_PER_SECOND: f64 = 1_000_000.0;

fn median_microseconds(runs: usize, mut operation: impl FnMut()) -> f64 {
    assert!(runs % 2 == 1);
    for _ in 0..WARMUP_RUNS {
        operation();
    }
    let mut samples = Vec::with_capacity(runs);
    for _ in 0..runs {
        let start = Instant::now();
        operation();
        samples.push(start.elapsed().as_secs_f64() * MICROSECONDS_PER_SECOND);
    }
    samples.sort_by(f64::total_cmp);
    assert_eq!(samples.len(), runs);
    samples[runs / 2]
}

fn main() {
    let mut rng = UnwrapErr(SysRng);
    let message = [MESSAGE_BYTE; MESSAGE_LENGTH_BYTES];
    let mut randomness = [0u8; RANDOMNESS_LENGTH_BYTES];
    getrandom::fill(&mut randomness).expect("system randomness");
    let key_pair = fastfaest::keygen(&mut rng);
    let signature = fastfaest::sign(&key_pair.secret_key, &message, &randomness).expect("sign");
    assert_eq!(signature.len(), SIGNATURE_LENGTH_BYTES);
    assert!(fastfaest::verify(
        &key_pair.public_key,
        &message,
        &signature
    ));

    let keygen = median_microseconds(KEYGEN_RUNS, || {
        black_box(fastfaest::keygen(&mut rng));
    });
    let sign = median_microseconds(SIGN_RUNS, || {
        black_box(
            fastfaest::sign(black_box(&key_pair.secret_key), &message, &randomness).expect("sign"),
        );
    });
    let verify = median_microseconds(VERIFY_RUNS, || {
        assert!(fastfaest::verify(
            black_box(&key_pair.public_key),
            &message,
            &signature
        ));
    });

    let json = format!(
        "{{\n \"implementation\": \"Rust\",\n \"parameter_set\": \"FAEST-EM-128f\",\n \"os\": \"{}\",\n \"arch\": \"{}\",\n \"message_bytes\": {},\n \"keygen_runs\": {},\n \"sign_runs\": {},\n \"verify_runs\": {},\n \"keygen_us_median\": {:.1},\n \"sign_us_median\": {:.1},\n \"verify_us_median\": {:.1}\n}}\n",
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
    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../results/native.json");
    fs::write(&path, &json).expect("write bench/results/native.json");
    print!("{json}");
}
