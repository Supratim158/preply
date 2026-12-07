class AtsComparison {
  final int originalScore;
  final int optimizedScore;
  final Map<String, dynamic>? originalBreakdown;
  final Map<String, dynamic>? optimizedBreakdown;
  final List<String> improvements;

  const AtsComparison({
    required this.originalScore,
    required this.optimizedScore,
    this.originalBreakdown,
    this.optimizedBreakdown,
    this.improvements = const [],
  });

  int get difference => optimizedScore - originalScore;
  bool get hasImproved => difference > 0;

  Map<String, dynamic> toJson() => {
        'originalScore': originalScore,
        'optimizedScore': optimizedScore,
        if (originalBreakdown != null) 'originalBreakdown': originalBreakdown,
        if (optimizedBreakdown != null) 'optimizedBreakdown': optimizedBreakdown,
        'improvements': improvements,
      };

  factory AtsComparison.fromJson(Map<String, dynamic> json) {
    final orig = (json['originalScore'] as num?)?.toInt() ??
        (json['previousScore'] as num?)?.toInt() ??
        (json['atsScore'] as num?)?.toInt() ??
        0;

    final opt = (json['optimizedScore'] as num?)?.toInt() ??
        (json['newScore'] as num?)?.toInt() ??
        (json['score'] as num?)?.toInt() ??
        orig;

    final imps = (json['improvements'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        (json['changes'] as List?)?.map((e) => e.toString()).toList() ??
        const <String>[];

    return AtsComparison(
      originalScore: orig,
      optimizedScore: opt,
      originalBreakdown: json['originalBreakdown'] is Map
          ? Map<String, dynamic>.from(json['originalBreakdown'] as Map)
          : null,
      optimizedBreakdown: json['optimizedBreakdown'] is Map
          ? Map<String, dynamic>.from(json['optimizedBreakdown'] as Map)
          : (json['scoreBreakdown'] is Map
              ? Map<String, dynamic>.from(json['scoreBreakdown'] as Map)
              : null),
      improvements: imps,
    );
  }
}
