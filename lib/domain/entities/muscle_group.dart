import 'package:equatable/equatable.dart';

/// Represents a muscle group with hierarchical structure and training state
class MuscleGroup extends Equatable {
  final String id;
  final String? parentId; // null for top-level groups
  final String name;
  final String description;
  final String displayRegionId; // for mapping to body avatar regions
  final double acuteLoad; // 7-day rolling load
  final double chronicLoad; // 28-day rolling load
  final DateTime? lastTrainedAt;
  final int readiness; // 0-100 score
  final int manualSoreness; // 0-3 user-reported soreness
  final double capA; // acute load capacity
  final double capC; // chronic load capacity
  final int recoveryHours; // hours needed for full recovery
  final MuscleGroupCategory category;

  const MuscleGroup({
    required this.id,
    this.parentId,
    required this.name,
    required this.description,
    required this.displayRegionId,
    this.acuteLoad = 0.0,
    this.chronicLoad = 0.0,
    this.lastTrainedAt,
    this.readiness = 85,
    this.manualSoreness = 0,
    this.capA = 6.0,
    this.capC = 10.0,
    this.recoveryHours = 48,
    required this.category,
  });

  /// Returns the readiness color based on score
  MuscleReadinessColor get readinessColor {
    if (readiness >= 61) return MuscleReadinessColor.green;
    if (readiness >= 36) return MuscleReadinessColor.yellow;
    return MuscleReadinessColor.red;
  }

  /// Returns true if this muscle group is ready for training
  bool get isReadyForTraining => readiness >= 61;

  /// Returns true if this muscle group was trained recently (within 24 hours)
  bool get wasTrainedRecently {
    if (lastTrainedAt == null) return false;
    return DateTime.now().difference(lastTrainedAt!).inHours < 24;
  }

  /// Returns the readiness as a percentage (0.0 to 1.0)
  double get readinessPercentage => readiness / 100.0;

  MuscleGroup copyWith({
    String? id,
    String? parentId,
    String? name,
    String? description,
    String? displayRegionId,
    double? acuteLoad,
    double? chronicLoad,
    DateTime? lastTrainedAt,
    int? readiness,
    int? manualSoreness,
    double? capA,
    double? capC,
    int? recoveryHours,
    MuscleGroupCategory? category,
  }) {
    return MuscleGroup(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      description: description ?? this.description,
      displayRegionId: displayRegionId ?? this.displayRegionId,
      acuteLoad: acuteLoad ?? this.acuteLoad,
      chronicLoad: chronicLoad ?? this.chronicLoad,
      lastTrainedAt: lastTrainedAt ?? this.lastTrainedAt,
      readiness: readiness ?? this.readiness,
      manualSoreness: manualSoreness ?? this.manualSoreness,
      capA: capA ?? this.capA,
      capC: capC ?? this.capC,
      recoveryHours: recoveryHours ?? this.recoveryHours,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentId': parentId,
      'name': name,
      'description': description,
      'displayRegionId': displayRegionId,
      'acuteLoad': acuteLoad,
      'chronicLoad': chronicLoad,
      'lastTrainedAt': lastTrainedAt?.toIso8601String(),
      'readiness': readiness,
      'manualSoreness': manualSoreness,
      'capA': capA,
      'capC': capC,
      'recoveryHours': recoveryHours,
      'category': category.index,
    };
  }

  factory MuscleGroup.fromJson(Map<String, dynamic> json) {
    return MuscleGroup(
      id: json['id'],
      parentId: json['parentId'],
      name: json['name'],
      description: json['description'] ?? '',
      displayRegionId: json['displayRegionId'],
      acuteLoad: json['acuteLoad']?.toDouble() ?? 0.0,
      chronicLoad: json['chronicLoad']?.toDouble() ?? 0.0,
      lastTrainedAt: json['lastTrainedAt'] != null
          ? DateTime.parse(json['lastTrainedAt'])
          : null,
      readiness: json['readiness'] ?? 85,
      manualSoreness: json['manualSoreness'] ?? 0,
      capA: json['capA']?.toDouble() ?? 6.0,
      capC: json['capC']?.toDouble() ?? 10.0,
      recoveryHours: json['recoveryHours'] ?? 48,
      category: MuscleGroupCategory.values[json['category'] ?? 0],
    );
  }

  @override
  List<Object?> get props => [
        id,
        parentId,
        name,
        description,
        displayRegionId,
        acuteLoad,
        chronicLoad,
        lastTrainedAt,
        readiness,
        manualSoreness,
        capA,
        capC,
        recoveryHours,
        category,
      ];
}

/// Main muscle group categories
enum MuscleGroupCategory {
  upperBody,
  core,
  lowerBody,
}

/// Readiness color states for visual representation
enum MuscleReadinessColor {
  red, // Fatigued, recently trained
  yellow, // Recovering
  green, // Ready to train
}

/// Extension for getting display names in German
extension MuscleGroupCategoryExtension on MuscleGroupCategory {
  String get displayName {
    switch (this) {
      case MuscleGroupCategory.upperBody:
        return 'Oberkörper';
      case MuscleGroupCategory.core:
        return 'Rumpf';
      case MuscleGroupCategory.lowerBody:
        return 'Unterkörper';
    }
  }
}

extension MuscleReadinessColorExtension on MuscleReadinessColor {
  String get displayName {
    switch (this) {
      case MuscleReadinessColor.red:
        return 'Ermüdet';
      case MuscleReadinessColor.yellow:
        return 'Erholung';
      case MuscleReadinessColor.green:
        return 'Bereit';
    }
  }
}
