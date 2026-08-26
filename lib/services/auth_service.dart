import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  FirebaseFunctions get _functions => FirebaseFunctions.instanceFor(region: 'asia-south1');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? _verificationId;

  /// Sends OTP using Firebase Native Phone Auth
  Future<String> sendOTP(String phoneNumber) async {
    final Completer<String> completer = Completer<String>();

    try {
      debugPrint('Initiating Firebase Phone Auth for: $phoneNumber');
      
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification or instant sign-in
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
          completer.completeError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          completer.complete(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('Error in sendOTP: $e');
      throw Exception('Failed to send OTP');
    }

    return completer.future;

    /* MSG91 implementation commented out
    try {
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
      debugPrint('Sending OTP to cleaned number: $cleanNumber');

      final HttpsCallable callable = _functions.httpsCallable('sendOTP');
      final result = await callable.call({
        'phoneNumber': cleanNumber,
      });

      if (result.data['success'] != true) {
        throw Exception(result.data['message'] ?? 'Failed to send OTP');
      }
    } on FirebaseFunctionsException catch (e) {
      debugPrint('Cloud Function Error: ${e.code} - ${e.message}');
      throw Exception(e.message ?? 'An error occurred while sending OTP');
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      throw Exception('Failed to connect to authentication service');
    }
    */
  }

  /// Verifies OTP using Firebase Native Phone Auth
  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      debugPrint('Verifying OTP: $otp for ID: $verificationId');
      
      final AuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user != null;
      
      /* MSG91 verification commented out
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

      final HttpsCallable callable = _functions.httpsCallable('verifyOTP');
      final result = await callable.call({
        'phoneNumber': cleanNumber,
        'otp': otp,
      });

      if (result.data['success'] == true && result.data['token'] != null) {
        final String customToken = result.data['token'];
        final UserCredential userCredential = await _auth.signInWithCustomToken(customToken);
        return userCredential.user != null;
      } else {
        throw Exception(result.data['message'] ?? 'Invalid OTP');
      }
      */
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      throw Exception(e.message ?? 'Verification failed');
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      throw Exception('Incorrect OTP or verification failed');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}