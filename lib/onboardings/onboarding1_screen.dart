import 'package:debtortrack/screens/debtor_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding2_screen.dart';
import '../core/theme/app_colors.dart';

class Onboarding1Screen extends StatefulWidget {
  const Onboarding1Screen({super.key});

  @override
  State<Onboarding1Screen> createState() => _Onboarding1ScreenState();
}

class _Onboarding1ScreenState extends State<Onboarding1Screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    'DebtorTrack',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: cardColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('onboardingComplete', true);
                      if (!context.mounted) return;
                      // Later: go straight to the debtor list screen.
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return DebtorListScreen();
                          },
                        ),
                        (route) => false,
                      );
                    },
                    child: Text(
                      'Skip',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cardColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 300,
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                       color: titleMediumText,
                      ),
                      child: Image.asset(
                        'assets/images/onboardingscreen5.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      leading: Card(
                        color: cardColor,
                        child: Icon(Icons.check, color: Colors.white),
                      ),
                      trailing: Container(
                        margin: EdgeInsets.all(8),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 1),
                          color: cardColor,
                        ),

                        child: Text(
                          'Settled',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        "Maya's Bakery",
                        style: ThemeData.light().textTheme.displayLarge?.copyWith(
                          color: backgroundColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,),
                      ),
                      subtitle: Text("Paid \$45.00 just now"),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Text(
                  'Get paid without the stress',
                  style: ThemeData.light().textTheme.titleLarge?.copyWith(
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
                'DebtorTrack helps you keep every customer debt organized in one simple place',
                style: ThemeData.light().textTheme.labelLarge?.copyWith(
                  color: cardColor,
                  fontSize: 18,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              const Row(
                children: [
                  _PageIndicator(isActive: true, accentColor: Color(0xFF4D2C8D)),
                  SizedBox(width: 10),
                  _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                  SizedBox(width: 10),
                  _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                  SizedBox(width: 10),
                  _PageIndicator(accentColor: Color(0xFF4D2C8D)),
                ],
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 62,
                child: ElevatedButton(
                  onPressed: () {
                    // Later: open onboarding page 2.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Onboarding2Screen(),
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
                    style: ThemeData.light().textTheme.titleLarge?.copyWith(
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
      width: isActive ? 30 : 14,
      height: 14,
      decoration: BoxDecoration(
        color: isActive ? accentColor : const Color(0xFF827292),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
