import 'package:flutter/material.dart';

import '../../navigation/routes.dart';

class LogInScreen extends StatelessWidget {
  const LogInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a0f18),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuD8YtQeBD_Hv5LUZLnaXCo3RcWIvt2Ga5gpwwl819rirFB8Et07HzudyL3-iwcYCeO5-pfcJ83diqXHbP6hJNAN6KDtAsRA4KeigonIqZHOitHTH7J71YshrRIaEmAgBSuteejpD6xcOyfMBDVPi5ozh1_nVpNkUeckdtReLID7fxyi4PcZBkyh_2XHlcKEFD7fXVXaUUVtIrP-3-8H3wbWLI96rXdrM0_ViykPyFFTXdW6ZclVhATEwHfdl7SUiXNgBcEiXB-cFOQ',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Gradient Overlays
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.4),
                    Colors.transparent,
                    const Color(0xFF0a0f18).withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
            // Additional black overlay
            Container(color: Colors.black.withValues(alpha: 0.2)),

            // Top Decorative Icon
            const Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: 0.2,
                child: Icon(Icons.graphic_eq, color: Colors.white, size: 60),
              ),
            ),

            // Main Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  children: [
                    const Spacer(),

                    // Text Content Section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Listen\nEffortlessly.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: MediaQuery.of(context).size.width > 430
                                ? 60
                                : 48,
                            fontWeight: FontWeight.w500,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            'The most minimal podcast experience, designed for you.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: MediaQuery.of(context).size.width > 430
                                  ? 20
                                  : 18,
                              fontWeight: FontWeight.w300,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Bottom Buttons Section
                    Column(
                      children: [
                        // Primary Button
                        _GlowButton(
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.navigator);
                          },
                          child: Text(
                            'Start Listening',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Secondary Text Button
                        TextButton(
                          onPressed: () {
                            // TODO:
                            // Handle sign in navigation
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xFF94a3b8),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Already have an account? ',
                                ),
                                TextSpan(
                                  text: 'Sign in',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;

  const _GlowButton({required this.child, this.onPressed});

  @override
  State<_GlowButton> createState() => __GlowButtonState();
}

class __GlowButtonState extends State<_GlowButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed ?? () {},
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: _isPressed
            ? (Matrix4.identity()..scaleByDouble(0.98, 0.98, 1.0, 1.0))
            : Matrix4.identity(),
        child: Container(
          width: double.infinity,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
                blurRadius: 25,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}
