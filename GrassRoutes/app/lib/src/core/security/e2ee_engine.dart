import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The core cryptographic engine for GrassRoutes E2EE.
/// Implements Elliptic-Curve Diffie-Hellman (ECDH) over X25519
/// for secure key agreement, and AES-256-GCM for message encryption.
class E2EEEngine {
  // Key Exchange Algorithm
  static final _x25519 = X25519();
  // Symmetric Encryption Algorithm
  static final _aesGcm = AesGcm.with256bits();
  
  // OS Secure Enclave for storing the Private Key
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _privateKeyStorageKey = 'e2ee_private_key';

  /// 1. Initialization: Generate and Store Keypair
  /// Generates an X25519 keypair. The private key is locked in the Secure Enclave.
  /// Returns the Public Key bytes to be uploaded to Firestore.
  static Future<List<int>> generateAndStoreKeyPair() async {
    final keyPair = await _x25519.newKeyPair();
    
    // Extract private key bytes and save securely
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final privateKeyBase64 = base64Encode(privateKeyBytes);
    await _secureStorage.write(key: _privateKeyStorageKey, value: privateKeyBase64);

    // Extract and return public key bytes
    final publicKey = await keyPair.extractPublicKey();
    return publicKey.bytes;
  }

  /// 2. Key Agreement: Derive Shared Secret (ECDH)
  /// Uses our locally stored Private Key and the recipient's Public Key from Firestore
  /// to mathematically derive a Shared Secret that never travels over the network.
  static Future<SecretKey> _deriveSharedSecret(List<int> recipientPublicKeyBytes) async {
    // Retrieve our private key from secure enclave
    final privateKeyBase64 = await _secureStorage.read(key: _privateKeyStorageKey);
    if (privateKeyBase64 == null) {
      throw Exception('Private key not found in Secure Enclave. Cannot decrypt messages.');
    }
    
    final privateKeyBytes = base64Decode(privateKeyBase64);
    
    // Reconstruct our keypair
    final myKeyPair = SimpleKeyPairData(
      privateKeyBytes,
      publicKey: await _x25519.newKeyPairFromSeed(privateKeyBytes).then((kp) => kp.extractPublicKey()),
      type: KeyPairType.x25519,
    );

    // Reconstruct recipient's public key
    final recipientPubKey = SimplePublicKey(
      recipientPublicKeyBytes,
      type: KeyPairType.x25519,
    );

    // Perform Diffie-Hellman key exchange
    final sharedSecret = await _x25519.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: recipientPubKey,
    );

    return sharedSecret;
  }

  /// 3. Encryption: Encrypt a message payload
  /// Encrypts the plaintext using AES-256-GCM and the derived Shared Secret.
  /// Returns a map containing the encrypted cipher text and the initialization vector (nonce).
  static Future<Map<String, dynamic>> encryptMessage({
    required String plaintext,
    required List<int> recipientPublicKeyBytes,
  }) async {
    final sharedSecret = await _deriveSharedSecret(recipientPublicKeyBytes);
    
    // Convert plaintext to bytes
    final clearTextBytes = utf8.encode(plaintext);
    
    // Encrypt using AES-GCM
    final secretBox = await _aesGcm.encrypt(
      clearTextBytes,
      secretKey: sharedSecret,
    );

    return {
      'cipherText': base64Encode(secretBox.cipherText),
      'nonce': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
    };
  }

  /// 4. Decryption: Decrypt an incoming payload
  /// Decrypts the cipher text using AES-256-GCM and the derived Shared Secret.
  static Future<String> decryptMessage({
    required String cipherTextBase64,
    required String nonceBase64,
    required String macBase64,
    required List<int> senderPublicKeyBytes,
  }) async {
    final sharedSecret = await _deriveSharedSecret(senderPublicKeyBytes);
    
    final secretBox = SecretBox(
      base64Decode(cipherTextBase64),
      nonce: base64Decode(nonceBase64),
      mac: Mac(base64Decode(macBase64)),
    );

    // Decrypt
    final clearTextBytes = await _aesGcm.decrypt(
      secretBox,
      secretKey: sharedSecret,
    );

    return utf8.decode(clearTextBytes);
  }
}
