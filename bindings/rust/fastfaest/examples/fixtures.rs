mod common;

use std::fmt::Write;
use std::fs;

const FIXTURE_COUNT: usize = 4;

fn main() {
    let entries = common::read_kat_file();
    assert!(FIXTURE_COUNT <= entries.len());
    let mut json = String::from("[\n");
    for (index, entry) in entries.iter().take(FIXTURE_COUNT).enumerate() {
        let (key_pair, randomness) = common::replay_drbg(entry);
        assert_eq!(key_pair.public_key.as_slice(), entry.public_key.as_slice());
        assert_eq!(key_pair.secret_key.as_slice(), entry.secret_key.as_slice());
        let separator = if index + 1 == FIXTURE_COUNT { "" } else { "," };
        write!(
            json,
            "  {{\n    \"count\": {},\n    \"publicKey\": \"{}\",\n    \"secretKey\": \"{}\",\n    \"message\": \"{}\",\n    \"randomness\": \"{}\",\n    \"signature\": \"{}\"\n  }}{}\n",
            entry.count,
            hex::encode(&entry.public_key),
            hex::encode(&entry.secret_key),
            hex::encode(&entry.message),
            hex::encode(randomness),
            hex::encode(&entry.signature),
            separator,
        )
        .expect("write to string");
    }
    json.push_str("]\n");
    let directory = common::repository_path("vectors/fixtures");
    fs::create_dir_all(&directory).expect("create fixtures directory");
    fs::write(directory.join("em128f.json"), json).expect("write fixtures");
    println!("wrote {FIXTURE_COUNT} fixtures to vectors/fixtures/em128f.json");
}
