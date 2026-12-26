import 'package:get_it/get_it.dart';

import '../../features/finance/adjustments/logic/adjustment_cubit.dart';
import '../../features/finance/income_statement/data/repositories/income_statement_repository.dart';
import '../../features/finance/journals/logic/JournalListCubit.dart';
import '../../features/finance/journals/repositories/JournalRepository.dart';
import '../../features/finance/ledger/logic/ledger_cubit.dart';
import '../../features/finance/repositories/FinancialReportsRepository.dart';
import '../../features/inventory/logic/InventoryCubit.dart';
import '../../features/inventory/logic/add_product_cubit.dart';
import '../../features/pos/data/Repository/PosRepository.dart';
import '../../features/system_config/data/repositories/SystemConfigurationRepository.dart';
import '../../features/system_config/data/repositories/system_configuration_repository.dart';
import '../../features/system_config/logic/system_configuration_cubit.dart';
import '../../services/InventoryRepository.dart';
import '../repositories/token_repository.dart';

/// Service Locator
final GetIt sl = GetIt.instance;

Future<void> setupLocator() async {
  // ------------------------------------------------------------
  // Repositories
  // ------------------------------------------------------------
  if (!sl.isRegistered<TokenRepository>()) {
    sl.registerLazySingleton<TokenRepository>(() => TokenRepository());
  }

  if (!sl.isRegistered<JournalRepository>()) {
    sl.registerLazySingleton<JournalRepository>(() => JournalRepository());
  }

  if (!sl.isRegistered<FinancialReportsRepository>()) {
    sl.registerLazySingleton<FinancialReportsRepository>(
          () => FinancialReportsRepository(),
    );
  }

  if (!sl.isRegistered<IncomeStatementRepository>()) {
    sl.registerLazySingleton<IncomeStatementRepository>(
          () => IncomeStatementRepository(),
    );
  }

  if (!sl.isRegistered<InventoryRepository>()) {
    sl.registerLazySingleton<InventoryRepository>(() => InventoryRepository());
  }

  if (!sl.isRegistered<PosRepository>()) {
    sl.registerLazySingleton<PosRepository>(() => PosRepository());
  }

  if (!sl.isRegistered<SystemConfigurationRepository>()) {
    sl.registerLazySingleton<SystemConfigurationRepository>(
          () => SystemConfigurationRepositoryImpl(),
    );
  }

  // ------------------------------------------------------------
  // Cubits
  // ------------------------------------------------------------
  if (!sl.isRegistered<InventoryCubit>()) {
    sl.registerLazySingleton<InventoryCubit>(() => InventoryCubit());
  }

  if (!sl.isRegistered<AddProductCubit>()) {
    sl.registerFactory<AddProductCubit>(
          () => AddProductCubit(productRepository: sl<InventoryRepository>()),
    );
  }

  if (!sl.isRegistered<AdjustmentCubit>()) {
    sl.registerFactory<AdjustmentCubit>(
          () => AdjustmentCubit(sl<FinancialReportsRepository>()),
    );
  }

  if (!sl.isRegistered<SystemConfigurationCubit>()) {
    sl.registerFactory<SystemConfigurationCubit>(
          () => SystemConfigurationCubit(sl<SystemConfigurationRepository>()),
    );
  }

  if (!sl.isRegistered<JournalListCubit>()) {
    sl.registerFactory<JournalListCubit>(
          () => JournalListCubit(),
    );
  }

  if (!sl.isRegistered<LedgerCubit>()) {
    sl.registerFactory<LedgerCubit>(
          () => LedgerCubit(repository: sl<FinancialReportsRepository>()),
    );
  }
}