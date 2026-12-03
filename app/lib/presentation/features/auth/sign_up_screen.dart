import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/division.dart';
import '../../../domain/validation/auth_form_validator.dart';
import '../../l10n/app_language.dart';
import '../../motion/shake.dart';
import '../../navigation/app_navigator.dart';
import '../../theme/app_motion.dart';
import '../../widgets/language_pill.dart';
import '../../widgets/line_icon.dart';
import '../../widgets/round_icon_button.dart';
import '../../widgets/toast/toast_controller.dart';
import 'sign_up_form.dart';
import 'state/auth_form_state.dart';
import 'state/sign_up_controller.dart';
import 'widgets/account_created_overlay.dart';
import 'widgets/auth_footer.dart';
import 'widgets/auth_heading.dart';
import 'widgets/auth_scaffold.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _fields = SignUpFields();
  Division? _division;
  bool _acceptedTerms = false;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _submit() {
    FocusScope.of(context).unfocus();
    return ref
        .read(signUpControllerProvider.notifier)
        .submit(
          name: _fields.name.text,
          phone: _fields.phone.text,
          division: _division,
          password: _fields.password.text,
          acceptedTerms: _acceptedTerms,
        );
  }

  /// "Account created" holds for 1500 ms, then Home and a welcome toast.
  Future<void> _celebrateThenEnter() async {
    await Future<void>.delayed(AppDurations.successHold);
    if (!mounted) return;
    final user = ref.read(signUpControllerProvider.notifier).finish();
    if (user == null) return;
    final message = context.l10n.toastWelcome(user.name);
    AppNavigator.enterApp(context);
    ref.read(toastControllerProvider).show(message);
  }

  void _onStateChange(AuthFormState? previous, AuthFormState next) {
    final request = next.focusRequest;
    if (request != null && request != previous?.focusRequest) {
      _fields.focus[request.$1]!.requestFocus();
    }
    if (next.createdUser != null && previous?.createdUser == null) _celebrateThenEnter();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);
    ref.listen<AuthFormState>(signUpControllerProvider, _onStateChange);

    return AuthScaffold(
      shortFoliage: true,
      overlay: state.createdUser == null ? null : const AccountCreatedOverlay(),
      items: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RoundIconButton(
              glyph: LineGlyph.back,
              semanticLabel: l10n.back,
              flat: true,
              onPressed: () => AppNavigator.backToSignIn(context),
            ),
            const LanguagePill(flat: true),
          ],
        ),
        AuthHeading(title: l10n.signUpTitle, subtitle: l10n.signUpSubtitle, topMargin: AuthHeading.signUpTop),
        Shake(
          trigger: state.shakes,
          child: SignUpForm(
            state: state,
            fields: _fields,
            division: _division,
            acceptedTerms: _acceptedTerms,
            passwordVisible: _passwordVisible,
            onDivision: (value) {
              setState(() => _division = value);
              controller.clear(AuthField.division);
            },
            onTerms: (value) {
              setState(() => _acceptedTerms = value);
              controller.clear(AuthField.terms);
            },
            onTogglePassword: () => setState(() => _passwordVisible = !_passwordVisible),
            onEdited: controller.clear,
            onSubmit: _submit,
          ),
        ),
      ],
      footer: AuthFooter(
        prompt: l10n.alreadyHaveAccount,
        action: l10n.signIn,
        onAction: () => AppNavigator.backToSignIn(context),
      ),
    );
  }
}
