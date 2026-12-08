import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/features/account/presentation/widgets/legal_links.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../../bloc/auth_bloc.dart';
import '../utils/auth_failure_message.dart';
import '../widgets/code_header.dart';
import '../widgets/welcome_photo.dart';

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

  /// Shown from the first try with a wrong value until it is changed.
  bool _phoneError = false;
  bool _codeError = false;

  String get _e164 => '$_dialCode$_nationalNumber';

  void _sendOtp() {
    if (!InputRules.isNationalNumber(_dialCode, _nationalNumber)) {
      setState(() => _phoneError = true);
      return;
    }
    _nationalNumber = _dialCode == '91'
        ? InputRules.indianDigits(_nationalNumber)
        : _nationalNumber;
    context.read<AuthBloc>().add(AuthOtpRequested(_e164));
  }

  void _verify() {
    if (_code.length < 6) {
      setState(() => _codeError = true);
      return;
    }
    if (!_ageConfirmed) return;
    context.read<AuthBloc>().add(
      AuthOtpSubmitted(code: _code, ageConfirmed: _ageConfirmed),
    );
  }

  /// Back to an empty phone field, on the country it starts with.
  void _changePhone() {
    _nationalNumber = '';
    _dialCode = '91';
    _code = '';
    _codeError = false;
    context.read<AuthBloc>().add(const AuthCodeBackPressed());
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
          // The code slides in over the drawing.
          return AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.page),
            switchInCurve: AppMotion.curve,
            // The phone field leaves at once, so the code can take the focus.
            layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
            transitionBuilder: (child, t) => FadeTransition(
              opacity: t,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(t),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(state.stage),
              child: state.stage == OtpStage.code
                  ? _codeStage(context, state)
                  : _phoneStage(context, state),
            ),
          );
        },
      ),
    );
  }

  Widget _phoneStage(BuildContext context, AuthState state) {
    final words = context.l10n.auth;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The status bar sits on the photo.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  WelcomePhoto(
                    compact: MediaQuery.viewInsetsOf(context).bottom > 0,
                  ),
                  // The form is a sheet laid over the foot of the drawing.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    height: AppRadius.lg,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.lg),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(
                  AppSpace.page,
                  0,
                  AppSpace.page,
                  AppSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      words.phoneLabel,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    KeyedSubtree(
                      key: const Key('login_phoneField'),
                      child:
                          UniversalFormField(
                            fieldType: UFFType.phone,
                            label: '',
                            onChanged: (val) => setState(() {
                              _nationalNumber = (val ?? '').toString();
                              _phoneError = false;
                            }),
                          ).build(
                            textInputConfig: TextInputConfig(
                              hintText: words.phoneHint,
                              showCounter: false,
                              initialCountryCode: 'IN',
                              errorText: _phoneError
                                  ? context.l10n.common.phoneInvalid
                                  : null,
                              onCountryChanged: (dial) => setState(() {
                                _dialCode = dial.replaceAll('+', '');
                                _phoneError = false;
                              }),
                            ),
                          ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    PrimaryButton(
                      key: const Key('login_sendOtpButton'),
                      label: words.sendOtp,
                      isLoading: state.submitting,
                      onPressed: _sendOtp,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    const LegalNote(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _codeStage(BuildContext context, AuthState state) {
    final words = context.l10n.auth;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CodeHeader(
              title: words.codeLabel,
              caption: words.codeSentTo('+$_e164'),
              typed: _code.length,
              length: 6,
              onBack: _changePhone,
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(
                AppSpace.page,
                AppSpace.lg,
                AppSpace.page,
                AppSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: const Key('login_otpField'),
                    child:
                        UniversalFormField(
                          fieldType: UFFType.otp,
                          label: words.codeLabel,
                          onChanged: (val) => setState(() {
                            _code = (val ?? '').toString();
                            _codeError = false;
                          }),
                        ).build(
                          otpConfig: OtpConfig(
                            length: 6,
                            autofocus: true,
                            errorText: _codeError ? words.codeIncomplete : null,
                            onCompleted: (value) {
                              _code = value;
                              _verify();
                            },
                          ),
                        ),
                  ),
                  if (state.devCode != null) ...[
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      words.devCode(state.devCode!),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                  const SizedBox(height: AppSpace.lg),
                  AppCard(
                    padding: EdgeInsets.zero,
                    // Set on the theme: CheckboxListTile has no such option on
                    // the Flutter version CI builds with.
                    child: ListTileTheme.merge(
                      horizontalTitleGap: AppSpace.sm,
                      child: CheckboxListTile(
                        key: const Key('login_ageCheckbox'),
                        value: _ageConfirmed,
                        onChanged: (v) =>
                            setState(() => _ageConfirmed = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.xs,
                        ),
                        title: Text(
                          words.ageConfirm,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  PrimaryButton(
                    key: const Key('login_verifyButton'),
                    label: words.verify,
                    isLoading: state.submitting,
                    onPressed: _ageConfirmed ? _verify : null,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  TextButton(
                    key: const Key('login_resendButton'),
                    onPressed: state.submitting
                        ? null
                        : () => context.read<AuthBloc>().add(
                            const AuthOtpResendRequested(),
                          ),
                    child: Text(words.resend, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
