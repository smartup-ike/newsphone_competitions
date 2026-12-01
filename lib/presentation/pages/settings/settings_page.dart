import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsphone_competitions/core/themes/newsphone_theme.dart';
import 'package:newsphone_competitions/core/themes/newsphone_typography.dart';
import 'package:newsphone_competitions/presentation/pages/about/about_page.dart';
import 'package:newsphone_competitions/presentation/pages/preferences/prefernces_page.dart';
import 'package:newsphone_competitions/presentation/pages/terms_page/terms_page.dart';
import 'package:newsphone_competitions/core/functions/helper_functions.dart';

import '../../../data/models/notification.dart';
import '../../../logic/blocs/notifications/notifications_cubit.dart';
import '../coupons/coupons_page.dart';
import 'components/delete_account_tile.dart';
import 'components/settings_list_tile.dart';
import 'components/version_info.dart';
import 'package:newsphone_competitions/flavors/flavor_config.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationCubit>();
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: NewsphoneTheme.scaffoldMuted,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: NewsphoneTheme.surface,
              elevation: 0,
              floating: false,
              pinned: true,
              expandedHeight: 60.0,
              centerTitle: true,
              title: Text(
                'Ρυθμίσεις',
                style: NewsphoneTypography.body16SemiBold.copyWith(
                  color: Theme.of(context).colorScheme.inverseSurface,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1.0),
                child: Container(color: NewsphoneTheme.divider, height: 1.0),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: 8,
                  ),
                  child: Text(
                    "ΓΕΝΙΚΕΣ ΡΥΘΜΙΣΕΙΣ",
                    style: NewsphoneTypography.body13SemiBold,
                  ),
                ),
                SettingsListTile(
                  title: "Προτιμήσεις διαγωνισμών",
                  subtitle: "Επίλεξε τις κατηγορίες που επιθυμείς",
                  leadingIcon: Icons.star_border,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PreferencesPage(),
                      ),
                    );
                  },
                ),
                BlocBuilder<NotificationCubit, List<AppNotification>>(
                  builder: (context, state) {
                    final isSubscribed = cubit.isSubscribedToAnyTopic;
                    return SettingsListTile(
                      title: "Ειδοποιήσεις",
                      subtitle:
                          "Λάβετε ειδοποιήσεις για διαγωνισμούς και προσφορές!",
                      leadingIcon: Icons.notifications_none,
                      onTap: () async {
                        try {
                          await cubit.toggleAllNotifications(!isSubscribed);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Αποτυχία ενημέρωσης ειδοποιήσεων.",
                                ),
                              ),
                            );
                          }
                        }
                      },
                      trailingWidget: Switch(
                        value: isSubscribed,
                        onChanged: (bool value) async {
                          try {
                            await cubit.toggleAllNotifications(value);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Αποτυχία ενημέρωσης ειδοποιήσεων.",
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        activeColor: NewsphoneTheme.switchActive,
                      ),
                    );
                  },
                ),
                SettingsListTile(
                  title: "Σχετικά",
                  subtitle: "Τι είναι η εφαρμογή ${FlavorConfig.instance.appName}",
                  leadingIcon: Icons.info_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutPage(),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: 8,
                  ),
                  child: Text(
                    'ΔΩΡΕΑΝ ΣΥΜΜΕΤΟΧΕΣ',
                    style: NewsphoneTypography.body13SemiBold,
                  ),
                ),
                SettingsListTile(
                  title: "Οι δωρεάν συμμετοχές μου",
                  subtitle: "Δείτε τις διαθέσιμες συμμετοχές σας",
                  leadingIcon: Icons.discount_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CouponsPage()),
                    );
                  },
                ),
                const DeleteAccountTile(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    "ΠΟΛΙΤΙΚΗ ΑΠΟΡΡΗΤΟΥ",
                    style: NewsphoneTypography.body13SemiBold,
                  ),
                ),
                SettingsListTile(
                  title: "Όροι Χρήσης",
                  subtitle: "Διάβασε τους όρους χρήσης",
                  leadingIcon: Icons.shield_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TermsPage(),
                      ),
                    );
                  },
                ),
              ]),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => launchURL('https://smartupweb.com/'),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Powered by ',
                              style: NewsphoneTypography.body13SemiBold
                                  .copyWith(
                                    color: NewsphoneTheme.textDisabled,
                                    fontSize: 12,
                                  ),
                            ),
                            Image.asset(
                              FlavorConfig.instance.poweredByLogoAsset,
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const VersionInfo(),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(child: const SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}
