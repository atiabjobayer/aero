/// Simple validation utilities and exceptions used by controllers.
class ValidationException implements Exception {
  final Map<String, List<String>> errors;
  ValidationException(this.errors);

  @override
  String toString() => 'ValidationException: $errors';
}

Map<String, dynamic> validate(
    Map<String, dynamic> data, Map<String, String> rules) {
  final errors = <String, List<String>>{};
  final output = <String, dynamic>{};

  for (final entry in rules.entries) {
    final key = entry.key;
    final ruleStr = entry.value;
    final value = data.containsKey(key) ? data[key] : null;

    final ruleParts = ruleStr.split('|');
    for (final part in ruleParts) {
      if (part == 'required') {
        if (value == null || (value is String && value.trim().isEmpty)) {
          errors.putIfAbsent(key, () => []).add('The $key field is required.');
        }
      } else if (part.startsWith('min:')) {
        final n = int.tryParse(part.split(':')[1]) ?? 0;
        if (value is String) {
          if (value.length < n) {
            errors
                .putIfAbsent(key, () => [])
                .add('The $key must be at least $n characters.');
          }
        } else if (value is num) {
          if (value < n) {
            errors
                .putIfAbsent(key, () => [])
                .add('The $key must be at least $n.');
          }
        }
      } else if (part == 'email') {
        final re = RegExp(r'^[^@]+@[^@]+\.[^@]+');
        if (value is! String || !re.hasMatch(value)) {
          errors
              .putIfAbsent(key, () => [])
              .add('The $key must be a valid email address.');
        }
      } else if (part == 'int') {
        if (value is int) {
          // ok
        } else if (value is String) {
          if (int.tryParse(value) == null) {
            errors
                .putIfAbsent(key, () => [])
                .add('The $key must be an integer.');
          }
        } else {
          errors.putIfAbsent(key, () => []).add('The $key must be an integer.');
        }
      }
    }

    if (!errors.containsKey(key) && value != null) output[key] = value;
  }

  if (errors.isNotEmpty) throw ValidationException(errors);
  return output;
}
