import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:uuid/uuid.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Represents the authentication state of the user.
final authStateProvider = StateProvider<bool>((ref) => false);

// Represents whether the current user has completed KYC (Tier 2).
final kycStateProvider = StateProvider<bool>((ref) => false);

// Represents whether the current user has accepted the community pledge/ToS.
final pledgeStateProvider = StateProvider<bool>((ref) => false);

final blockedUsersProvider = StreamProvider<List<String>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return Stream.value([]);
  
  return FirebaseFirestore.instance.collection('users').doc(uid).snapshots().map((doc) {
    if (!doc.exists) return [];
    final data = doc.data();
    return List<String>.from(data?['blockedUsers'] ?? []);
  });
});

class DeviceFingerprintService {
  final _storage = const FlutterSecureStorage();
  final _firestore = FirebaseFirestore.instance;

  Future<String> getOrCreateDeviceId() async {
    String? deviceId = await _storage.read(key: 'device_id');
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await _storage.write(key: 'device_id', value: deviceId);
    }
    return deviceId;
  }

  Future<bool> isDeviceBanned() async {
    try {
      final deviceId = await getOrCreateDeviceId();
      final doc = await _firestore.collection('banned_devices').doc(deviceId).get();
      return doc.exists;
    } catch (e) {
      // For the MVP without Firebase initialized, assume not banned
      return false;
    }
  }
}

class AuthService {
  final Ref ref;
  final DeviceFingerprintService _fingerprintService = DeviceFingerprintService();

  AuthService(this.ref);

  Future<bool> signInWithPhone(String phoneNumber) async {
    // Check if device is banned first
    final isBanned = await _fingerprintService.isDeviceBanned();
    if (isBanned) {
      throw Exception('This device has been banned from GrassRoutes.');
    }

    // In a real production app, this would use FirebaseAuth.instance.verifyPhoneNumber
    // For this prototype/MVP, we simulate the SMS sending delay
    await Future.delayed(const Duration(seconds: 1));
    return true; // Indicates SMS sent
  }

  Future<void> signInAnonymously() async {
    final isBanned = await _fingerprintService.isDeviceBanned();
    if (isBanned) {
      throw Exception('This device has been banned from GrassRoutes.');
    }
    
    await Future.delayed(const Duration(seconds: 1));
    ref.read(authStateProvider.notifier).state = true;
  }

  Future<void> verifySmsCode(String code) async {
    // Simulate verification delay
    await Future.delayed(const Duration(seconds: 1));
    
    // In production, this would be:
    // await FirebaseAuth.instance.signInWithCredential(PhoneAuthProvider.credential(...));
    
    // Simulate real auth state change
    ref.read(authStateProvider.notifier).state = true;
  }
  
  Future<void> verifyKyc() async {
    // Simulate Stripe Identity KYC delay
    await Future.delayed(const Duration(seconds: 2));
    ref.read(kycStateProvider.notifier).state = true;
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref);
});
