import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/forms/validators.dart';
import '../../../core/widgets/form_parts.dart';
import '../../../core/widgets/password_field.dart';
import '../../auth/application/auth_controller.dart';

final _log = Logger('ChangePasswordScreen');

const passwordMismatchMessage = 'Parolele nu coincid.';
const _passwordFormFields = {'current_password', 'new_password'};

/// Confirmarea parolei noi (verificată pe telefon; regulile parolei le aplică serverul).
String? validatePasswordConfirmation(String? value, String newPassword) {
  if (value == null || value.isEmpty) return emptyFieldMessage;
  return value == newPassword ? null : passwordMismatchMessage;
}

String? _validateRequiredPassword(String? value) =>
    (value == null || value.isEmpty) ? emptyFieldMessage : null;

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _log.fine('Afișez schimbarea parolei');
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _clearServerError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _save() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(
            currentPassword: _current.text,
            newPassword: _new.text,
          );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Parola a fost schimbată.')),
      );
      context.pop();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final banner = bannerMessage(error, _passwordFormFields);
    return Scaffold(
      appBar: AppBar(title: const Text('Schimbă parola')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (banner != null) ...[
                ErrorBanner(message: banner),
                const SizedBox(height: 16),
              ],
              PasswordFormField(
                controller: _current,
                label: 'Parola actuală',
                enabled: !_submitting,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.next,
                errorText: serverFieldError(error, 'current_password'),
                validator: _validateRequiredPassword,
                onChanged: (_) => _clearServerError(),
              ),
              const SizedBox(height: 16),
              PasswordFormField(
                controller: _new,
                label: 'Parola nouă',
                enabled: !_submitting,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                errorText: serverFieldError(error, 'new_password'),
                validator: _validateRequiredPassword,
                onChanged: (_) => _clearServerError(),
              ),
              const SizedBox(height: 16),
              PasswordFormField(
                controller: _confirmation,
                label: 'Confirmă parola nouă',
                enabled: !_submitting,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    validatePasswordConfirmation(value, _new.text),
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 24),
              SaveButton(busy: _submitting, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
