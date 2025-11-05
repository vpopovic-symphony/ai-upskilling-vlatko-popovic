/// Weather condition information
class Condition {
  final String text;
  final String icon;
  final int code;

  const Condition({
    required this.text,
    required this.icon,
    required this.code,
  });

  @override
  String toString() => 'Condition(text: $text, code: $code)';
}
