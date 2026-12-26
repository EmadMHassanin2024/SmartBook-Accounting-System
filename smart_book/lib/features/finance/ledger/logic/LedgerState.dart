import 'package:equatable/equatable.dart';
import 'package:smart_book/features/finance/accounting/models/account_model.dart';
import '../models/ledger_transaction_model.dart';

abstract class LedgerState extends Equatable {
  final bool isAccountsPickerOpen;
  final List<AccountModel> accounts;
  final bool loadingAccounts;
  final String? accountsError;
  final int? selectedAccountId;

  const LedgerState({
    this.isAccountsPickerOpen = false,
    this.accounts = const [],
    this.loadingAccounts = false,
    this.accountsError,
    this.selectedAccountId,
  });

  @override
  List<Object?> get props => [
    isAccountsPickerOpen,
    accounts,
    loadingAccounts,
    accountsError,
    selectedAccountId,
  ];
}

class LedgerInitial extends LedgerState {
  const LedgerInitial({
    super.isAccountsPickerOpen = false,
    super.accounts = const [],
    super.loadingAccounts = false,
    super.accountsError,
    super.selectedAccountId,
  });

  LedgerInitial copyWith({
    bool? isAccountsPickerOpen,
    List<AccountModel>? accounts,
    bool? loadingAccounts,
    String? accountsError,
    bool clearAccountsError = false,
    int? selectedAccountId,
  }) {
    return LedgerInitial(
      isAccountsPickerOpen: isAccountsPickerOpen ?? this.isAccountsPickerOpen,
      accounts: accounts ?? this.accounts,
      loadingAccounts: loadingAccounts ?? this.loadingAccounts,
      accountsError: clearAccountsError ? null : (accountsError ?? this.accountsError),
      selectedAccountId: selectedAccountId ?? this.selectedAccountId,
    );
  }
}

class LedgerLoading extends LedgerState {
  const LedgerLoading({
    super.isAccountsPickerOpen = false,
    super.accounts = const [],
    super.loadingAccounts = false,
    super.accountsError,
    super.selectedAccountId,
  });

  LedgerLoading copyWith({
    bool? isAccountsPickerOpen,
    List<AccountModel>? accounts,
    bool? loadingAccounts,
    String? accountsError,
    bool clearAccountsError = false,
    int? selectedAccountId,
  }) {
    return LedgerLoading(
      isAccountsPickerOpen: isAccountsPickerOpen ?? this.isAccountsPickerOpen,
      accounts: accounts ?? this.accounts,
      loadingAccounts: loadingAccounts ?? this.loadingAccounts,
      accountsError: clearAccountsError ? null : (accountsError ?? this.accountsError),
      selectedAccountId: selectedAccountId ?? this.selectedAccountId,
    );
  }
}

class LedgerLoaded extends LedgerState {
  final List<LedgerTransaction> transactions;
  final double openingBalance;

  const LedgerLoaded({
    required this.transactions,
    required this.openingBalance,
    super.isAccountsPickerOpen = false,
    super.accounts = const [],
    super.loadingAccounts = false,
    super.accountsError,
    super.selectedAccountId,
  });

  LedgerLoaded copyWith({
    List<LedgerTransaction>? transactions,
    double? openingBalance,
    bool? isAccountsPickerOpen,
    List<AccountModel>? accounts,
    bool? loadingAccounts,
    String? accountsError,
    bool clearAccountsError = false,
    int? selectedAccountId,
  }) {
    return LedgerLoaded(
      transactions: transactions ?? this.transactions,
      openingBalance: openingBalance ?? this.openingBalance,
      isAccountsPickerOpen: isAccountsPickerOpen ?? this.isAccountsPickerOpen,
      accounts: accounts ?? this.accounts,
      loadingAccounts: loadingAccounts ?? this.loadingAccounts,
      accountsError: clearAccountsError ? null : (accountsError ?? this.accountsError),
      selectedAccountId: selectedAccountId ?? this.selectedAccountId,
    );
  }

  @override
  List<Object?> get props => [
    transactions,
    openingBalance,
    isAccountsPickerOpen,
    accounts,
    loadingAccounts,
    accountsError,
    selectedAccountId,
  ];
}

class LedgerError extends LedgerState {
  final String message;

  const LedgerError(
      this.message, {
        super.isAccountsPickerOpen = false,
        super.accounts = const [],
        super.loadingAccounts = false,
        super.accountsError,
        super.selectedAccountId,
      });

  LedgerError copyWith({
    String? message,
    bool? isAccountsPickerOpen,
    List<AccountModel>? accounts,
    bool? loadingAccounts,
    String? accountsError,
    bool clearAccountsError = false,
    int? selectedAccountId,
  }) {
    return LedgerError(
      message ?? this.message,
      isAccountsPickerOpen: isAccountsPickerOpen ?? this.isAccountsPickerOpen,
      accounts: accounts ?? this.accounts,
      loadingAccounts: loadingAccounts ?? this.loadingAccounts,
      accountsError: clearAccountsError ? null : (accountsError ?? this.accountsError),
      selectedAccountId: selectedAccountId ?? this.selectedAccountId,
    );
  }

  @override
  List<Object?> get props => [
    message,
    isAccountsPickerOpen,
    accounts,
    loadingAccounts,
    accountsError,
    selectedAccountId,
  ];
}