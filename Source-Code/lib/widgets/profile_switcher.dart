import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/draw_colors.dart';

/// A small round avatar with the first letter of a profile's name.
class ProfileAvatar extends StatelessWidget {
  final String name;
  final double size;

  const ProfileAvatar({super.key, required this.name, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : trimmed.substring(0, 1).toUpperCase();
    var hash = 0;
    for (final code in trimmed.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final base = kPalette[hash % kPalette.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.32),
        shape: BoxShape.circle,
        border: Border.all(color: base.withValues(alpha: 0.8), width: 1.5),
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.45,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Opens the profile picker so each person can see and save their own art.
Future<void> showProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _ProfileSheet(),
  );
}

/// Persistent top bar showing whose artworks are on screen, with a switcher.
class ProfileBar extends StatelessWidget {
  const ProfileBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profile = app.activeProfile;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Row(
        children: [
          ProfileAvatar(name: profile.name, size: 30),
          const SizedBox(width: 9),
          Expanded(
            child: Row(
              children: [
                Text(
                  'Artworks for ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Flexible(
                  child: Text(
                    profile.name,
                    key: const Key('active-profile-name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            key: const Key('profile-switcher-button'),
            onPressed: () => showProfileSheet(context),
            icon: const Icon(Icons.switch_account_rounded, size: 18),
            label: const Text('Switch'),
          ),
        ],
      ),
    );
  }
}

/// Compact profile chip for studio headers. Tapping switches profiles.
class ProfileSwitchChip extends StatelessWidget {
  const ProfileSwitchChip({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profile = app.activeProfile;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const Key('studio-profile-button'),
        onTap: () => showProfileSheet(context),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 4, 7, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProfileAvatar(name: profile.name, size: 20),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 72),
                child: Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 1),
              Icon(
                Icons.expand_more_rounded,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSheet extends StatelessWidget {
  const _ProfileSheet();

  Future<void> _switchTo(
    BuildContext context,
    AppState app,
    UserProfile profile,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (profile.id == app.activeProfile.id) {
      navigator.pop();
      return;
    }
    await app.switchProfile(profile.id);
    if (!navigator.mounted) return;
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Switched to ${profile.name}’s artworks ✨ Nobody else’s work was changed.',
          ),
        ),
      );
  }

  Future<void> _addProfile(BuildContext context) async {
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = TextEditingController();
    String? error;

    final created = await showDialog<UserProfile?>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submit() async {
              final name = controller.text.trim();
              if (name.isEmpty) {
                setDialogState(() => error = 'Please enter a name.');
                return;
              }
              final profile = await app.addProfile(name);
              if (profile == null) {
                setDialogState(
                  () => error = 'That name is already used. Try another one.',
                );
                return;
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(profile);
              }
            }

            return AlertDialog(
              title: const Text('Add a new profile'),
              content: TextField(
                key: const Key('profile-name-field'),
                controller: controller,
                autofocus: true,
                maxLength: 24,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Teacher, Riya, Aarav',
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => submit(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('save-profile-button'),
                  onPressed: submit,
                  child: const Text('Create profile'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created == null || !navigator.mounted) return;
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'New profile “${created.name}” is ready — their gallery starts fresh ✨',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Whose artworks?',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Each person has their own gallery and old artworks. Switching profiles never changes anyone else’s work.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              for (final profile in app.profiles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ProfileTile(
                    profile: profile,
                    active: profile.id == app.activeProfile.id,
                    artworkCount: app.artworkCountFor(profile.id),
                    onTap: () => _switchTo(context, app, profile),
                  ),
                ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                key: const Key('add-profile-button'),
                onPressed: () => _addProfile(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add a new profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final UserProfile profile;
  final bool active;
  final int artworkCount;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.profile,
    required this.active,
    required this.artworkCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: active ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('profile-option-${profile.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.5),
              width: active ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              ProfileAvatar(name: profile.name, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: active ? scheme.onPrimaryContainer : null,
                      ),
                    ),
                    Text(
                      artworkCount == 1
                          ? '1 saved artwork'
                          : '$artworkCount saved artworks',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: active
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.78)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
                Icon(
                  Icons.check_circle_rounded,
                  color: scheme.onPrimaryContainer,
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
