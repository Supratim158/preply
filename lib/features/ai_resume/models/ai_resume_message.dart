class AiResumeMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime time;
  final bool isQuestion;
  final int? questionNumber;

  const AiResumeMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.time,
    this.isQuestion = false,
    this.questionNumber,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'time': time.toIso8601String(),
        'isQuestion': isQuestion,
        if (questionNumber != null) 'questionNumber': questionNumber,
      };

  factory AiResumeMessage.fromJson(Map<String, dynamic> json) {
    return AiResumeMessage(
      id: json['id']?.toString() ??
          json['_id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['text']?.toString() ??
          json['content']?.toString() ??
          json['message']?.toString() ??
          '',
      isUser: json['isUser'] == true ||
          json['role'] == 'user' ||
          json['sender'] == 'user',
      time: json['time'] != null
          ? DateTime.tryParse(json['time'].toString())?.toLocal() ??
              DateTime.now()
          : (json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString())?.toLocal() ??
                  DateTime.now()
              : DateTime.now()),
      isQuestion: json['isQuestion'] == true || json['type'] == 'question',
      questionNumber: (json['questionNumber'] as num?)?.toInt() ??
          (json['questionIndex'] as num?)?.toInt(),
    );
  }
}
