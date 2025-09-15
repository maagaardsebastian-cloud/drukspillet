class Prompt {
  final String id;
  final String text;

  Prompt({required this.id, required this.text});

  factory Prompt.fromJson(Map<String, dynamic> json) =>
      Prompt(id: json['id'] as String, text: json['text'] as String);
}
