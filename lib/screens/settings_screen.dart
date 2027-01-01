import 'package:flutter/material.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:debtortrack/core/theme/app_colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:debtortrack/core/services/notification_service.dart';
import 'package:debtortrack/screens/message_templates_screen.dart';

import '../core/utilities/share_app.dart';
import '../core/utilities/rate_app.dart';

import 'package:debtortrack/core/services/entitlement_service.dart';
import 'package:debtortrack/auth/auth_screen.dart';
import 'package:debtortrack/screens/upgrade_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:debtortrack/screens/backup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Function to enable notification
  Future<void> _notification(BuildContext context) async {
    final permissionGranted = await NotificationService.instance
        .requestPermission();

    if (permissionGranted) {
      await NotificationService.instance.showTestNotification();
    }
  }

  // Function to open the privacy policy link in the browser
  Future<void> _privacyPolicy(BuildContext context) async {
    final httpUri = Uri.parse('https://cbntechy.github.io/DebtorTrack_privacy');
    final launched = await launchUrl(httpUri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your browser could not open the link.')),
      );
    }
  }

  // Function to enable backup
  Future<void> _checkBackup(BuildContext context) async {
    if (!EntitlementService.instance.isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const UpgradeScreen()),
      );
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      final signedIn = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );

      if (signedIn == true && mounted) {
        setState(() {});
      }

      return;
    }

    if (!context.mounted) return;

    final restored = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const BackupScreen()),
    );

    if (!context.mounted) return;
    if (restored == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  // Function to send feedback via email
  Future<void> _sendFeedback(BuildContext context) async {
    final subject = 'DebtorTrack User Feedback';
    final body =
        'Hello \n\n'
        'I would like to share some feedback about my experience using DebtorTrack.'
        '[User\'s message].\n\n'
        'Thank you.';

    final emailUri = Uri(
      scheme: 'mailto',
      path: 'supportdebtortrack@gmail.com',
      query:
          'subject=${Uri.encodeComponent(subject)}&'
          'body=${Uri.encodeComponent(body)}',
    );

    final launched = await launchUrl(emailUri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No email app is available on this device.'),
        ),
      );
    }
  }

  // Function to display currency picker for currency selection
  void _showCurrencyPicker(BuildContext context) {
    showCurrencyPicker(
      context: context,
      showFlag: true,
      showCurrencyName: true,
      showCurrencyCode: true,
      theme: CurrencyPickerThemeData(
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Search by currency name or code',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      onSelect: (currency) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('targetCurrency', currency.code);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Currency set to ${currency.name}'),
              backgroundColor: brandPurple,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      appBar: AppBar(
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Settings',
          style: ThemeData.light().textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: BottomPadding.of(context)),
        child: Material(
          color: titleLargeText,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACCOUNT & BUSINESS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cardColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                // Upgrade to Pro ListTile
                SizedBox(height: 8),
                ListTile(
                  tileColor: backgroundColor,
                  title: Text(
                    'Upgrade to Pro',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: titleLargeText,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    'Unlimited debtors & cloud sync',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Color(0xFF6B4CAD),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  minVerticalPadding: 18,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpgradeScreen(),
                      ),
                    );
                  },
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Color(0xFF6B4CAD),
                    ),
                    margin: EdgeInsets.all(8),
                    child: FaIcon(
                      FontAwesomeIcons.medal,
                      color: titleLargeText,
                    ),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                SizedBox(height: 10),

                // SECOND PART
                Row(
                  children: [
                    Text(
                      'PREFERENCES',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: cardColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Material(
                  color: titleLargeText,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          'Reminder settings',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        subtitle: Text(
                          'Daily local overdue notifications',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 16,
                              ),
                        ),

                        onTap: () => _notification(context),
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Color(0xFF6B4CAD),
                          ),
                          child: Icon(
                            Icons.notifications,
                            color: titleLargeText,
                            size: 30,
                          ),
                        ),
                      ),

                      // Message templates ListTile
                      ListTile(
                        title: Text(
                          'Message templates',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        subtitle: Text(
                          'Default: Friendly Reminder',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 16,
                              ),
                        ),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const MessageTemplatesScreen(),
                            ),
                          );
                        },
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Color(0xFF6B4CAD),
                          ),
                          child: Icon(
                            Icons.message,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Color(0xFF20172E),
                          size: 30,
                        ),
                      ),

                      // Currency selection ListTile
                      ListTile(
                        title: Text(
                          'Currency selection',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        subtitle: Text(
                          'Set your preferred display currency for transactions',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 16,
                              ),
                        ),

                        onTap: () => _showCurrencyPicker(context),
                        leading: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Color(0xFF6B4CAD),
                          ),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.money,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),

                      // Cloud Backup ListTile
                      ListTile(
                        title: Row(
                          children: [
                            Text(
                              'Cloud backup',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Color(0xFF20172E),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Color(0xFF6B4CAD),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                'Pro',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: titleLargeText,
                                      fontSize: 18,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          'Auto-sync across devices',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 14,
                              ),
                        ),
                        onTap: () => _checkBackup(context),
                        leading: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Color(0xFF6B4CAD),
                          ),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.backup_outlined,
                            color: titleLargeText,
                            size: 30,
                          ),
                        ),
                        trailing: Icon(
                          Icons.lock_outline,
                          color: Color(0xFF20172E),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 10),
                // APP & SUPPORT
                Text(
                  'APP & SUPPORT',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cardColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Material(
                  color: titleLargeText,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    children: [
                      // Rate App ListTile
                      SizedBox(height: 8),
                      ListTile(
                        title: Text(
                          "Rate App",
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        onTap: () {
                          rateApp(context);
                        },
                        leading: Container(
                          decoration: (BoxDecoration(
                            color: Color(0xFF6B4CAD),
                            borderRadius: BorderRadius.circular(8),
                          )),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.star,
                            size: 30,
                            color: titleLargeText,
                          ),
                        ),
                        trailing: (Icon(
                          Icons.chevron_right_outlined,
                          size: 30,
                          color: Color(0xFF20172E),
                        )),
                      ),
                      // Share App ListTile
                      ListTile(
                        title: Text(
                          "Share App",
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        onTap: () {
                          // Implement app sharing functionality here
                          shareApp(context);
                        },
                        leading: Container(
                          decoration: BoxDecoration(
                            color: Color(0xFF6B4CAD),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.share_outlined,
                            color: titleLargeText,
                            size: 30,
                          ),
                        ),
                        trailing: (Icon(
                          Icons.chevron_right_outlined,
                          size: 30,
                          color: Color(0xFF20172E),
                        )),
                      ),
                      // Privacy ListTile
                      ListTile(
                        title: Text(
                          "Privacy Policy",
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Color(0xFF20172E),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        onTap: () => _privacyPolicy(context),
                        leading: Container(
                          decoration: BoxDecoration(
                            color: Color(0xFF6B4CAD),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.privacy_tip_outlined,
                            color: titleLargeText,
                            size: 30,
                          ),
                        ),
                        trailing: (Icon(
                          Icons.chevron_right_outlined,
                          size: 30,
                          color: Color(0xFF20172E),
                        )),
                      ),
                    ],
                  ),
                ),

                // Support ListTile
                ListTile(
                  title: Text(
                    "Support",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Color(0xFF20172E),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () {
                    _sendFeedback(context);
                  },
                  leading: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF6B4CAD),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.support_outlined,
                      color: titleLargeText,
                      size: 30,
                    ),
                  ),
                  trailing: (Icon(
                    Icons.chevron_right_outlined,
                    size: 30,
                    color: Color(0xFF20172E),
                  )),
                ),

                SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'DebtorTrack v1.0.8',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'Made with calm for small businesses',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 10),
                        textAlign: TextAlign.center,
                      ),

                     
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
