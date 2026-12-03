import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../state/account_scope.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final profile = AccountScope.read(context).profile;
    _usernameController = TextEditingController(text: profile.username);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    AccountScope.read(context).updateProfile(
      username: _usernameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 32),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(40, 48, 40, 54),
              decoration: BoxDecoration(
                color: AppColors.cardGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      key: const ValueKey<String>('profile-username'),
                      controller: _usernameController,
                      decoration: const InputDecoration(hintText: 'User Name'),
                      validator: _required,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey<String>('profile-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'Email'),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (!text.contains('@') || !text.contains('.')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey<String>('profile-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(hintText: 'Phone'),
                      validator: _required,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 48),
            Center(
              child: SizedBox(
                width: 144,
                child: FilledButton(
                  key: const ValueKey<String>('save-profile'),
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;
}
