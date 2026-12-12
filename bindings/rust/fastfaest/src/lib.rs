use core::convert::Infallible;
use core::fmt;

use faest::signature::SignatureEncoding;
use faest::{
    ByteEncoding, FAESTEM128fSignature, FAESTEM128fSigningKey, FAESTEM128fVerificationKey, Keypair,
    KeypairGenerator, RandomizedSigner, SignatureRef, Verifier,
};
use rand_core::{CryptoRng, TryCryptoRng, TryRng};

pub use rand_core;

const BITS_PER_BYTE: usize = 8;
pub const SECURITY_PARAMETER_BITS: usize = 128;
pub const OWF_INPUT_LENGTH_BYTES: usize = SECURITY_PARAMETER_BITS / BITS_PER_BYTE;
pub const OWF_KEY_LENGTH_BYTES: usize = SECURITY_PARAMETER_BITS / BITS_PER_BYTE;
pub const OWF_OUTPUT_LENGTH_BYTES: usize = SECURITY_PARAMETER_BITS / BITS_PER_BYTE;
pub const PUBLIC_KEY_LENGTH_BYTES: usize = OWF_INPUT_LENGTH_BYTES + OWF_OUTPUT_LENGTH_BYTES;
pub const SECRET_KEY_LENGTH_BYTES: usize = OWF_INPUT_LENGTH_BYTES + OWF_KEY_LENGTH_BYTES;
pub const RANDOMNESS_LENGTH_BYTES: usize = SECURITY_PARAMETER_BITS / BITS_PER_BYTE;
pub const SIGNATURE_LENGTH_BYTES: usize = 5060;

pub type PublicKey = [u8; PUBLIC_KEY_LENGTH_BYTES];
pub type SecretKey = [u8; SECRET_KEY_LENGTH_BYTES];
pub type Signature = [u8; SIGNATURE_LENGTH_BYTES];

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct KeyPair {
    pub public_key: PublicKey,
    pub secret_key: SecretKey,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Error {
    SecretKeyLength,
    SecretKeyInvalid,
    RandomnessLength,
    SigningFailed,
}

impl fmt::Display for Error {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        let text = match self {
            Error::SecretKeyLength => "secret key length",
            Error::SecretKeyInvalid => "secret key invalid",
            Error::RandomnessLength => "randomness length",
            Error::SigningFailed => "signing failed",
        };
        formatter.write_str(text)
    }
}

impl std::error::Error for Error {}

pub fn keygen<R: CryptoRng + ?Sized>(rng: &mut R) -> KeyPair {
    let signing_key = FAESTEM128fSigningKey::generate(rng);
    let secret_key: SecretKey = signing_key.to_bytes();
    let public_key: PublicKey = signing_key.verifying_key().to_bytes();
    assert_eq!(
        secret_key[..OWF_INPUT_LENGTH_BYTES],
        public_key[..OWF_INPUT_LENGTH_BYTES]
    );
    KeyPair {
        public_key,
        secret_key,
    }
}

pub fn key_pair_from_secret_key(secret_key: &[u8]) -> Result<KeyPair, Error> {
    if secret_key.len() != SECRET_KEY_LENGTH_BYTES {
        return Err(Error::SecretKeyLength);
    }
    let signing_key =
        FAESTEM128fSigningKey::try_from(secret_key).map_err(|_| Error::SecretKeyInvalid)?;
    let secret_key_bytes: SecretKey = signing_key.to_bytes();
    let public_key: PublicKey = signing_key.verifying_key().to_bytes();
    assert_eq!(secret_key_bytes[..], secret_key[..]);
    assert_eq!(
        secret_key_bytes[..OWF_INPUT_LENGTH_BYTES],
        public_key[..OWF_INPUT_LENGTH_BYTES]
    );
    Ok(KeyPair {
        public_key,
        secret_key: secret_key_bytes,
    })
}

pub fn sign(secret_key: &[u8], message: &[u8], randomness: &[u8]) -> Result<Signature, Error> {
    if secret_key.len() != SECRET_KEY_LENGTH_BYTES {
        return Err(Error::SecretKeyLength);
    }
    let randomness: &[u8; RANDOMNESS_LENGTH_BYTES] =
        randomness.try_into().map_err(|_| Error::RandomnessLength)?;
    let signing_key =
        FAESTEM128fSigningKey::try_from(secret_key).map_err(|_| Error::SecretKeyInvalid)?;
    let mut source = SigningRandomness {
        bytes: randomness,
        drawn: false,
    };
    let signature: FAESTEM128fSignature = signing_key
        .try_sign_with_rng(&mut source, message)
        .map_err(|_| Error::SigningFailed)?;
    assert!(source.drawn);
    let signature: Signature = signature.to_bytes();
    assert!(verify(
        &signing_key.verifying_key().to_bytes(),
        message,
        &signature
    ));
    Ok(signature)
}

pub fn verify(public_key: &[u8], message: &[u8], signature: &[u8]) -> bool {
    if public_key.len() != PUBLIC_KEY_LENGTH_BYTES {
        return false;
    }
    if signature.len() != SIGNATURE_LENGTH_BYTES {
        return false;
    }
    let Ok(verification_key) = FAESTEM128fVerificationKey::try_from(public_key) else {
        return false;
    };
    verification_key
        .verify(message, &SignatureRef::from(signature))
        .is_ok()
}

struct SigningRandomness<'a> {
    bytes: &'a [u8; RANDOMNESS_LENGTH_BYTES],
    drawn: bool,
}

impl TryRng for SigningRandomness<'_> {
    type Error = Infallible;

    fn try_next_u32(&mut self) -> Result<u32, Infallible> {
        unreachable!("faest draws signing randomness only through fill_bytes")
    }

    fn try_next_u64(&mut self) -> Result<u64, Infallible> {
        unreachable!("faest draws signing randomness only through fill_bytes")
    }

    fn try_fill_bytes(&mut self, destination: &mut [u8]) -> Result<(), Infallible> {
        assert!(!self.drawn);
        assert_eq!(destination.len(), RANDOMNESS_LENGTH_BYTES);
        destination.copy_from_slice(self.bytes);
        self.drawn = true;
        Ok(())
    }
}

impl TryCryptoRng for SigningRandomness<'_> {}
