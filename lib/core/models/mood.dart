/// The five moods offered in the daily reflection.
///
/// Mood is always labelled in the UI; colour is never the only signal.
enum Mood {
  low(1, 'Low'),
  tender(2, 'Tender'),
  steady(3, 'Steady'),
  good(4, 'Good'),
  bright(5, 'Bright');

  const Mood(this.value, this.label);

  final int value;
  final String label;

  static Mood? fromValue(Object? value) {
    if (value is! int) {
      return null;
    }
    for (final Mood mood in Mood.values) {
      if (mood.value == value) {
        return mood;
      }
    }
    return null;
  }
}
