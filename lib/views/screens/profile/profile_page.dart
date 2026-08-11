import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/currency_model.dart';
import 'package:lyfe_sense/models/app_user.dart';
import 'package:lyfe_sense/services/currency_exchange_service.dart';
import 'package:lyfe_sense/views/screens/account/manage_account_screen.dart';
import 'package:lyfe_sense/views/screens/category/manage_categories_screen.dart';
import 'package:lyfe_sense/views/screens/profile/currency_selection_screen.dart';
import 'package:lyfe_sense/viewmodels/auth_viewmodel.dart';
import '../navigation_menu.dart';
import 'profile_edit_screen.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final CurrencyExchangeService _currencyService = CurrencyExchangeService.instance;
  DateTime? _lastTimeBackButtonWasTapped;

  Future<void> _signOut() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await ref.read(authViewModelProvider.notifier).signOut();
      ref.read(navigationIndexProvider.notifier).setIndex(0);
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(appUserProfileProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastTimeBackButtonWasTapped == null ||
            now.difference(_lastTimeBackButtonWasTapped!) > const Duration(seconds: 2)) {
          _lastTimeBackButtonWasTapped = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit the app'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
          elevation: 0,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(appUserProfileProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              profileAsync.when(
                data: (appUser) => Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: appUser?.photo != null && appUser!.photo!.isNotEmpty
                              ? CircleAvatar(
                                  radius: 33,
                                  backgroundImage: NetworkImage(appUser.photo!),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appUser?.name ?? 'User',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                appUser?.email ?? 'No Email',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: appUser == null
                              ? null
                              : () async {
                                  final result = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ProfileEditScreen(user: appUser),
                                    ),
                                  );
                                  if (result == true) {
                                    ref.invalidate(appUserProfileProvider);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Error loading profile: $err'),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('Manage Categories'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManageCategoriesScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet_outlined),
                      title: const Text('Manage Accounts'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManageAccountsScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ValueListenableBuilder<Currency>(
                      valueListenable: _currencyService.activeCurrencyNotifier,
                      builder: (context, selectedCurrency, child) {
                        return ListTile(
                          leading: const Icon(Icons.attach_money_outlined),
                          title: const Text('Select Currency'),
                          subtitle: Text('${selectedCurrency.name} (${selectedCurrency.symbol})'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CurrencySelectionScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Sign Out',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  onTap: _signOut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
