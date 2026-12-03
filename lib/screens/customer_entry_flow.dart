import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

typedef CustomerAuthenticated = Future<String?> Function({
  required String username,
  required String email,
  required String password,
  required bool signUp,
});
typedef DemoCustomerAuthenticated = void Function({
  required String username,
  required String email,
});

/// Splash, onboarding, and local authentication flow.
///
/// Authentication is deliberately backend-neutral. The form and transitions
/// are fully functional; Firebase will later replace only the credential
/// verification boundary.
class CustomerEntryFlow extends StatefulWidget {
  const CustomerEntryFlow({
    super.key,
    required this.onAuthenticated,
    required this.onDemoAuthenticated,
  });

  final CustomerAuthenticated onAuthenticated;
  final DemoCustomerAuthenticated onDemoAuthenticated;

  @override
  State<CustomerEntryFlow> createState() => _CustomerEntryFlowState();
}

class _CustomerEntryFlowState extends State<CustomerEntryFlow> {
  bool _showSplash = true;
  bool _showAuthentication = false;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const _BrandSplash();
    }
    if (_showAuthentication) {
      return _AuthenticationPage(
        onAuthenticated: widget.onAuthenticated,
        onDemoAuthenticated: widget.onDemoAuthenticated,
      );
    }
    return _OnboardingPage(
      onFinished: () => setState(() => _showAuthentication = true),
    );
  }
}

class _BrandSplash extends StatelessWidget {
  const _BrandSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'STYLE SATHI',
              style: TextStyle(
                color: AppColors.goldDark,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            SizedBox(height: 14),
            SizedBox(
              width: 78,
              child: LinearProgressIndicator(
                color: AppColors.gold,
                backgroundColor: AppColors.divider,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
}

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage> {
  static const _pages = <_OnboardingData>[
    _OnboardingData(
      title: 'Experience The Future\nOf Shopping',
      subtitle: 'Try on instantly\nSee how you look before you buy,\nright from your phone.',
      icon: Icons.compare,
      colors: <Color>[Color(0xFF75808B), Color(0xFFB5262E)],
    ),
    _OnboardingData(
      title: 'Virtual Try-On Mode',
      subtitle: 'Preview watches and accessories with a realistic comparison.',
      icon: Icons.watch_outlined,
      colors: <Color>[Color(0xFF6A5545), Color(0xFFC8C8C8)],
    ),
    _OnboardingData(
      title: 'Fit Guaranteed. Say\nGood bye to Returns',
      subtitle: 'See shirts, dresses, jeans and accessories\non your unique body type.',
      icon: Icons.checkroom_outlined,
      colors: <Color>[Color(0xFF1986C4), Color(0xFF42A5D3)],
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _pages.length - 1) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.menu),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Skip onboarding',
                    onPressed: widget.onFinished,
                    icon: const Icon(Icons.person_outline),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: const Color(0xFF3D3B3A),
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: PageView.builder(
                        key: const ValueKey<String>('onboarding-pages'),
                        controller: _controller,
                        itemCount: _pages.length,
                        onPageChanged: (index) =>
                            setState(() => _index = index),
                        itemBuilder: (context, index) =>
                            _OnboardingSlide(data: _pages[index]),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: _index == 0
                                    ? widget.onFinished
                                    : () => _controller.previousPage(
                                        duration: const Duration(
                                          milliseconds: 260,
                                        ),
                                        curve: Curves.easeOut,
                                      ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                ),
                                child: Text(
                                  _index == 0 ? 'Skip Tour' : 'back',
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: List<Widget>.generate(
                              _pages.length,
                              (dot) => Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: dot == _index
                                      ? AppColors.gold
                                      : Colors.white38,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                key: const ValueKey<String>('onboarding-next'),
                                onPressed: _next,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(80, 42),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                child: Text(
                                  _index == _pages.length - 1
                                      ? 'Finish'
                                      : 'Next',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            data.title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.normal),
          ),
          const SizedBox(height: 34),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: data.colors),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(data.icon, color: Colors.white70, size: 112),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            data.subtitle,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.normal),
          ),
        ],
      ),
    );
  }
}

class _AuthenticationPage extends StatefulWidget {
  const _AuthenticationPage({
    required this.onAuthenticated,
    required this.onDemoAuthenticated,
  });

  final CustomerAuthenticated onAuthenticated;
  final DemoCustomerAuthenticated onDemoAuthenticated;

  @override
  State<_AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<_AuthenticationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _signUp = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _authenticationError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _submitting = true;
      _authenticationError = null;
    });
    final email = _emailController.text.trim();
    final name = _signUp && _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : email.split('@').first;
    final error = await widget.onAuthenticated(
      username: name,
      email: email,
      password: _passwordController.text,
      signUp: _signUp,
    );
    if (mounted && error != null) {
      setState(() {
        _submitting = false;
        _authenticationError = error;
      });
    }
  }

  void _demoSocialSignIn(String provider) {
    widget.onDemoAuthenticated(
      username: 'Style Sathi User',
      email: 'demo.${provider.toLowerCase()}@stylesathi.local',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    const Text(
                      'STYLE SATHI',
                      style: TextStyle(
                        color: AppColors.goldDark,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(width: 78, height: 1, color: AppColors.gold),
                    const SizedBox(height: 96),
                    if (_signUp) ...<Widget>[
                      TextFormField(
                        key: const ValueKey<String>('auth-name'),
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(hintText: 'Name'),
                        validator: _required,
                      ),
                      const SizedBox(height: 18),
                    ],
                    TextFormField(
                      key: const ValueKey<String>('auth-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Email or Number',
                      ),
                      validator: (value) {
                        final input = value?.trim() ?? '';
                        if (input.isEmpty) {
                          return 'Enter your email or number';
                        }
                        if (!input.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      key: const ValueKey<String>('auth-password'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if ((value ?? '').length < 6) {
                          return 'Use at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    if (_authenticationError != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        _authenticationError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey<String>('auth-submit'),
                            onPressed: _submitting ? null : _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              backgroundColor: _signUp
                                  ? AppColors.gold
                                  : AppColors.cardGrey,
                            ),
                            child: _submitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_signUp ? 'Sign up' : 'Log in'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            key: const ValueKey<String>('auth-switch'),
                            onPressed: () => setState(() => _signUp = !_signUp),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              backgroundColor: _signUp
                                  ? Colors.transparent
                                  : AppColors.gold,
                              side: BorderSide.none,
                            ),
                            child: Text(_signUp ? 'Log in' : 'Sign up'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Continue with a demo account',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _SocialButton(
                          label: 'G',
                          color: const Color(0xFF4285F4),
                          onPressed: () => _demoSocialSignIn('Google'),
                        ),
                        _SocialButton(
                          label: 'f',
                          color: const Color(0xFF1877F2),
                          onPressed: () => _demoSocialSignIn('Facebook'),
                        ),
                        _SocialButton(
                          label: '●',
                          color: AppColors.ink,
                          onPressed: () => _demoSocialSignIn('Apple'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: IconButton.outlined(
        onPressed: onPressed,
        icon: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
