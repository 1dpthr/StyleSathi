import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/product_repository.dart';
import 'firebase_options.dart';
import 'screens/customer_entry_flow.dart';
import 'shell/app_shell.dart';
import 'state/account_controller.dart';
import 'state/account_scope.dart';
import 'state/cart_controller.dart';
import 'state/cart_scope.dart';
import 'state/community_controller.dart';
import 'state/community_scope.dart';
import 'state/order_controller.dart';
import 'state/order_scope.dart';
import 'state/marketplace_controller.dart';
import 'state/marketplace_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseStorage.instance;
  final user = FirebaseAuth.instance.currentUser;
  runApp(
    StyleSathiApp(
      firebaseEnabled: true,
      initialAuthenticated: user != null,
      initialUsername: user?.displayName,
      initialEmail: user?.email,
    ),
  );
}

/// Customer application root.
///
/// Backend-neutral controllers keep the customer experience testable while the
/// Firebase implementation is introduced in a later production milestone.
class StyleSathiApp extends StatefulWidget {
  const StyleSathiApp({
    super.key,
    this.repository,
    this.skipEntryFlow = false,
    this.firebaseEnabled = false,
    this.initialAuthenticated = false,
    this.initialUsername,
    this.initialEmail,
  });

  /// Injectable so tests can supply a controlled catalogue.
  final ProductRepository? repository;

  /// Test and preview hook. Production starts with the customer entry flow.
  final bool skipEntryFlow;
  final bool firebaseEnabled;
  final bool initialAuthenticated;
  final String? initialUsername;
  final String? initialEmail;

  @override
  State<StyleSathiApp> createState() => _StyleSathiAppState();
}

class _StyleSathiAppState extends State<StyleSathiApp> {
  final CartController _cartController = CartController();
  final CommunityController _communityController = CommunityController();
  final OrderController _orderController = OrderController();
  final MarketplaceController _marketplaceController = MarketplaceController();
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  late final AccountController _accountController = AccountController(
    initialWishlist: _repository.all
        .take(3)
        .map((product) => product.id)
        .toSet(),
  );
  late bool _authenticated =
      widget.skipEntryFlow || widget.initialAuthenticated;

  @override
  void initState() {
    super.initState();
    if (widget.initialAuthenticated) {
      _updateLocalAccount(
        username: widget.initialUsername ?? 'Style Sathi User',
        email: widget.initialEmail ?? '',
      );
    }
  }

  void _updateLocalAccount({required String username, required String email}) {
    _accountController.updateProfile(
      username: username,
      email: email,
      phone: _accountController.profile.phone,
    );
  }

  Future<String?> _authenticate({
    required String username,
    required String email,
    required String password,
    required bool signUp,
  }) async {
    if (widget.firebaseEnabled) {
      try {
        if (signUp) {
          final credential = await FirebaseAuth.instance
              .createUserWithEmailAndPassword(email: email, password: password);
          await credential.user?.updateDisplayName(username);
        } else {
          final credential = await FirebaseAuth.instance
              .signInWithEmailAndPassword(email: email, password: password);
          username = credential.user?.displayName?.trim().isNotEmpty ?? false
              ? credential.user!.displayName!
              : username;
        }
      } on FirebaseAuthException catch (error) {
        return _firebaseMessage(error);
      } catch (_) {
        return 'Unable to sign in right now. Check your connection and retry.';
      }
    }
    _updateLocalAccount(username: username, email: email);
    setState(() => _authenticated = true);
    return null;
  }

  void _authenticateDemo({required String username, required String email}) {
    _updateLocalAccount(username: username, email: email);
    setState(() => _authenticated = true);
  }

  void _signOut() {
    _cartController.clear();
    if (widget.firebaseEnabled) {
      unawaited(FirebaseAuth.instance.signOut());
    }
    setState(() => _authenticated = false);
  }

  static String _firebaseMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'An account already uses this email.',
      'invalid-credential' ||
      'wrong-password' => 'The email or password is incorrect.',
      'user-not-found' => 'No account was found for this email.',
      'weak-password' => 'Use a stronger password with at least 6 characters.',
      'network-request-failed' =>
        'Network unavailable. Check your connection and retry.',
      'operation-not-allowed' =>
        'Email sign-in is not enabled in the Firebase project yet.',
      _ => error.message ?? 'Authentication failed. Please retry.',
    };
  }

  @override
  void dispose() {
    _accountController.dispose();
    _cartController.dispose();
    _communityController.dispose();
    _orderController.dispose();
    _marketplaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommunityScope(
      controller: _communityController,
      child: MarketplaceScope(
        controller: _marketplaceController,
        child: OrderScope(
          controller: _orderController,
          child: CartScope(
            controller: _cartController,
            child: AccountScope(
              controller: _accountController,
              child: MaterialApp(
                title: 'Style Sathi',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                home: _authenticated
                    ? AppShell(repository: _repository, onSignOut: _signOut)
                    : CustomerEntryFlow(
                        onAuthenticated: _authenticate,
                        onDemoAuthenticated: _authenticateDemo,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
