import 'package:flexgpa/domain/models/grade_tier.dart';

/// Complete university grading scale definition (5 built-in presets or user custom scale).
class GradingScale {
  const GradingScale({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.subtitle,
    required this.displayUniversityName,
    required this.tiers,
    required this.defaultProcessWeight,
    required this.roundToHalf,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String shortLabel;
  final String subtitle;
  final String displayUniversityName;
  final List<GradeTier> tiers;
  final double defaultProcessWeight;
  final bool roundToHalf;
  final bool isCustom;

  double get defaultFinalWeight =>
      double.parse((1.0 - defaultProcessWeight).toStringAsFixed(4));

  List<GradeTier> get passingTiers =>
      tiers.where((GradeTier t) => t.isPassing).toList(growable: false);

  List<GradeTier> get sortedDescendingTiers {
    final List<GradeTier> copy = List<GradeTier>.of(tiers);
    copy.sort(
      (GradeTier a, GradeTier b) => b.minScore10.compareTo(a.minScore10),
    );
    return copy;
  }

  GradeTier get highestTier => sortedDescendingTiers.first;

  GradeTier get lowestPassingTier {
    final List<GradeTier> passing = sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .toList(growable: false);
    return passing.isNotEmpty ? passing.last : sortedDescendingTiers.last;
  }

  GradeTier? findByLetter(String letter) {
    final String normalized = letter.trim().toUpperCase();
    for (final GradeTier tier in tiers) {
      if (tier.letter.trim().toUpperCase() == normalized) {
        return tier;
      }
    }
    return null;
  }

  GradingScale copyWith({
    String? id,
    String? name,
    String? shortLabel,
    String? subtitle,
    String? displayUniversityName,
    List<GradeTier>? tiers,
    double? defaultProcessWeight,
    bool? roundToHalf,
    bool? isCustom,
  }) {
    return GradingScale(
      id: id ?? this.id,
      name: name ?? this.name,
      shortLabel: shortLabel ?? this.shortLabel,
      subtitle: subtitle ?? this.subtitle,
      displayUniversityName:
          displayUniversityName ?? this.displayUniversityName,
      tiers: tiers ?? this.tiers,
      defaultProcessWeight: defaultProcessWeight ?? this.defaultProcessWeight,
      roundToHalf: roundToHalf ?? this.roundToHalf,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradingScale &&
        other.id == id &&
        other.name == name &&
        other.shortLabel == shortLabel &&
        other.subtitle == subtitle &&
        other.displayUniversityName == displayUniversityName &&
        other.defaultProcessWeight == defaultProcessWeight &&
        other.roundToHalf == roundToHalf &&
        other.isCustom == isCustom &&
        _listEquals(other.tiers, tiers);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shortLabel,
    subtitle,
    displayUniversityName,
    defaultProcessWeight,
    roundToHalf,
    isCustom,
    Object.hashAll(tiers),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
