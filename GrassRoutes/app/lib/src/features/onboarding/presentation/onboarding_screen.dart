import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/design_system/app_colors.dart';
import '../../authentication/data/auth_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? theme.colorScheme.surface : AppColors.neutralBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  // Page 1: Welcome
                  _OnboardingPage(
                    visual: Center(
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: isDark ? theme.colorScheme.surfaceContainerHighest : AppColors.neutralSurface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.greenPrimary.withOpacity(0.15),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.grass_rounded, size: 64, color: theme.colorScheme.primary);
                            },
                          ),
                        ),
                      ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleXY(end: 1.05, duration: 2.seconds).elevation(),
                    ),
                    headline: 'Welcome to GrassRoutes',
                    subheadline: 'Your hyper-local community network.\nBuilt for Philadelphia.',
                  ),

                  // Page 2: Mission
                  _OnboardingPage(
                    visual: _buildIconCircle(context, Icons.people_alt_rounded, Colors.purple, size: 100, iconSize: 48)
                        .animate().fade(duration: 600.ms).slideY(begin: 0.2),
                    headline: 'Real World Connections',
                    subheadline: 'This isn\'t a place to find lost pets. We exist to help you put the phone down, offer services, and foster real human connections.',
                  ),

                  // Page 3: Streamlined
                  _OnboardingPage(
                    visual: _buildIconCircle(context, Icons.filter_alt_rounded, Colors.blue, size: 100, iconSize: 48)
                        .animate().fade(duration: 600.ms).slideY(begin: 0.2),
                    headline: 'A Streamlined Feed',
                    subheadline: 'No endless doomscrolling. One active post per neighbor means you only see what matters most right now.',
                  ),
                  
                  // Page 4: Secure & Private
                  _OnboardingPage(
                    visual: _buildIconCircle(context, Icons.security_rounded, Colors.green, size: 100, iconSize: 48)
                        .animate().fade(duration: 600.ms).slideY(begin: 0.2),
                    headline: 'Secure & High-Trust',
                    subheadline: 'Zero ads. Zero tracking. A verified, high-trust community where your privacy comes first.',
                  ),
                  
                  // Page 5: Choose Neighborhood & Auth
                  _CommunityPledgePage(
                    onComplete: (String neighborhood) async {
                      try {
                        await ref.read(authServiceProvider).signInAnonymously();
                        if (mounted) context.go('/feed');
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            
            // Bottom Indicator & Next Button Row
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dot Indicator
                  Row(
                    children: List.generate(_totalPages, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  
                  // Next / Skip Button
                  if (_currentPage < _totalPages - 1)
                    TextButton(
                      onPressed: _nextPage,
                      child: Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 64),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconCircle(BuildContext context, IconData icon, Color color, {double size = 80, double iconSize = 40}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final Widget visual;
  final String headline;
  final String subheadline;

  const _OnboardingPage({
    required this.visual,
    required this.headline,
    required this.subheadline,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(flex: 2),
          visual,
          const SizedBox(height: 64),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 32,
              letterSpacing: -1.0,
            ),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
          const SizedBox(height: 16),
          Text(
            subheadline,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              height: 1.4,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 500.ms),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

class _CommunityPledgePage extends StatefulWidget {
  final Future<void> Function(String) onComplete;
  
  const _CommunityPledgePage({required this.onComplete});

  @override
  State<_CommunityPledgePage> createState() => _CommunityPledgePageState();
}

class _CommunityPledgePageState extends State<_CommunityPledgePage> {
  String? _selectedNeighborhood;
  bool _isLoading = false;
  
  final List<String> _neighborhoods = [
    'Center City',
    'North Philly',
    'South Philly',
    'Fishtown',
    'Other',
  ];

  void _handleComplete() async {
    if (_selectedNeighborhood == null) return;
    setState(() => _isLoading = true);
    await widget.onComplete(_selectedNeighborhood!);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          Text(
            'Where do you live?',
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 28,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 32),
          
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: _neighborhoods.map((name) {
              final isSelected = _selectedNeighborhood == name;
              return ChoiceChip(
                label: Text(name),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedNeighborhood = selected ? name : null);
                },
                selectedColor: theme.colorScheme.primary,
                labelStyle: TextStyle(
                  color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              );
            }).toList(),
          ),
          
          const SizedBox(height: 48),
          
          // Final Submit Button
          AnimatedOpacity(
            opacity: _selectedNeighborhood != null ? 1.0 : 0.4,
            duration: const Duration(milliseconds: 300),
            child: ElevatedButton(
              onPressed: _selectedNeighborhood != null && !_isLoading ? _handleComplete : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 20),
                elevation: 4,
                shadowColor: theme.colorScheme.primary.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : const Text(
                      'Enter App',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 48),
        ],
      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
    );
  }
}
