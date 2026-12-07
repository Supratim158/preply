class InterviewResult {
  final int overallScore; // 0-100
  final int technical; // each skill is 0-100 (%)
  final int communication;
  final int problemSolving;
  final int behavioral;
  final int confidence; // used only in the radar graph
  final String summary;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> suggestions;

  const InterviewResult({
    required this.overallScore,
    required this.technical,
    required this.communication,
    required this.problemSolving,
    required this.behavioral,
    required this.confidence,
    required this.summary,
    required this.strengths,
    required this.weaknesses,
    required this.suggestions,
  });

  factory InterviewResult.fromJson(Map<String, dynamic> raw) {
    Map<String, dynamic> j = raw;
    if (raw['data'] is Map<String, dynamic>) {
      j = raw['data'] as Map<String, dynamic>;
    }
    if (j['finalReport'] is Map<String, dynamic>) {
      j = j['finalReport'] as Map<String, dynamic>;
    }

    final skills = (j['skillWisePerformance'] is Map<String, dynamic>)
        ? j['skillWisePerformance'] as Map<String, dynamic>
        : (j['categories'] is Map<String, dynamic>
            ? (j['categories'] as Map<String, dynamic>).map((k, v) =>
                MapEntry(k, v is Map ? (v['score'] ?? 0) : v))
            : j);

    int n(dynamic val) => (val as num?)?.round() ?? 0;
    List<String> l(String k) =>
        (j[k] as List?)?.map((e) => e.toString()).toList() ?? [];

    return InterviewResult(
      overallScore: n(j['overallScore'] ?? j['overall_score']),
      technical: n(skills['technical']),
      communication: n(skills['communication']),
      problemSolving: n(skills['problemSolving'] ?? skills['problem_solving']),
      behavioral: n(skills['behavioral']),
      confidence: n(skills['confidence']),
      summary: (j['summary'] as String?) ?? '',
      strengths: l('strengths'),
      weaknesses: l('weaknesses'),
      suggestions: l('suggestions'),
    );
  }

  /// Placeholder data so you can preview the page before the backend is ready.
  factory InterviewResult.sample() => const InterviewResult(
        overallScore: 81,
        technical: 85,
        communication: 80,
        problemSolving: 80,
        behavioral: 75,
        confidence: 83,
        summary:
            'You answered with good structure and a confident tone. Your technical '
            'knowledge was solid, and most answers were clear and relevant. A few '
            'answers lacked concrete examples, and behavioral responses could be '
            'more detailed.',
        strengths: [
          'Strong technical fundamentals',
          'Clear and well-paced communication',
          'Stayed confident throughout the interview',
        ],
        weaknesses: [
          'Behavioral answers lacked specific examples',
          'Some answers were longer than needed',
        ],
        suggestions: [
          'Use the STAR method for behavioral questions',
          'Add measurable results to your examples',
          'Practice keeping answers under 90 seconds',
        ],
      );
}