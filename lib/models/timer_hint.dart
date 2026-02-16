class TimerHint {
  final int minutes;
  final String label;
  final String? note;

  const TimerHint({
    required this.minutes,
    required this.label,
    this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'minutes': minutes,
      'label': label,
      'note': note,
    };
  }

  factory TimerHint.fromJson(Map<String, dynamic> json) {
    return TimerHint(
      minutes: json['minutes'] as int,
      label: json['label'] as String,
      note: json['note'] as String?,
    );
  }
}
