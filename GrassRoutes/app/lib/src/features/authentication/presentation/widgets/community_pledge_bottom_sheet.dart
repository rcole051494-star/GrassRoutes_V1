import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_provider.dart';
import '../../../../core/design_system/app_colors.dart';

class CommunityPledgeBottomSheet extends ConsumerStatefulWidget {
  const CommunityPledgeBottomSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CommunityPledgeBottomSheet(),
    );
    return result ?? false;
  }

  @override
  ConsumerState<CommunityPledgeBottomSheet> createState() => _CommunityPledgeBottomSheetState();
}

class _CommunityPledgeBottomSheetState extends ConsumerState<CommunityPledgeBottomSheet> {
  bool _agreeToS = false;
  bool _is18 = false;
  bool _agreeGuidelines = false;

  bool _canSubmit() {
    return _agreeToS && _is18 && _agreeGuidelines;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : AppColors.neutralBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Icon(Icons.handshake_rounded, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'The Community Pledge',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Before you interact, we need to make sure we are all on the same page.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 32),
          
          _buildCheckbox(
            'I agree to the Terms of Service & Privacy Policy',
            _agreeToS,
            (v) => setState(() => _agreeToS = v ?? false),
          ),
          _buildCheckbox(
            'I confirm I am 18 years or older',
            _is18,
            (v) => setState(() => _is18 = v ?? false),
          ),
          _buildCheckbox(
            'I pledge to uphold the Community Guidelines and foster real-world connections',
            _agreeGuidelines,
            (v) => setState(() => _agreeGuidelines = v ?? false),
          ),
          
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: _canSubmit()
                ? () {
                    ref.read(pledgeStateProvider.notifier).state = true;
                    Navigator.of(context).pop(true);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('I Agree', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(String text, bool value, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 24,
            width: 24,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
