import 'package:debtortrack/screens/debtor_list_screen.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding5_screen.dart';
import '../core/theme/app_colors.dart';

class Onboarding4Screen extends StatefulWidget {
  const Onboarding4Screen({super.key});

  @override
  State<Onboarding4Screen> createState() => _Onboarding4ScreenState();
}

class _Onboarding4ScreenState extends State<Onboarding4Screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = (constraints.maxHeight * 0.28).clamp(
              160.0,
              260.0,
            );

            final horizontalPadding = constraints.maxWidth < 360 ? 20.0 : 28.0;

            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: BottomPadding.of(context)),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'DebtorTrack',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: cardColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();

                              await prefs.setBool('onboardingComplete', true);

                              if (!context.mounted) return;

                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DebtorListScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            child: Text(
                              'Skip',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: cardColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ],
                      ),

                      // IMAGE AND REMINDER PREVIEWS
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: imageHeight,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/images/onboardingscreen3.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          _ReminderTile(
                            icon: Icons.chat_bubble,
                            title: 'WhatsApp Reminder',
                            subtitle: '"Hi Maya, just a friendly note on i..',
                          ),

                          const SizedBox(height: 8),

                          _ReminderTile(
                            icon: Icons.email,
                            title: 'Email Reminder',
                            subtitle: 'Send a polite reminder via email.',
                          ),
                        ],
                      ),

                      // TEXT CONTENT
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              'Remind customers with confidence',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: backgroundColor,
                                    fontSize: constraints.maxWidth < 360
                                        ? 29
                                        : 34,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Choose WhatsApp or email, select a message template, and send a polite reminder.',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: cardColor,
                                  fontSize: 18,
                                  height: 1.5,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),

                      // FOOTER
                      Column(
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                              SizedBox(width: 10),
                              _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                              SizedBox(width: 10),
                              _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                              SizedBox(width: 10),
                              _PageIndicator(
                                isActive: true,
                                accentColor: Color(0xFF4D2C8D),
                              ),
                              SizedBox(width: 10),
                              _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                            ],
                          ),

                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const Onboarding5Screen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: backgroundColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                'Next',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final bool isActive;
  final Color accentColor;

  const _PageIndicator({this.isActive = false, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isActive ? 30 : 14,
      height: 14,
      decoration: BoxDecoration(
        color: isActive ? accentColor : const Color(0xFF827292),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}


class _ReminderTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ReminderTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
          ),
        ),
        trailing: Icon(
          Icons.send,
          color: cardColor,
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: backgroundColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
