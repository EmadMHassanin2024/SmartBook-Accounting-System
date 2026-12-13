import 'JournalDetailModel.dart';

class JournalModel {
  final int entryId;
  final String? referenceNo;
  final String description;
  final String? businessModule;
  final String entryDate;
  final double totalDebit;
  final double totalCredit;
  final List<JournalDetailModel> details;

  const JournalModel({
    required this.entryId,
    this.referenceNo,
    required this.description,
    this.businessModule,
    required this.entryDate,
    required this.totalDebit,
    required this.totalCredit,
    required this.details,
  });

  bool get isSalesEntry => description.contains('مبيعات');

  String get cleanModuleTag {
    final value = businessModule?.trim() ?? '';
    if (value.isEmpty || value.toLowerCase() == 'null') return '';
    return value;
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }

  factory JournalModel.fromJson(Map<String, dynamic> json) {
    return JournalModel(
      entryId: json['entryId'] ?? 0,
      referenceNo: _parseNullableString(json['referenceNo']),
      description: json['description'] ?? 'بدون بيان',
      businessModule: _parseNullableString(json['businessModule']),
      entryDate: json['entryDate'] ?? '',
      totalDebit: (json['totalDebit'] as num?)?.toDouble() ?? 0.0,
      totalCredit: (json['totalCredit'] as num?)?.toDouble() ?? 0.0,
      details: (json['details'] as List<dynamic>?)
          ?.map(
            (item) =>
            JournalDetailModel.fromJson(item as Map<String, dynamic>),
      )
          .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    final String moduleTag = cleanModuleTag;
    final String? ref = _parseNullableString(referenceNo);

    return {
      if (entryId > 0) 'entryId': entryId,
      if (ref != null) 'referenceNo': ref,
      'description': description,
      if (moduleTag.isNotEmpty) 'businessModule': moduleTag,
      'entryDate': entryDate,
      'totalDebit': totalDebit,
      'totalCredit': totalCredit,
      'details': details.map((d) => d.toJson()).toList(),
    };
  }

  JournalModel copyWith({
    int? entryId,
    String? referenceNo,
    String? description,
    String? businessModule,
    String? entryDate,
    double? totalDebit,
    double? totalCredit,
    List<JournalDetailModel>? details,
  }) {
    return JournalModel(
      entryId: entryId ?? this.entryId,
      referenceNo: referenceNo ?? this.referenceNo,
      description: description ?? this.description,
      businessModule: businessModule ?? this.businessModule,
      entryDate: entryDate ?? this.entryDate,
      totalDebit: totalDebit ?? this.totalDebit,
      totalCredit: totalCredit ?? this.totalCredit,
      details: details ?? this.details,
    );
  }
}