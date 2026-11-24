import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets/pin_input.dart';
import 'auth_provider.dart';

/// Maquette : Ecran1b-Inscription.dc.html ("1b · Inscription").
///
/// First step of the signup wizard — no API call here. Phone + PIN are
/// only held in [signupCredentialsProvider]; the account is created at
/// the very end, on Centres d'intérêt's "Créer mon compte" (see that
/// screen and the note on SignupCredentials for why).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  late final TextEditingController _phoneController;
  String _pin = '';
  String _pinConfirm = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    // Read-only: re-fills the phone number if they already typed one and
    // came back here (e.g. from Profil) to change it. The PIN itself is
    // never pre-filled — re-typing it from scratch is the point.
    final existingPhone = ref.read(signupCredentialsProvider).phone;
    _phoneController = TextEditingController(
      text: existingPhone.isNotEmpty ? existingPhone : '+221 77 123 45 67',
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _pin.length == 4 && _pinConfirm.length == 4;

  void _submit() {
    if (_pin != _pinConfirm) {
      setState(() => _error = 'Les deux codes ne correspondent pas');
      return;
    }
    setState(() => _error = null);
    ref.read(signupCredentialsProvider.notifier).set(
          phone: _phoneController.text,
          pin: _pin,
        );
    context.go('/onboarding/profile');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('SeniorApp',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Text('Créez votre compte',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 36),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Numéro de téléphone'),
                  ),
                  const SizedBox(height: 20),
                  Text('Créez un code à 4 chiffres',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  PinInput(onChanged: (v) => setState(() => _pin = v)),
                  const SizedBox(height: 20),
                  Text('Confirmez le code',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  PinInput(
                    onChanged: (v) => setState(() => _pinConfirm = v),
                    onCompleted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Un code simple à retenir, uniquement pour vous connecter à l\'application',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.errorText)),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: const Text('Continuer'),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Déjà un compte ? Se connecter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
