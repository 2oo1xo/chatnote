import 'package:flutter/material.dart';

/// [text] with every case-insensitive match of [query] drawn in [highlightStyle].
class HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final TextStyle highlightStyle;

  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    required this.highlightStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: style);
    return RichText(text: TextSpan(children: _buildSpans()));
  }

  List<TextSpan> _buildSpans() {
    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    var start = 0;

    while (start < text.length) {
      final match = lowerText.indexOf(lowerQuery, start);
      if (match < 0) {
        spans.add(TextSpan(text: text.substring(start), style: style));
        break;
      }
      if (match > start) spans.add(TextSpan(text: text.substring(start, match), style: style));
      spans.add(TextSpan(text: text.substring(match, match + query.length), style: highlightStyle));
      start = match + query.length;
    }
    return spans;
  }
}
