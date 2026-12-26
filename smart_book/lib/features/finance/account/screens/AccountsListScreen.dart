import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/language_keys.dart';
import '../../../../core/widgets/app_text.dart';
import '../../accounting/models/account_model.dart';
import '../../ledger/Screans/ledger_screen.dart';

import '../logic/AccountState.dart';
import '../logic/account_cubit.dart';
import '../widgets/account_list_tile.dart';
import '../widgets/accounts_empty_state.dart';
import '../widgets/accounts_error_state.dart';

class AccountsListScreen extends StatelessWidget {
  final bool selectionMode;
  final ValueChanged<AccountModel>? onAccountSelected;

  const AccountsListScreen({
    super.key,
    this.selectionMode = false,
    this.onAccountSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText(textKey: LanguageKeys.selectAccountKey),
      ),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          if (state is AccountLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AccountLoaded) {
            if (state.accounts.isEmpty) {
              return const AccountsEmptyState();
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AccountCubit>().fetchAccounts(),
              child: ListView.separated(
                itemCount: state.accounts.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final account = state.accounts[index];
                  return AccountListTile(
                    account: account,
                    onTap: () {
                      if (selectionMode) {
                        if (onAccountSelected != null) {
                          onAccountSelected!(account);
                        } else {
                          Navigator.pop(context, account);
                        }
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              LedgerScreen(accountId: account.accountId),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }
          if (state is AccountError) {
            return AccountsErrorState(
              message: state.message,
              onRetry: () => context.read<AccountCubit>().fetchAccounts(),
            );
          }
          return const AccountsEmptyState();
        },
      ),
    );
  }
}