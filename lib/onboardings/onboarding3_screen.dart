import 'package:debtortrack/screens/debtor_list_screen.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:flutter/material.dart';

import 'onboarding4_screen.dart';
import '../core/theme/app_colors.dart';

import 'package:shared_preferences/shared_preferences.dart';

class Onboarding3Screen extends StatelessWidget {
  const Onboarding3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Adapt the image to the available screen height.
            final imageHeight = (constraints.maxHeight * 0.28).clamp(
              160.0,
              260.0,
            );

            // Reduce horizontal padding on narrower phones.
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

                      // IMAGE AND CUSTOMER GRID
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: imageHeight,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/images/onboardingscreen1.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 4.0,
                                children: [
                                  _StatusTile(
                                    title: 'Upcoming',
                                    iconColor: titleLargeText,
                                    backgroundColor: accentPurple,
                                  ),
                                  _StatusTile(
                                    title: 'Overdue',
                                    iconColor: titleLargeText,
                                    backgroundColor: Colors.red.withValues(alpha: 1.0),
                                  ),
                                  _StatusTile(
                                    title: 'Paid',
                                    iconColor: titleLargeText,
                                    backgroundColor: Colors.green.withValues(alpha: 1.0),
                                  ),
                                  _StatusTile(
                                    title: 'Due Today',
                                    iconColor: titleLargeText,
                                    backgroundColor: Colors.orange.withValues(alpha: 1.0),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: cardColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              
                              children:[Text('Tap any status to preview', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cardColor, fontSize: 14)), Icon(Icons.touch_app, color: cardColor, size: 20),]
                            ),
                          )
                        ],
                      ),

                      // TEXT CONTENT
                      Column(
                        children: [
                          Text(
                            'Stay ahead of due dates',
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

                          const SizedBox(height: 8),

                          Text(
                            'See which payments are upcoming, due today, overdue, or already paid.',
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
                              _PageIndicator(
                                accentColor: Color(0xFF4D2C8D),
                                isActive: true,
                              ),
                              SizedBox(width: 10),
                              _PageIndicator(accentColor: Color(0xFF4D2C8D)),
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
                                        const Onboarding4Screen(),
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

class _StatusTile extends StatelessWidget {
  final String title;
  final Color iconColor;
  final Color backgroundColor;

  const _StatusTile({required this.title, required this.iconColor, required this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(8),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Icon(
          Icons.calendar_month_outlined,
          color: iconColor,
          size: 22,
        ),
        title: Text(
          title,
          style: Theme.of( context).textTheme.labelLarge?.copyWith(
                color: titleLargeText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}
