class IdGenerator {
  static String newId() {
    final DateTime now = DateTime.now();
    return '${now.microsecondsSinceEpoch}_${now.millisecond}';
  }
}
