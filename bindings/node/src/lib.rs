use fastfaest::rand_core::UnwrapErr;
use fastfaest::{
    PUBLIC_KEY_LENGTH_BYTES, RANDOMNESS_LENGTH_BYTES, SECRET_KEY_LENGTH_BYTES,
    SIGNATURE_LENGTH_BYTES,
};
use getrandom::SysRng;
use wasm_bindgen::prelude::*;

#[wasm_bindgen(js_name = publicKeyLengthBytes)]
pub fn public_key_length_bytes() -> usize {
    PUBLIC_KEY_LENGTH_BYTES
}

#[wasm_bindgen(js_name = secretKeyLengthBytes)]
pub fn secret_key_length_bytes() -> usize {
    SECRET_KEY_LENGTH_BYTES
}

#[wasm_bindgen(js_name = signatureLengthBytes)]
pub fn signature_length_bytes() -> usize {
    SIGNATURE_LENGTH_BYTES
}

#[wasm_bindgen(js_name = randomnessLengthBytes)]
pub fn randomness_length_bytes() -> usize {
    RANDOMNESS_LENGTH_BYTES
}

#[wasm_bindgen]
pub fn keygen() -> Vec<u8> {
    let key_pair = fastfaest::keygen(&mut UnwrapErr(SysRng));
    let mut keys = Vec::with_capacity(PUBLIC_KEY_LENGTH_BYTES + SECRET_KEY_LENGTH_BYTES);
    keys.extend_from_slice(&key_pair.public_key);
    keys.extend_from_slice(&key_pair.secret_key);
    assert_eq!(
        keys.len(),
        PUBLIC_KEY_LENGTH_BYTES + SECRET_KEY_LENGTH_BYTES
    );
    keys
}

#[wasm_bindgen]
pub fn sign(secret_key: &[u8], message: &[u8]) -> Result<Vec<u8>, JsError> {
    let mut randomness = [0u8; RANDOMNESS_LENGTH_BYTES];
    getrandom::fill(&mut randomness).map_err(|error| JsError::new(&error.to_string()))?;
    sign_with_randomness(secret_key, message, &randomness)
}

#[wasm_bindgen(js_name = signWithRandomness)]
pub fn sign_with_randomness(
    secret_key: &[u8],
    message: &[u8],
    randomness: &[u8],
) -> Result<Vec<u8>, JsError> {
    let signature = fastfaest::sign(secret_key, message, randomness)?;
    Ok(signature.to_vec())
}

#[wasm_bindgen]
pub fn verify(public_key: &[u8], message: &[u8], signature: &[u8]) -> bool {
    fastfaest::verify(public_key, message, signature)
}
