import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/routes/app_router.dart';
import '../cubit/coins_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          BlocBuilder<CoinsCubit, CoinsState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(Icons.monetization_on, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 4),
                    Text('${state.totalCoins}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _ProfileHeader(),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Account',
            items: [
              _MenuItem(icon: Icons.currency_bitcoin, title: 'Buy Coins', onTap: () => context.pushNamed(AppRouter.inAppPurchaseRoute)),
              _MenuItem(icon: Icons.history, title: 'Coin History', onTap: () => context.pushNamed(AppRouter.coinHistoryRoute)),
              const _MenuItem(icon: Icons.favorite_outline, title: 'Wishlist', onTap: null),
              const _MenuItem(icon: Icons.local_shipping_outlined, title: 'Orders', onTap: null),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Settings',
            items: [
              const _MenuItem(icon: Icons.notifications_outlined, title: 'Notifications', onTap: null),
              const _MenuItem(icon: Icons.language_outlined, title: 'Language', onTap: null),
              _MenuItem(icon: Icons.dark_mode_outlined, title: 'Theme', onTap: () => context.pushNamed(AppRouter.themeSettingsRoute)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Support',
            items: const [
              _MenuItem(icon: Icons.help_outline, title: 'Help Center', onTap: null),
              _MenuItem(icon: Icons.policy_outlined, title: 'Privacy Policy', onTap: null),
              _MenuItem(icon: Icons.description_outlined, title: 'Terms & Conditions', onTap: null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Card(child: Column(children: items)),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.person_outline, size: 32, color: Colors.white),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('John Doe', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('john.doe@example.com', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                // TODO: Implement edit profile
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _MenuItem({required this.icon, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
