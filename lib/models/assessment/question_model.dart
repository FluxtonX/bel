class Question {
  final String text;
  final String ageGroup; // e.g., '7-10', 'Teen', 'Adult'
  final List<String> options;

  Question({required this.text, required this.ageGroup, required this.options});
}
