import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/routes.dart';
import '../../services/app.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image with Gradient Overlay
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuBHPKaSmrmXMvrvqqPVZalPO2Qgn3fB3wIuCL4r6ALLreeExfpneo676Edj6gUUmtWiFKAmn49Ds2lNeHONI398ESWJP0N-GaU4mJAOQ3TgCSxJVx5EUm9-SJ4cxO4Y_SLrwdI-oESGIOPLPcUlGvr-BJ5mPz0qWvK1f5gYQQw4Q5k7y9yMdFn77dVjCDXQyUiygICJ42wEM_JvZgKZAA1L1s6uogPGbl1sjMfw2dWH3Qb5OR9ZxGmJ8KSB5q-SIfnrfNPJ-asd6NU',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  // Top Logo
                  Padding(
                    padding: const EdgeInsets.only(top: 40.0),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.waves,
                            color: const Color(0xFF3b82f6),
                            size: 30,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'AURA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Center Content
                  Column(
                    children: [
                      // Title Section
                      Column(
                        children: [
                          Text(
                            'PODCAST EXPERIENCE',
                            style: TextStyle(
                              color: const Color(0xFF3b82f6),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3.6,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Your Daily Pause.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 48),

                      // Feature Cards
                      const _FeatureCard(
                        icon: Icons.auto_awesome,
                        title: 'No Clutter',
                        subtitle: 'Experience pure minimalism',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureCard(
                        icon: Icons.cloud_off,
                        title: 'Offline First',
                        subtitle: 'Listen anywhere, anytime',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureCard(
                        icon: Icons.touch_app,
                        title: 'Easy Controls',
                        subtitle: 'Simple, intuitive gestures',
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Bottom Section
                  Column(
                    children: [
                      // Get Started Button
                      Container(
                        width: double.infinity,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF3b82f6,
                              ).withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 0,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            await context.read<AppService>().completeOnboarding();
                            if (context.mounted) {
                              Navigator.pushReplacementNamed(context, AppRoutes.navigator);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3b82f6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          child: const Text('Get Started'),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Terms Text
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(
                          'By continuing, you agree to our Terms of Service and Privacy Policy.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 10,
                            height: 1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF3b82f6).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF3b82f6), size: 24),
          ),
          const SizedBox(width: 16),

          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Optional: Custom button for pressed state animation
class _AnimatedButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;

  const _AnimatedButton({required this.onPressed, required this.child});

  @override
  State<_AnimatedButton> createState() => __AnimatedButtonState();
}

class __AnimatedButtonState extends State<_AnimatedButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: _isPressed
            ? (Matrix4.identity()..scaleByDouble(0.98, 0.98, 1.0, 1.0))
            : Matrix4.identity(),
        child: widget.child,
      ),
    );
  }
}
