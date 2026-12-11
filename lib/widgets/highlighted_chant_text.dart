import 'package:flutter/material.dart';

/// Displays a verse or sacred passage with live synchronized golden highlighting
/// for the phrase currently being chanted or repeated in Memorize mode.
class HighlightedChantText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final int? activeSegmentIndex;
  final bool isRepeatGap;

  const HighlightedChantText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
    this.activeSegmentIndex,
    this.isRepeatGap = false,
  });

  /// Splits visible text along the same clause delimiters used by [BhagavatamSpeechEngine].
  static List<String> splitVisualClauses(String rawText) {
    final pattern = RegExp(r'((?:[^\n,;:\.?!।॥—]|(?<=\d)\.(?=\d))+\s*(?:॥|।|\.\.\.|(?<!\d)\.(?!\d)|[?!,;:\n—]+|$))', unicode: true);
    final matches = pattern.allMatches(rawText).map((m) => m.group(0) ?? '').where((s) => s.trim().isNotEmpty).toList();
    return matches.isEmpty ? [rawText] : matches;
  }

  @override
  Widget build(BuildContext context) {
    if (activeSegmentIndex == null) {
      return SelectableText(
        text,
        textAlign: textAlign,
        style: style,
      );
    }

    final clauses = splitVisualClauses(text);
    final clampedIndex = activeSegmentIndex!.clamp(0, clauses.length - 1);
    final highlightColor = isRepeatGap
        ? const Color(0xFFC8E6C9)
        : const Color(0xFFFFE082);
    final activeTextColor = isRepeatGap
        ? const Color(0xFF1B5E20)
        : const Color(0xFF3B060F);

    return SelectableText.rich(
      TextSpan(
        children: List.generate(clauses.length, (i) {
          final isCurrent = i == clampedIndex;
          return TextSpan(
            text: clauses[i],
            style: isCurrent
                ? style.copyWith(
                    backgroundColor: highlightColor,
                    color: activeTextColor,
                    fontWeight: FontWeight.w800,
                  )
                : style.copyWith(
                    color: (style.color ?? Colors.black87).withOpacity(0.55),
                  ),
          );
        }),
      ),
      textAlign: textAlign,
    );
  }
}

