// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../core/theme.dart';
import '../../providers/room_providers.dart';
import '../../widgets/brand_mark.dart';

/// Styled authentication screen securing rooms and saving borrow/return activity.
class NeedloopAuthScreen extends ConsumerWidget {
  const NeedloopAuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiClient = ref.watch(serverpodClientProvider);

    final authCard = SignalCard(
      padding: const EdgeInsets.all(24),
      shadowOffset: const Offset(5, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: NeedloopColors.live,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'SIGN IN TO CONTINUE',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 1.25,
                    color: NeedloopColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SignInWidget(
            client: apiClient,
            onAuthenticated: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: NeedloopColors.live,
                  content: Text('Signed in! Your activity is now saved.'),
                ),
              );
            },
            onError: (error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: NeedloopColors.error,
                  content: Text('Sign-in failed: $error'),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const TicketDivider(),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: NeedloopColors.inkMuted,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'In local preview, verification codes appear under Logs in Serverpod App Studio.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      body: SignalBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop =
                  constraints.maxWidth >= NeedloopBreakpoints.desktop;

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 20,
                    vertical: isDesktop ? 36 : 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1040 : 460,
                    ),
                    child: isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 6,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 48),
                                  child: _AuthBrandPitch(isDesktop: true),
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 430,
                                  ),
                                  child: authCard,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _AuthBrandPitch(isDesktop: false),
                              const SizedBox(height: 22),
                              authCard,
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AuthBrandPitch extends StatelessWidget {
  const _AuthBrandPitch({required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: NeedloopColors.ink,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: NeedloopColors.live,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SECURE ACCESS · ACTIVITY SAVED',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: NeedloopColors.surface,
                  fontSize: 10.5,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const NeedloopWordmark(large: true),
        const SizedBox(height: 12),
        Text(
          isDesktop
              ? 'Protected room boards & saved borrow tracking.'
              : 'Sign in to join rooms and save every borrow & return.',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: isDesktop ? 28 : 22,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'When a friend borrows a pen, charger, or anything else, enter its cost in ₹. '
          'Items above ₹5 are automatically flagged as requiring return.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: NeedloopColors.inkMuted,
          ),
        ),
        if (isDesktop) ...[
          const SizedBox(height: 24),
          const _SecurityPoint(
            icon: Icons.lock_outline_rounded,
            color: NeedloopColors.claimed,
            title: 'Verified login credentials',
            subtitle: 'Secure sign-in powered by Serverpod authentication.',
          ),
          const SizedBox(height: 12),
          const _SecurityPoint(
            icon: Icons.history_rounded,
            color: NeedloopColors.live,
            title: 'Saved activity history',
            subtitle:
                'Every room item and lent product stays saved to your account.',
          ),
          const SizedBox(height: 12),
          const _SecurityPoint(
            icon: Icons.currency_rupee_rounded,
            color: NeedloopColors.signal,
            title: 'Automatic ₹5+ return rule',
            subtitle:
                'Cost above ₹5 requires return; ₹5 or less needs no return.',
          ),
        ],
      ],
    );
  }
}

class _SecurityPoint extends StatelessWidget {
  const _SecurityPoint({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: NeedloopColors.surface,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: NeedloopColors.ink, width: 1.5),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
