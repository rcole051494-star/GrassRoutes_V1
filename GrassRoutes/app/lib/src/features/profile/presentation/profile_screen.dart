import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import '../../../core/design_system/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentThemeMode = ref.watch(themeProvider);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  title: Text(
                    'My Profile',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                  background: Container(
                    color: theme.colorScheme.surface.withOpacity(0.6),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _showSettingsSheet(context, ref),
              ),
              const SizedBox(width: 12),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.05)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          child: Icon(Icons.person_rounded, size: 40, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 16),
                        Text('Anonymous Member', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Consumer(
                          builder: (context, ref, child) {
                            // In a real app we'd read this from the user's Firestore profile
                            // For the MVP demo, we'll use a local state provider to simulate the flow
                            final isVerified = ref.watch(kycProvider);
                            
                            if (isVerified) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified_rounded, size: 16, color: Colors.green),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Stripe Identity Verified',
                                      style: theme.textTheme.labelLarge?.copyWith(color: Colors.green),
                                    ),
                                  ],
                                ),
                              );
                            }
                            
                            return ActionChip(
                              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                              side: BorderSide.none,
                              avatar: Icon(Icons.shield_outlined, size: 16, color: theme.colorScheme.primary),
                              label: Text('Get Verified via Stripe', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                _startStripeIdentityFlow(context, ref);
                              },
                            );
                          }
                        )
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  Text(
                    'App Settings',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Theme Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.05)),
                      borderRadius: BorderRadius.circular(16),
                      color: theme.cardTheme.color,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text('Appearance', style: theme.textTheme.titleMedium),
                          ],
                        ),
                        DropdownButton<ThemeMode>(
                          value: currentThemeMode,
                          underline: const SizedBox(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          items: const [
                            DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                            DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                            DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                          ],
                          onChanged: (ThemeMode? newValue) {
                            if (newValue != null) {
                              ref.read(themeProvider.notifier).state = newValue;
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  
                  Text(
                    'Community',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildMenuTile(context, Icons.shield_outlined, 'Privacy & Security', 'Manage account security',
                    onTap: () => _showE2EESheet(context)),
                  _buildMenuTile(context, Icons.volunteer_activism_outlined, 'My Impact', 'View your contributions',
                    onTap: () => _showImpactSheet(context)),
                  _buildMenuTile(context, Icons.help_outline_rounded, 'Support', 'Get help anonymously',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Contacting secure support...'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          backgroundColor: theme.colorScheme.primary,
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 140),
          ),
        ],
      ),
    );
  }

  void _showE2EESheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Icon(Icons.security_rounded, size: 48, color: Colors.green),
            const SizedBox(height: 16),
            Text('Privacy Settings', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Your messages and data are secure and private.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showImpactSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Icon(Icons.volunteer_activism, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('Your Impact Score', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('You have helped 12 local businesses and joined 4 community events this month!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _SettingsSheet(),
    );
  }

  Widget _buildMenuTile(BuildContext context, IconData icon, String title, String subtitle, {required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.05)),
              borderRadius: BorderRadius.circular(16),
              color: theme.cardTheme.color,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Settings Sheet ─────────────────────────────────────────────────────────────
final kycProvider = StateProvider<bool>((ref) => false);

void _startStripeIdentityFlow(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          bool isScanning = true;
          
          Future.delayed(const Duration(seconds: 3), () {
            if (context.mounted) {
              setState(() => isScanning = false);
              Future.delayed(const Duration(seconds: 1), () {
                if (context.mounted) {
                  Navigator.pop(ctx);
                  ref.read(kycProvider.notifier).state = true;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Identity verified successfully!'), backgroundColor: Colors.green),
                  );
                }
              });
            }
          });

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isScanning) ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  const Text('Connecting to Stripe Identity...', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Please have your ID ready.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ] else ...[
                  const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  const Text('Verification Complete!', style: TextStyle(fontWeight: FontWeight.bold)),
                ]
              ],
            ),
          );
        }
      );
    }
  );
}

class _SettingsSheet extends StatefulWidget {
  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _communityAlerts = true;
  bool _dmNotifications = true;
  bool _localEvents = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Settings', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('Notifications', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildToggleTile(context, icon: Icons.campaign_rounded, title: 'Community Alerts', subtitle: 'New posts and activity in your area', value: _communityAlerts, onChanged: (v) => setState(() => _communityAlerts = v)),
            _buildToggleTile(context, icon: Icons.lock_outline_rounded, title: 'Secure DM Alerts', subtitle: 'Notify when you receive a secure message', value: _dmNotifications, onChanged: (v) => setState(() => _dmNotifications = v)),
            _buildToggleTile(context, icon: Icons.event_rounded, title: 'Local Events', subtitle: 'Upcoming events in your neighborhood', value: _localEvents, onChanged: (v) => setState(() => _localEvents = v)),
            const SizedBox(height: 16),
            Text('Account', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: theme.colorScheme.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
              ),
              title: Text('Delete Account', style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold)),
              subtitle: const Text('Permanently remove your anonymous data'),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: const Text('Delete Account?', style: TextStyle(fontWeight: FontWeight.bold)),
                    content: const Text('This will permanently delete your anonymous account and all associated data. This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          try {
                            final uid = FirebaseAuth.instance.currentUser?.uid;
                            if (uid != null) {
                              await FirebaseFirestore.instance.collection('users').doc(uid).delete();
                              await FirebaseAuth.instance.currentUser?.delete();
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to delete account: $e')),
                              );
                            }
                          }
                        }, 
                        child: Text('Delete', style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold))
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            Center(child: Text('GrassRoutes v1.0.0 • Zero Ads • Zero PII', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.4)))),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTile(BuildContext context, {required IconData icon, required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: theme.colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeColor: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

