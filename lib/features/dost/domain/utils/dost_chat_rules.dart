/// Pure rules for how a Dost chat looks and what it sends.
library;

/// At most this many bubbles per reply (the server's `bubbles` rule).
const int kDostMaxBubbles = 3;

/// The longest message the server takes; longer text is refused.
const int kDostMaxTextChars = 2000;

/// How many turns before a reported reply go with the report.
const int kDostReportContext = 5;

/// A reply as chat bubbles: split on line breaks, trimmed, empties dropped,
/// at most three (the rest joins the third). The same rule as the server's
/// `bubbles`, so a saved reply looks the same when the chat is reopened.
List<String> dostBubbles(String text) {
  final parts = text
      .split(RegExp(r'\n+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.length <= kDostMaxBubbles) {
    return parts.isNotEmpty ? parts : [text.trim()];
  }
  return [
    ...parts.take(kDostMaxBubbles - 1),
    parts.skip(kDostMaxBubbles - 1).join(' '),
  ];
}

/// How long Dost "types" before a bubble shows: 500 ms plus 15 ms a
/// character, at most 1.6 s.
Duration dostTypingPause(String bubble) {
  final ms = 500 + 15 * bubble.runes.length;
  return Duration(milliseconds: ms > 1600 ? 1600 : ms);
}

/// What a report sends: the reported reply at [index] and up to
/// [kDostReportContext] turns before it. Empty when [index] is not in
/// [history].
List<T> dostReportWindow<T>(List<T> history, int index) {
  if (index < 0 || index >= history.length) return const [];
  final start = index - kDostReportContext < 0 ? 0 : index - kDostReportContext;
  return history.sublist(start, index + 1);
}
