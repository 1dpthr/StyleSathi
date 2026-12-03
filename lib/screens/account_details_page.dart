import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/customer_profile.dart';
import '../state/account_scope.dart';
import 'edit_profile_page.dart';

class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = AccountScope.of(context).profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Account Details')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          children: <Widget>[
            _ProfilePanel(profile: profile),
            const SizedBox(height: 48),
            Center(
              child: SizedBox(
                width: 144,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EditProfilePage(),
                    ),
                  ),
                  child: const Text('Edit'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({required this.profile});

  final CustomerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
      decoration: BoxDecoration(
        color: AppColors.cardGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              const CircleAvatar(
                radius: 58,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 72, color: AppColors.ink),
              ),
              Positioned(
                right: -4,
                bottom: 2,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.gold,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _DetailRow(label: 'Username', value: profile.username),
          _DetailRow(label: 'Email', value: _maskEmail(profile.email)),
          _DetailRow(label: 'Phone', value: _maskPhone(profile.phone)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.inkMuted)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

String _maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 1) {
    return email;
  }
  return '${email.substring(0, 1)}${'*' * (at - 1)}${email.substring(at)}';
}

String _maskPhone(String phone) {
  final visible = phone.length <= 4 ? phone : phone.substring(0, 4);
  return '$visible${'*' * 8}';
}
