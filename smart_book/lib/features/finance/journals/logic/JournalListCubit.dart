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
  String _lastQuery = '';
  List<JournalModel> _allJournals = [];

  String? get activityName => _activityName;



  JournalListCubit({
    String? initialActivity,
    String? initialModule,
  })  : _activityName = initialActivity,
        _selectedModule = initialModule,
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

      if (isClosed) return;
      await fetchJournals(
        showLoading: true,
        currentActivityName: _activityName,
        businessModule: _selectedModule,
      );
    } catch (_) {
      if (isClosed) return;
      await fetchJournals(
        showLoading: true,
        currentActivityName: _activityName,
        businessModule: _selectedModule,
      );
    }
  }

  Future<void> fetchJournals({
    bool showLoading = true,
    String? currentActivityName,
    String? businessModule,
  }) async {
    if (isClosed) return;

    if (currentActivityName != null && currentActivityName.trim().isNotEmpty) {
      _activityName = currentActivityName.trim();
    }
    if (businessModule != null && businessModule.trim().isNotEmpty) {
      _selectedModule = businessModule.trim();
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
    if (newActivityName != null && newActivityName.trim().isNotEmpty) {
      _activityName = newActivityName.trim();
      _selectedModule = newActivityName.trim();
    }
    fetchJournals(
      showLoading: true,
      currentActivityName: _activityName,
      businessModule: _selectedModule,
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
    _selectedModule = module;
    if (_allJournals.isEmpty && state is! JournalListLoaded) return;

    _applyFilters();
  }

  void _applyFilters() {
    if (isClosed) return;

    final String? normalizedModule = _normalize(_selectedModule ?? _activityName);
    final String trimmedQuery = _lastQuery.trim().toLowerCase();

    final filteredList = _allJournals.where((journal) {
      final String entryModule = journal.cleanModuleTag.toLowerCase();

      if (normalizedModule != null && entryModule != normalizedModule) {
        return false;
      }

      if (trimmedQuery.isEmpty) return true;

      return journal.description.toLowerCase().contains(trimmedQuery) ||
          journal.entryId.toString().contains(trimmedQuery) ||
          (journal.referenceNo?.toLowerCase().contains(trimmedQuery) ?? false);
    }).toList();

    emit(JournalListLoaded(filteredList));
  }

  String? _normalize(String? value) {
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
      );
    } catch (e) {
      if (isClosed) return;
      emit(JournalListFailure(e.toString()));
    }
  }
}