class Poll {
  Poll({
    required this.id,
    required this.title,
    required this.description,
    this.imageName,
    required this.createdAt,
    this.choices = const [],
  });

  final int id;
  final String title;
  final String description;
  final String? imageName;
  final DateTime createdAt;
  final List<Choice> choices;

  Poll.fromJson(Map<String, dynamic> json)
      : this(
          id: json['id'] as int,
          title: json['title'] as String,
          description: json['description'] as String,
          imageName: json['imageName'] as String?,
          createdAt: DateTime.parse(json['createdAt'] as String),
          choices: (json['choices'] as List<dynamic>? ?? [])
              .map((e) => Choice.fromJson(e as Map<String, dynamic>))
              .toList(),
        );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageName': imageName,
      'createdAt': createdAt.toIso8601String(),
      'choices': choices.map((e) => e.toJson()).toList(),
    };
  }
}

class Choice {
  Choice({
    required this.id,
    required this.label,
    required this.voteCount,
  });

  final int id;
  final String label;
  final int voteCount;

  Choice.fromJson(Map<String, dynamic> json)
      : this(
          id: json['id'] as int,
          label: json['label'] as String,
          voteCount: json['voteCount'] as int,
        );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'voteCount': voteCount,
    };
  }
}
