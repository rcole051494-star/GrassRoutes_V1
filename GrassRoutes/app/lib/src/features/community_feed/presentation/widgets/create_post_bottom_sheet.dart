import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../data/feed_repository.dart';
import '../../domain/post_model.dart';
import '../../../authentication/data/auth_provider.dart';
import '../../../authentication/presentation/widgets/community_pledge_bottom_sheet.dart';

class CreatePostBottomSheet extends ConsumerStatefulWidget {
  const CreatePostBottomSheet({super.key});

  @override
  ConsumerState<CreatePostBottomSheet> createState() => _CreatePostBottomSheetState();
}

class _CreatePostBottomSheetState extends ConsumerState<CreatePostBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  PostCategory _selectedCategory = PostCategory.community;

  void _submitPost() async {
    if (_controller.text.trim().isEmpty) return;
    
    // 1. Check Community Pledge
    final hasPledged = ref.read(pledgeStateProvider);
    if (!hasPledged) {
      final pledged = await CommunityPledgeBottomSheet.show(context);
      if (!pledged) return; // User declined or dismissed
    }

    // 2. Check KYC
    final isKycVerified = ref.read(kycStateProvider);
    if (!isKycVerified) {
      if (!mounted) return;
      _showKycPrompt(context);
      return;
    }

    // 3. Set Expiry Dates
    DateTime expiresAt;
    if (_selectedCategory == PostCategory.smallBusiness || _selectedCategory == PostCategory.communityGroup) {
      expiresAt = DateTime.now().add(const Duration(days: 30));
    } else {
      expiresAt = DateTime.now().add(const Duration(days: 7));
    }

    ref.read(feedRepositoryProvider).addPost(
      _controller.text.trim(),
      category: _selectedCategory,
      expiresAt: expiresAt,
    );
    Navigator.pop(context);
  }
  
  void _showKycPrompt(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.verified_user_rounded, size: 64, color: AppColors.greenPrimary),
            const SizedBox(height: 16),
            Text(
              'Identity Verification Required',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'To keep GrassRoutes safe and high-trust, you must verify your identity before posting or messaging.',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ref.read(authServiceProvider).verifyKyc();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('KYC Verification simulated.')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.greenPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Verify with Stripe Identity', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: bottomInset + 24,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.neutralTextSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
            'Create a Post',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: PostCategory.values.map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCategory = category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          
          TextField(
            controller: _controller,
            maxLines: 4,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Offer a service or organize a connection...',
              hintStyle: TextStyle(color: AppColors.neutralTextSecondary.withOpacity(0.5)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.greenPrimary, width: 2),
              ),
              filled: true,
              fillColor: theme.cardTheme.color,
            ),
          ),
          
          const SizedBox(height: 24),
          
          ElevatedButton(
            onPressed: _submitPost,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.greenPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Publish to Community',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
