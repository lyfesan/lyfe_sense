import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lyfe_sense/models/account.dart';
import 'package:lyfe_sense/viewmodels/account_viewmodel.dart';
import 'package:lyfe_sense/views/screens/account/add_account_screen.dart';

class ManageAccountsScreen extends ConsumerWidget {
  const ManageAccountsScreen({super.key});

  Future<void> _showEditAccountDialog(BuildContext context, WidgetRef ref, AccountModel account) async {
    final TextEditingController nameController = TextEditingController(text: account.name);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final bool? shouldUpdate = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Account Name'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Account Name'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a name' : null,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
            ),
          ],
        );
      },
    );

    if (shouldUpdate == true) {
      await ref.read(accountViewModelProvider.notifier).updateAccount(
            account.id,
            nameController.text.trim(),
          );
    }
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref, AccountModel account) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Are you sure you want to delete "${account.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(accountViewModelProvider.notifier).deleteAccount(account.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(accountViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Accounts'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAccountScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: accountState.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('No financial accounts found.'));
          }

          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              return ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: Text(account.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showEditAccountDialog(context, ref, account),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteAccount(context, ref, account),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error loading accounts: $err')),
      ),
    );
  }
}
