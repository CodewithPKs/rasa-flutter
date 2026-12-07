import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/widgets/buttons/circle_icon_button.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../../bloc/auth_bloc.dart';
import '../utils/auth_failure_message.dart';

/// The OTP sign-in screen. One page, two stages (phone → code), driven by
/// [AuthBloc]. Navigation away on success is the router's job (redirect).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _dialCode = '91';
  String _nationalNumber = '';
  String _code = '';
  bool _ageConfirmed = false;

  String get _e164 => '$_dialCode$_nationalNumber';

  void _sendOtp() {
    if (_nationalNumber.length < 6) return;
    context.read<AuthBloc>().add(AuthOtpRequested(_e164));
  }

  void _verify() {
    if (_code.length < 4 || !_ageConfirmed) return;
    context.read<AuthBloc>().add(
      AuthOtpSubmitted(code: _code, ageConfirmed: _ageConfirmed),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) =>
          a.notificationId != b.notificationId && b.failure != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(authFailureMessage(state.failure!, context.l10n)),
            ),
          );
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isCode = state.stage == OtpStage.code;
          final words = context.l10n.auth;
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isCode)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleIconButton(
                          key: const Key('login_backButton'),
                          icon: Icons.arrow_back,
                          tooltip: context.l10n.common.back,
                          onPressed: () => context.read<AuthBloc>().add(
                            const AuthCodeBackPressed(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Rasa',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCode ? words.codeSentTo('+$_e164') : words.tagline,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    if (!isCode)
                      _phoneStage(context, state)
                    else
                      _codeStage(context, state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _phoneStage(BuildContext context, AuthState state) {
    final words = context.l10n.auth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: const Key('login_phoneField'),
          child:
              UniversalFormField(
                fieldType: UFFType.phone,
                label: words.phoneLabel,
                withTitle: true,
                onChanged: (val) => _nationalNumber = (val ?? '').toString(),
              ).build(
                textInputConfig: TextInputConfig(
                  hintText: words.phoneHint,
                  initialCountryCode: 'IN',
                  onCountryChanged: (dial) =>
                      _dialCode = dial.replaceAll('+', ''),
                ),
              ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          key: const Key('login_sendOtpButton'),
          label: words.sendOtp,
          isLoading: state.submitting,
          onPressed: _sendOtp,
        ),
      ],
    );
  }

  Widget _codeStage(BuildContext context, AuthState state) {
    final words = context.l10n.auth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: const Key('login_otpField'),
          child:
              UniversalFormField(
                fieldType: UFFType.otp,
                label: words.codeLabel,
                withTitle: true,
                onChanged: (val) => _code = (val ?? '').toString(),
              ).build(
                otpConfig: OtpConfig(
                  length: 6,
                  autofocus: true,
                  onCompleted: (value) {
                    _code = value;
                    _verify();
                  },
                ),
              ),
        ),
        if (state.devCode != null) ...[
          const SizedBox(height: 12),
          Text(
            words.devCode(state.devCode!),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 16),
        CheckboxListTile(
          key: const Key('login_ageCheckbox'),
          value: _ageConfirmed,
          onChanged: (v) => setState(() => _ageConfirmed = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(words.ageConfirm),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          key: const Key('login_verifyButton'),
          label: words.verify,
          isLoading: state.submitting,
          onPressed: _ageConfirmed ? _verify : null,
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('login_resendButton'),
          onPressed: state.submitting
              ? null
              : () => context.read<AuthBloc>().add(
                  const AuthOtpResendRequested(),
                ),
          child: Text(words.resend),
        ),
      ],
    );
  }
}
