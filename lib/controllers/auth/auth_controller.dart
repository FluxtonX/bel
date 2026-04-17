import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../views/home/home_reactor_screen.dart';
import '../../views/auth/login_screen.dart';
import '../../views/baseline/baseline_setup_screen.dart';
import '../notifications/notification_service.dart';
import '../../views/widgets/core_button.dart';
import '../../models/auth/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Loading state to be used by the UI
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  // --- LOGIN (Strictly Section 3.1 Action Chain) ---
  Future<void> login(
    BuildContext context,
    String email,
    String password,
  ) async {
    if (email.isEmpty || password.isEmpty) {
      _showError(context, "Please enter email and password");
      return;
    }

    isLoading.value = true;

    try {
      // 1. Firebase Authentication Sign In
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      String uid = result.user!.uid;

      // 2. Client Action Chain Start
      // 1. Firestore get document users uid
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      // 2. If doc exists
      if (doc.exists) {
        UserModel user = UserModel.fromDocument(doc);

        if (user.baselineCompleted) {
          // Update FCM Token
          await NotificationService.updateFCMToken();
          // • If baselineCompleted true, navigate Home Reactor
          _navigateTo(context, const HomeReactorScreen());
        } else {
          // • Else navigate Baseline Setup
          _navigateTo(context, const BaselineSetupScreen());
        }
      }
      // 3. If doc does not exist
      else {
        // • Create users uid with defaults (Strictly following 4.1 Schema)
        UserModel newUser = UserModel(
          uid: uid,
          firstName: "Guest", // Fallback if no name provided
          lastZoneUpdatedAt: Timestamp.now(),
        );

        await _firestore.collection('users').doc(uid).set(newUser.toMap());

        // Update FCM Token
        await NotificationService.updateFCMToken();

        // • Navigate Baseline Setup
        _navigateTo(context, const BaselineSetupScreen());
      }
    } on FirebaseAuthException catch (e) {
      _showError(context, _getAuthErrorMessage(e));
    } catch (e) {
      _showError(context, "An unexpected error occurred: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  // --- SIGN UP ---
  Future<void> signUp(
    BuildContext context,
    String email,
    String password,
    String fullName,
  ) async {
    if (email.isEmpty || password.isEmpty || fullName.isEmpty) {
      _showError(context, "Please fill in all fields");
      return;
    }

    isLoading.value = true;

    try {
      // 1. Create User in Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      String uid = result.user!.uid;

      // 2. Create User Document with Full Name and Defaults (Strictly following 4.1 Schema)
      UserModel newUser = UserModel(
        uid: uid,
        firstName: fullName,
        lastZoneUpdatedAt: Timestamp.now(),
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      // Update FCM Token
      await NotificationService.updateFCMToken();

      // 3. Navigate to Onboarding
      _navigateTo(context, const BaselineSetupScreen());
    } on FirebaseAuthException catch (e) {
      _showError(context, _getAuthErrorMessage(e));
    } catch (e) {
      _showError(context, "Signup Failed: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  // Helper Methods
  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  void _showError(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF070B0C),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.accentTeal.withValues(
                alpha: 0.38,
              ), // Reduced from 0.5
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with glowing effect
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentTeal.withValues(
                      alpha: 0.22,
                    ), // Reduced from 0.3
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.accentTeal,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 32),
              // THE CANCEL BUTTON (Match App Style)
              // THE CANCEL BUTTON (Match App Style)
              CoreButton(
                text: 'CANCEL',
                width: double.infinity, // Original value
                height: 50, // Original value
                letterSpacing: 1.5, // Original value
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return "No user found with this email.";
      case 'wrong-password':
        return "Incorrect password.";
      case 'email-already-in-use':
        return "This email is already registered.";
      case 'weak-password':
        return "Password is too weak.";
      case 'invalid-email':
        return "Invalid email address.";
      default:
        return e.message ?? "Authentication failed.";
    }
  }

  Future<void> logout(BuildContext context) async {
    await _auth.signOut();
    if (context.mounted) {
      // Navigate to Login and clear stack
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}
