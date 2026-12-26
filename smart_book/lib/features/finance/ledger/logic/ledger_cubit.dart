import 'package:intl/intl.dart';
import 'package:smart_book/features/finance/ledger/ledger_exports.dart';

class LedgerCubit extends Cubit<LedgerState> {
  final FinancialReportsRepository repository;
  final SystemConfigurationRepository _configRepository;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  String? _activityName;
  String? _selectedModule;
  bool _filterByModuleEnabled = true;

  List<AccountModel> _allAccounts = const [];
  List<AccountModel> accounts = const [];
  bool loadingAccounts = false;
  String? accountsError;
  int? selectedAccountId;
  bool isAccountsPickerOpen = false;
  DateTimeRange? dateRange;

  String? get activeModuleName => _activityName;
  String? get selectedModule => _selectedModule;
  bool get isShowingAllModules => !_filterByModuleEnabled;

  LedgerCubit({
    FinancialReportsRepository? repository,
    SystemConfigurationRepository? configRepository,
    String? initialModule,
  })  : repository = repository ?? sl<FinancialReportsRepository>(),
        _configRepository =
            configRepository ?? sl<SystemConfigurationRepository>(),
        _selectedModule = _normalize(initialModule),
        super(const LedgerInitial());

  AccountModel? get currentAccount {
    final activeId = selectedAccountId;
    if (activeId == null) return null;

    for (final account in accounts) {
      if (account.accountId == activeId) return account;
    }
    return null;
  }

  LedgerState _buildState({
    required LedgerState base,
    bool? isOpen,
    String? errorMessage,
  }) {
    final pickerOpen = isOpen ?? isAccountsPickerOpen;

    if (base is LedgerLoaded) {
      return LedgerLoaded(
        transactions: base.transactions,
        openingBalance: base.openingBalance,
        isAccountsPickerOpen: pickerOpen,
        accounts: accounts,
        loadingAccounts: loadingAccounts,
        accountsError: accountsError,
        selectedAccountId: selectedAccountId,
      );
    }
    if (base is LedgerLoading) {
      return LedgerLoading(
        isAccountsPickerOpen: pickerOpen,
        accounts: accounts,
        loadingAccounts: loadingAccounts,
        accountsError: accountsError,
        selectedAccountId: selectedAccountId,
      );
    }
    if (base is LedgerError) {
      return LedgerError(
        errorMessage ?? base.message,
        isAccountsPickerOpen: pickerOpen,
        accounts: accounts,
        loadingAccounts: loadingAccounts,
        accountsError: accountsError,
        selectedAccountId: selectedAccountId,
      );
    }
    return LedgerInitial(
      isAccountsPickerOpen: pickerOpen,
      accounts: accounts,
      loadingAccounts: loadingAccounts,
      accountsError: accountsError,
      selectedAccountId: selectedAccountId,
    );
  }

  Future<void> initialize({required int accountId}) async {
    if (isClosed) return;

    try {
      final settings = await _configRepository.loadConfiguration();
      final active = _normalize(settings.activeBusinessModule.name);
      if (active != null) {
        _activityName = active;
        _selectedModule ??= active;
      }
    } catch (_) {
      // المتابعة بالقيم الابتدائية عند تعذر قراءة الإعدادات
    }

    if (isClosed) return;
    await initLedger(accountId: accountId);
  }

  Future<void> initLedger({required int accountId}) async {
    if (isClosed) return;

    final hasSpecificAccount = accountId > 0;
    selectedAccountId = hasSpecificAccount ? accountId : null;
    isAccountsPickerOpen = !hasSpecificAccount;

    emit(_buildState(base: state, isOpen: isAccountsPickerOpen));

    await fetchAccounts();
    if (isClosed) return;

    final activeId = selectedAccountId;
    if (activeId != null && activeId > 0) {
      await fetchLedgerForSelectedAccount();
    }
  }

  void selectAccount(int accountId) {
    if (accountId <= 0 || isClosed) return;

    selectedAccountId = accountId;
    isAccountsPickerOpen = false;
    emit(_buildState(base: state, isOpen: false));

    fetchLedgerForSelectedAccount();
  }

