import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/newsphone_theme.dart';
import '../../../../core/themes/newsphone_typography.dart';
import '../../../../logic/blocs/auth/auth_cubit.dart';
import '../../../../logic/blocs/coupons/cupons_cubit.dart';
import '../../home/home_page.dart';
import 'settings_list_tile.dart';

/// "Delete account" in Settings, shown only while signed in.
class DeleteAccountTile extends StatelessWidget {
  const DeleteAccountTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) {
        if (state.status != AuthStatus.authenticated) {
          return const SizedBox.shrink();
        }
        return SettingsListTile(
          title: 'Διαγραφή λογαριασμού',
          subtitle: 'Οριστική διαγραφή του λογαριασμού σας',
          leadingIcon: Icons.person_remove_outlined,
          onTap: () => _confirmAndDelete(context),
        );
      },
    );
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: NewsphoneTheme.surface,
        title: Text(
          'Διαγραφή λογαριασμού',
          style: NewsphoneTypography.body17SemiBold,
        ),
        content: Text(
          'Ο λογαριασμός σας θα διαγραφεί οριστικά και θα αποσυνδεθείτε. '
          'Η ενέργεια δεν αναιρείται.',
          style: NewsphoneTypography.body15SemiBold.copyWith(
            color: NewsphoneTheme.textSecondary,
            fontWeight: FontWeight.normal,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Ακύρωση',
              style: TextStyle(color: NewsphoneTheme.textPrimary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Διαγραφή',
              style: TextStyle(color: NewsphoneTheme.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final couponsCubit = context.read<CouponsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final error = await context.read<AuthCubit>().deleteAccount();
    couponsCubit.reset();
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Ο λογαριασμός σας διαγράφηκε.')),
    );
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }
}
