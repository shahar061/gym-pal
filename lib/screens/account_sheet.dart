import 'package:material_ui/material_ui.dart';

import '../account_scope.dart';
import '../data/account_controller.dart';
import '../config.dart';
import '../models/program.dart';
import '../pro_scope.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/counts.dart';
import '../widgets/form_sheet.dart';
import '../widgets/google_button.dart';
import '../widgets/links.dart';
import 'paywall_screen.dart';

/// Opens the account. Has a red dot when the backup needs you.
class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Account',
    color: GymColors.ink,
    onPressed: () => showFormSheet<void>(context, const _AccountSheet()),
    icon: Badge(
      isLabelVisible: AccountScope.of(context).expired,
      backgroundColor: GymColors.red,
      child: const Icon(Icons.person_outline_rounded, size: 28),
    ),
  );
}

class _AccountSheet extends StatefulWidget {
  const _AccountSheet();

  @override
  State<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<_AccountSheet> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final controller = AccountScope.of(context);
    final account = controller.account;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Account', style: displayStyle(28)),
        const SizedBox(height: 10),
        if (account == null) ...[
          Text(
            controller.expired
                ? 'You’re signed out, so new workouts are only on this phone. '
                      'Sign in again to back them up.'
                : 'Your program and workouts are only on this phone. Sign in '
                      'to back them up and see them on another phone.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 24),
          GoogleButton(onSignedIn: () => Navigator.of(context).pop()),
          const SizedBox(height: 8),
          const _Pro(),
        ] else ...[
          Text(account.email, style: text.bodyLarge),
          const SizedBox(height: 16),
          _Backup(controller: controller),
          const SizedBox(height: 20),
          const _Pro(),
          FilledButton(
            style: secondaryButtonStyle(),
            onPressed: _busy ? null : () => _signOut(controller),
            child: Text(_busy ? 'One moment…' : 'Sign out'),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: GymColors.redText),
            onPressed: _busy ? null : () => _delete(controller),
            child: const Text('Delete account'),
          ),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: const TextStyle(fontSize: 16, color: GymColors.redText),
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _signOut(AccountController controller) async {
    setState(() => _busy = true);
    final unsaved = await controller.prepareSignOut();
    if (!mounted) return;
    final training = SessionScope.of(context).active != null;
    final confirmed = await _confirm(
      title: 'Sign out?',
      message: [
        if (unsaved == 0)
          'Your account keeps everything. It leaves this phone until you sign '
              'in again.'
        else
          '${count(unsaved, 'change')} on this phone ${unsaved == 1 ? 'isn’t' : 'aren’t'} '
              'backed up yet and will be lost. Connect to the internet and try '
              'again to keep ${unsaved == 1 ? 'it' : 'them'}.',
        if (training) 'The workout you’re doing now will be lost.',
      ].join(' '),
      action: unsaved == 0 && !training ? 'Sign out' : 'Sign out anyway',
      destructive: unsaved > 0 || training,
    );
    await _leave(confirmed, controller.signOut);
  }

  Future<void> _delete(AccountController controller) async {
    final confirmed = await _confirm(
      title: 'Delete account?',
      message:
          'This deletes your program, your exercises and every workout you '
          'logged, from your account and from this phone. It can’t be undone.'
          '${ProScope.of(context).isPro ? ' It doesn’t cancel a subscription. '
                    'Do that in Google Play first.' : ''}',
      action: 'Delete everything',
      destructive: true,
    );
    await _leave(confirmed, controller.deleteAccount);
  }

  Future<void> _leave(bool confirmed, Future<void> Function() leave) async {
    if (!mounted) return;
    if (!confirmed) return setState(() => _busy = false);
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await leave();
      navigator.popUntil((route) => route.isFirst);
    } catch (error) {
      debugPrint('Leaving the account failed: $error');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'That didn’t work. Check your connection and try again.';
      });
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    required bool destructive,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title, style: displayStyle(24)),
          content: SingleChildScrollView(
            child: Text(message, style: Theme.of(context).textTheme.bodyLarge),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: destructive
                  ? TextButton.styleFrom(foregroundColor: GymColors.redText)
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

/// Opens the page about Pro, or the place to cancel it.
class _Pro extends StatelessWidget {
  const _Pro();

  @override
  Widget build(BuildContext context) {
    final pro = ProScope.of(context);
    if (!pro.available) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: pro.isPro
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'You have Gym Pal Pro',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => openLink(Config.subscriptionsUrl),
                  child: const Text('Change or cancel in Google Play'),
                ),
              ],
            )
          : FilledButton(
              onPressed: () => PaywallScreen.open(context),
              child: const Text('Gym Pal Pro'),
            ),
    );
  }
}

/// One line on whether the account has everything.
class _Backup extends StatelessWidget {
  const _Backup({required this.controller});

  final AccountController controller;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (controller) {
      _ when controller.backedUp => (
        Icons.cloud_done_outlined,
        'Everything is backed up',
      ),
      _ when controller.syncFailed => (
        Icons.cloud_off_outlined,
        'Not backed up yet. It happens by itself when you’re online.',
      ),
      _ => (Icons.cloud_upload_outlined, 'Backing up…'),
    };
    return Row(
      spacing: 12,
      children: [
        Icon(icon, color: GymColors.ink),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Asks which of two programs to use. It can't be closed without choosing.
Future<void> showProgramChoice(BuildContext context, ProgramChoice choice) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text('Which program?', style: displayStyle(24)),
          content: SingleChildScrollView(
            child: Text(
              'This phone and your account each have a program. Choose the one '
              'to use now. You keep both, and all your logged workouts.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          actionsOverflowButtonSpacing: 8,
          actions: [
            for (final (label, program, here) in [
              ('In your account', choice.inAccount, false),
              ('On this phone', choice.here, true),
            ])
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: GymColors.chalk,
                    foregroundColor: GymColors.ink,
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: () {
                    choice.choose(here: here);
                    Navigator.of(context).pop();
                  },
                  child: Text('$label\n${_summary(program)}'),
                ),
              ),
          ],
        ),
      ),
    );

/// "My split: Push, Pull, Legs"
String _summary(Program p) => p.workouts.isEmpty
    ? '${p.name}: no workouts'
    : '${p.name}: ${p.workouts.map((w) => w.name).join(', ')}';
