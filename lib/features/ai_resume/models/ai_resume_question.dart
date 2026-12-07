class AiResumeQuestion {
  final String id;
  final String text;
  final int questionNumber;
  final int totalQuestions;
  final String? category;
  final String? contextNote;

  const AiResumeQuestion({
    required this.id,
    required this.text,
    required this.questionNumber,
    required this.totalQuestions,
    this.category,
    this.contextNote,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'questionNumber': questionNumber,
        'totalQuestions': totalQuestions,
        if (category != null) 'category': category,
        if (contextNote != null) 'contextNote': contextNote,
      };

  factory AiResumeQuestion.fromJson(Map<String, dynamic> json) {
    return AiResumeQuestion(
      id: json['id']?.toString() ??
          json['_id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['question']?.toString() ??
          json['text']?.toString() ??
          json['message']?.toString() ??
          '',
      questionNumber: (json['currentQuestion'] as num?)?.toInt() ??
          (json['questionNumber'] as num?)?.toInt() ??
          (json['index'] as num?)?.toInt() ??
          1,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ??
          (json['total'] as num?)?.toInt() ??
          7,
      category: json['category']?.toString(),
      contextNote: json['context']?.toString() ?? json['note']?.toString(),
    );
  }
}