  void toggleAccountsPicker() {
    if (isClosed) return;

    final next = !isAccountsPickerOpen;
    isAccountsPickerOpen = next;
    emit(_buildState(base: state, isOpen: next));

    if (next && _allAccounts.isEmpty) {
      fetchAccounts();
    } else if (!next && selectedAccountId != null && selectedAccountId! > 0) {
      fetchLedgerForSelectedAccount();
    }
  }

  void filterByModule(String? module) {
    if (isClosed) return;

    final normalized = _normalize(module);
    if (normalized == null) {
      _filterByModuleEnabled = false;
      _selectedModule = null;
    } else {
      _filterByModuleEnabled = true;
      _selectedModule = normalized;
    }
    _applyAccountFilters();
  }

  void updateActivity(String? newActivityName) {
    if (isClosed) return;

    final normalized = _normalize(newActivityName);
    if (normalized != null) {
      _activityName = normalized;
      _selectedModule = normalized;
      _filterByModuleEnabled = true;
    }
    fetchAccounts();
  }

  Future<void> fetchAccounts() async {
    if (isClosed) return;

    loadingAccounts = true;
    accountsError = null;
    emit(_buildState(base: state));

    try {
      final moduleFilter = _filterByModuleEnabled
          ? (_selectedModule ?? _activityName)
          : null;
      final loaded = await repository.getAccounts(businessModule: moduleFilter);
      if (isClosed) return;

      _allAccounts = List<AccountModel>.from(loaded);
      loadingAccounts = false;
      accountsError = null;
      _applyAccountFilters();
    } catch (e) {
      if (isClosed) return;

      loadingAccounts = false;
      accountsError = e.toString();
      emit(
        LedgerError(
          accountsError!,
          isAccountsPickerOpen: isAccountsPickerOpen,
          accounts: accounts,
          loadingAccounts: loadingAccounts,
          accountsError: accountsError,
          selectedAccountId: selectedAccountId,
        ),
      );
    }
  }

  void _applyAccountFilters() {
    if (isClosed) return;
    // يُبقي القائمة كما هي لحين إضافة حقل نشاط صريح في AccountModel؛
    // وعند توفره يمكنك تصفية _allAccounts حسب _selectedModule ?? _activityName.
    accounts = List<AccountModel>.from(_allAccounts);
    emit(_buildState(base: state));
  }

  void updateDateRange(DateTimeRange? range) {
    if (isClosed) return;
    dateRange = range;
    fetchLedgerForSelectedAccount();
  }

  void clearDateRange() {
    if (isClosed) return;
    dateRange = null;
    fetchLedgerForSelectedAccount();
  }

  Future<void> fetchLedgerForSelectedAccount() async {
    if (isClosed) return;

    final accountId = selectedAccountId;
    if (accountId == null || accountId <= 0) return;

    final range = dateRange;
    await getLedger(
      accountId,
      from: range != null ? _dateFormat.format(range.start) : null,
      to: range != null ? _dateFormat.format(range.end) : null,
      businessModule: _filterByModuleEnabled
          ? (_selectedModule ?? _activityName)
          : null,
    );
  }

  Future<void> getLedger(
      int accountId, {
        String? from,
        String? to,
        String? businessModule,
      }) async {
    if (isClosed) return;

    emit(
      LedgerLoading(
        isAccountsPickerOpen: isAccountsPickerOpen,
        accounts: accounts,
        loadingAccounts: loadingAccounts,
        accountsError: accountsError,
        selectedAccountId: selectedAccountId,
      ),
    );

    try {
      final transactions = await repository.getAccountLedger(
        accountId,
        fromDate: from,
        toDate: to,
        businessModule: businessModule,
      );

      if (isClosed) return;

      final double openingBalance = transactions.isNotEmpty
          ? transactions.first.runningBalance -
          transactions.first.debit +
          transactions.first.credit
          : 0.0;

      emit(
        LedgerLoaded(
          transactions: transactions,
          openingBalance: openingBalance,
          isAccountsPickerOpen: isAccountsPickerOpen,
          accounts: accounts,
          loadingAccounts: loadingAccounts,
          accountsError: accountsError,
          selectedAccountId: selectedAccountId,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        LedgerError(
          e.toString(),
          isAccountsPickerOpen: isAccountsPickerOpen,
          accounts: accounts,
          loadingAccounts: loadingAccounts,
          accountsError: accountsError,
          selectedAccountId: selectedAccountId,
        ),
      );
    }
  }

  static String? _normalize(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed.toLowerCase();
  }
}