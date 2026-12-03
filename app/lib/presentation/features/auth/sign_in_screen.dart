import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/validation/auth_form_validator.dart';
import '../../l10n/app_language.dart';
import '../../motion/shake.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/session_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/language_pill.dart';
import '../../widgets/toast/toast_controller.dart';
import 'sign_in_form.dart';
import 'state/auth_form_state.dart';
import 'state/sign_in_controller.dart';
import 'widgets/auth_footer.dart';
import 'widgets/auth_heading.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/or_divider.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _passwordVisible = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  FocusNode? _focusFor(AuthField field) => switch (field) {
    AuthField.phone => _phoneFocus,
    AuthField.password => _passwordFocus,
    _ => null,
  };

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final user = await ref.read(signInControllerProvider.notifier).submit(phone: _phone.text, password: _password.text);
    if (user == null || !mounted) return;
    final number = user.phone.display;
    final message = number.isEmpty ? context.l10n.toastSignedIn : context.l10n.toastSignedInAs(number);
    AppNavigator.enterApp(context);
    ref.read(toastControllerProvider).show(message);
  }

  void _continueAsGuest() {
    final message = context.l10n.toastGuest;
    ref.read(sessionProvider.notifier).continueAsGuest();
    AppNavigator.enterApp(context);
    ref.read(toastControllerProvider).show(message, icon: ToastIcon.info);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(signInControllerProvider);
    ref.listen<AuthFormState>(signInControllerProvider, (previous, next) {
      final request = next.focusRequest;
      if (request != null && request != previous?.focusRequest) _focusFor(request.$1)?.requestFocus();
    });

    return AuthScaffold(
      items: [
        const Align(alignment: Alignment.centerRight, child: LanguagePill(flat: true)),
        AuthHeading(title: l10n.signInTitle, subtitle: l10n.signInSubtitle, topMargin: AuthHeading.signInTop),
        Shake(
          trigger: state.shakes,
          child: SignInForm(
            state: state,
            phone: _phone,
            password: _password,
            phoneFocus: _phoneFocus,
            passwordFocus: _passwordFocus,
            passwordVisible: _passwordVisible,
            onTogglePassword: () => setState(() => _passwordVisible = !_passwordVisible),
            onEdited: ref.read(signInControllerProvider.notifier).clear,
            onForgot: () => ref.read(toastControllerProvider).show(l10n.toastPasswordReset, icon: ToastIcon.info),
            onSubmit: _submit,
          ),
        ),
        const OrDivider(),
        AppButton(label: l10n.continueWithoutAccount, style: AppButtonStyle.authOutline, onPressed: _continueAsGuest),
      ],
      footer: AuthFooter(
        prompt: l10n.newToCropDoctor,
        action: l10n.createAnAccount,
        onAction: () => AppNavigator.openSignUp(context),
      ),
    );
  }
}
