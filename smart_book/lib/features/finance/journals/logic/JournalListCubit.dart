import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/packages.dart';
import '../../../system_config/data/repositories/SystemConfigurationRepository.dart';
import '../models/JournalModel.dart';
import '../repositories/JournalRepository.dart';
import 'JournalListState.dart';

class JournalListCubit extends Cubit<JournalListState> {
  final JournalRepository _repository = sl<JournalRepository>();

  String? _activityName;
  String? _selectedModule;
  bool _filterByModuleEnabled = true;
  String _lastQuery = '';
  List<JournalModel> _allJournals = [];

  String? get activityName => _activityName;
  String? get selectedModule => _selectedModule;
  bool get isShowingAllModules => !_filterByModuleEnabled;

  JournalListCubit({
    String? initialActivity,
    String? initialModule,
  })  : _activityName = _normalize(initialActivity),
        _selectedModule = _normalize(initialModule),
        super(JournalListInitial());

  Future<void> initialize() async {
    if (isClosed) return;
    try {
      final configRepo = sl<SystemConfigurationRepository>();
      final settings = await configRepo.loadConfiguration();
      final activeModule = settings.activeBusinessModule.name.trim();

      if (activeModule.isNotEmpty) {
        _activityName = activeModule;
        _selectedModule ??= activeModule;
      }
    } catch (_) {
      // المتابعة بالقيم الابتدائية في حال فشل قراءة الإعدادات
    }

    if (isClosed) return;
    await fetchJournals(
      showLoading: true,
      currentActivityName: _activityName,
      businessModule: _selectedModule,
    );
  }

  Future<void> fetchJournals({
    bool showLoading = true,
    String? currentActivityName,
    String? businessModule,
    bool clearModuleFilter = false,
  }) async {
    if (isClosed) return;

    if (currentActivityName != null && currentActivityName.trim().isNotEmpty) {
      _activityName = currentActivityName.trim();
    }

    if (clearModuleFilter) {
      _filterByModuleEnabled = false;
      _selectedModule = null;
    } else if (businessModule != null) {
      final trimmed = businessModule.trim();
      _selectedModule = trimmed.isEmpty ? null : trimmed;
      _filterByModuleEnabled = _selectedModule != null;
    }

    if (showLoading) {
      emit(JournalListLoading());
    }

    try {
      final journals = await _repository.getAllJournals();
      if (isClosed) return;

      _allJournals = List.from(journals)
        ..sort((a, b) => b.entryId.compareTo(a.entryId));

      _applyFilters();
    } catch (e) {
      if (isClosed) return;
      emit(JournalListFailure(e.toString()));
    }
  }

  void updateActivity(String? newActivityName) {
    if (isClosed) return;
    final trimmed = newActivityName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      _activityName = trimmed;
      _selectedModule = trimmed;
      _filterByModuleEnabled = true;
    }
    fetchJournals(
      showLoading: true,
      currentActivityName: _activityName,
      businessModule: _selectedModule,
      clearModuleFilter: !_filterByModuleEnabled,
    );
  }

  void searchJournals(String query) {
    if (isClosed) return;
    if (_allJournals.isEmpty && state is! JournalListLoaded) return;

    _lastQuery = query;
    _applyFilters();
  }

  void filterByModule(String? module) {
    if (isClosed) return;
    final trimmed = module?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _filterByModuleEnabled = false;
      _selectedModule = null;
    } else {
      _filterByModuleEnabled = true;
      _selectedModule = trimmed;
    }

    if (_allJournals.isEmpty && state is! JournalListLoaded) return;
    _applyFilters();
  }

  void _applyFilters() {
    if (isClosed) return;

    final String? normalizedModule = _filterByModuleEnabled
        ? _normalize(_selectedModule ?? _activityName)
        : null;
    final String trimmedQuery = _lastQuery.trim().toLowerCase();

    final filteredList = _allJournals.where((journal) {
      if (normalizedModule != null) {
        final String cleanTag = _normalize(journal.cleanModuleTag) ?? '';
        final String rawModule = _normalize(journal.businessModule) ?? '';

        final bool matchesModule =
            cleanTag == normalizedModule || rawModule == normalizedModule;

        if (!matchesModule) return false;
      }

      if (trimmedQuery.isEmpty) return true;

      return journal.description.toLowerCase().contains(trimmedQuery) ||
          journal.entryId.toString().contains(trimmedQuery) ||
          (journal.referenceNo?.toLowerCase().contains(trimmedQuery) ?? false);
    }).toList();

    emit(JournalListLoaded(filteredList));
  }

  static String? _normalize(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed.toLowerCase();
  }

  Future<void> deleteJournal(int entryId) async {
    if (isClosed) return;

    try {
      await _repository.deleteJournal(entryId);
      if (isClosed) return;
      await fetchJournals(
        showLoading: false,
        currentActivityName: _activityName,
        businessModule: _selectedModule,
        clearModuleFilter: !_filterByModuleEnabled,
      );
    } catch (e) {
      if (isClosed) return;
      emit(JournalListFailure(e.toString()));
    }
  }
}