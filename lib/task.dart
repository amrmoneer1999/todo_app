class Task {
  String title;
  String description;
  DateTime? dateTime;
  bool done;

  Task({
    required this.title,
    this.description = '',
    this.dateTime,
    this.done = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': dateTime?.toIso8601String(),
      'done': done,
    };
  }

  factory Task.fromMap(Map map) {
    return Task(
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: map['dateTime'] != null
          ? DateTime.parse(map['dateTime'])
          : null,
      done: map['done'] ?? false,
    );
  }
}
