import 'package:debtortrack/screens/debtor_list_screen.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

import 'package:shared_preferences/shared_preferences.dart';

class Onboarding5Screen extends StatelessWidget {
  const Onboarding5Screen({super.key});

  Future<void> _finishOnboarding(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('onboardingComplete', true);

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DebtorListScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DebtorTrack',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: cardColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const Spacer(),

              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/onboardingscreen2.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const Spacer(),

              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      'Your business records, always ready',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: backgroundColor,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Track purchase history, save notes, back up your list, and unlock more with Pro.',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: cardColor, fontSize: 18, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 36),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                  SizedBox(width: 10),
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
                ],
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 62,
                child: ElevatedButton(
                  onPressed: () {
                    // Later: open DebtorListScreen.
                    _finishOnboarding(context);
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
                    'Get Started',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
      width: isActive ? 40 : 14,
      height: 14,
      decoration: BoxDecoration(
        color: isActive ? accentPurple : const Color(0xFF827292),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
