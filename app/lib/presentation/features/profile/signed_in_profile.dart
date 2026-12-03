import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/division.dart';
import '../../../domain/repositories/profile_photo_store.dart';
import '../../../domain/usecases/tally_scans.dart';
import '../../../domain/validation/auth_form_validator.dart';
import '../../l10n/app_language.dart';
import '../../motion/shake.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/dependencies.dart';
import '../../providers/home_providers.dart';
import '../../providers/scan_providers.dart';
import '../../providers/session_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/toast/toast_controller.dart';
import '../../widgets/underlined_link.dart';
import '../auth/state/auth_form_state.dart';
import 'state/profile_form_controller.dart';
import 'widgets/delete_account_sheet.dart';
import 'widgets/personal_details_card.dart';
import 'widgets/profile_identity.dart';
import 'widgets/profile_links.dart';
import 'widgets/profile_scaffold.dart';
import 'widgets/scan_tally_row.dart';

/// Profile for someone signed in: identity and photo, scan counts, personal
/// details, links, Sign out and Delete account.
class SignedInProfile extends ConsumerStatefulWidget {
  const SignedInProfile({super.key, required this.user, required this.onReliability, required this.onSettings});

  final AppUser user;
  final VoidCallback onReliability;
  final VoidCallback onSettings;

  @override
  ConsumerState<SignedInProfile> createState() => _SignedInProfileState();
}

class _SignedInProfileState extends ConsumerState<SignedInProfile> {
  late final _fields = ProfileFields(name: widget.user.name, phone: _localDigits(widget.user));
  late Division? _division = widget.user.division;

  /// The form shows the number as typed on a phone: 01811223344.
  static String _localDigits(AppUser user) =>
      user.phone.isValid ? '0${user.phone.significant}' : user.phone.significant;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  ToastController get _toast => ref.read(toastControllerProvider);

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await ref
        .read(profileFormControllerProvider.notifier)
        .submit(user: widget.user, name: _fields.name.text, phone: _fields.phone.text, division: _division);
    if (saved != null && mounted) _toast.show(context.l10n.toastProfileUpdated);
  }

  Future<void> _pickPhoto() async {
    final l10n = context.l10n;
    final picked = await ref.read(galleryPickerProvider).pick();
    if (picked == null) return;
    try {
      final user = await ref.read(profilePhotoProvider).change(widget.user, picked);
      ref.read(sessionProvider.notifier).userUpdated(user);
      _toast.show(l10n.toastPhotoUpdated);
    } on ProfilePhotoRejected catch (e) {
      _toast.show(switch (e.reason) {
        PhotoRejection.notAnImage => l10n.toastNotAnImage,
        PhotoRejection.unreadable => l10n.toastImageUnreadable,
      }, icon: ToastIcon.info);
    }
  }

  Future<void> _removePhoto() async {
    final message = context.l10n.toastPhotoRemoved;
    final user = await ref.read(profilePhotoProvider).remove(widget.user);
    ref.read(sessionProvider.notifier).userUpdated(user);
    _toast.show(message);
  }

  Future<void> _signOut() async {
    final message = context.l10n.toastSignedOut;
    await ref.read(sessionProvider.notifier).signOut();
    if (!mounted) return;
    AppNavigator.leaveApp(context);
    _toast.show(message);
  }

  Future<void> _askDelete() async {
    final message = context.l10n.toastAccountDeleted;
    if (await showDeleteAccountSheet(context) != true) return;
    await ref.read(sessionProvider.notifier).deleteAccount(widget.user);
    if (!mounted) return;
    AppNavigator.leaveApp(context);
    _toast.show(message);
  }

  void _onFormState(AuthFormState? previous, AuthFormState next) {
    final request = next.focusRequest;
    if (request != null && request != previous?.focusRequest) _fields.focus[request.$1]?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = widget.user;
    final form = ref.watch(profileFormControllerProvider);
    final controller = ref.read(profileFormControllerProvider.notifier);
    ref.listen<AuthFormState>(profileFormControllerProvider, _onFormState);
    final records = ref.watch(scanHistoryProvider).valueOrNull ?? const [];

    return ProfileScaffold(
      onBack: () => Navigator.of(context).pop(),
      items: [
        ProfileIdentity(user: user, onPickPhoto: _pickPhoto, onRemovePhoto: _removePhoto),
        ScanTallyRow(tally: ScanTally.of(records)),
        Shake(
          trigger: form.shakes,
          child: PersonalDetailsCard(
            state: form,
            fields: _fields,
            division: _division,
            onDivision: (value) {
              setState(() => _division = value);
              controller.clear(AuthField.division);
            },
            onEdited: controller.clear,
            onSave: user.hasAccount ? _save : null,
          ),
        ),
        ProfileLinks(
          onMyScans: () => AppNavigator.historyFromProfile(context),
          onReliability: widget.onReliability,
          onSettings: widget.onSettings,
        ),
        AppButton(label: l10n.signOut, style: AppButtonStyle.outline, onPressed: _signOut),
        if (user.hasAccount)
          Center(
            child: UnderlinedLink(label: l10n.deleteAccount, color: AppColors.disease, onTap: _askDelete),
          ),
      ],
    );
  }
}
