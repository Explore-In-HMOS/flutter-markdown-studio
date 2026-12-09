import 'package:flutter/services.dart';

/// The toolbar's formatting commands as pure edits of a [TextEditingValue].
abstract final class MarkdownEdits {
  static const String _linkText = 'link text';
  static const String _linkUrl = 'https://';

  /// `**selection**`, or removes the markers when they are already there.
  static TextEditingValue bold(TextEditingValue v) => _toggleWrap(v, '**');

  /// `*selection*`, or removes the markers when they are already there.
  static TextEditingValue italic(TextEditingValue v) => _toggleWrap(v, '*');

  /// Cycles the selected lines through no heading, `#`, `##`, `###`.
  static TextEditingValue heading(TextEditingValue v) => _mapLines(v, (String line) {
    final RegExpMatch? m = RegExp(r'^(#{1,6})\s+').firstMatch(line);
    final int level = m == null ? 0 : m.group(1)!.length;
    final String body = m == null ? line : line.substring(m.end);
    return level >= 3 ? body : '${'#' * (level + 1)} $body';
  });

  /// Adds `- ` to the selected lines, or removes it when every line has it.
  static TextEditingValue list(TextEditingValue v) {
    final _Lines lines = _Lines.of(v);
    final bool allListed = lines.lines.every((String l) => l.startsWith('- '));
    return _mapLines(v, (String l) => allListed ? l.substring(2) : '- $l');
  }

  /// Inline code for a selection within one line, a fenced block otherwise.
  static TextEditingValue code(TextEditingValue v) {
    final TextSelection s = _selection(v);
    final String selected = s.textInside(v.text);
    if (selected.isNotEmpty && !selected.contains('\n')) return _toggleWrap(v, '`');
    final String block = '```\n$selected\n```';
    final String before = s.start == 0 || v.text[s.start - 1] == '\n' ? '' : '\n';
    final String text = v.text.replaceRange(s.start, s.end, '$before$block');
    final int caret = s.start + before.length + 4 + selected.length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  /// `[selection](https://)` with the URL selected, or a placeholder link
  /// with its text selected.
  static TextEditingValue link(TextEditingValue v) {
    final TextSelection s = _selection(v);
    final String selected = s.textInside(v.text);
    final String label = selected.isEmpty ? _linkText : selected;
    final String text = v.text.replaceRange(s.start, s.end, '[$label]($_linkUrl)');
    final TextSelection selection = selected.isEmpty
        ? TextSelection(baseOffset: s.start + 1, extentOffset: s.start + 1 + label.length)
        : TextSelection(
            baseOffset: s.start + label.length + 3,
            extentOffset: s.start + label.length + 3 + _linkUrl.length,
          );
    return TextEditingValue(text: text, selection: selection);
  }

  /// [text] at the caret, replacing the selection, with the caret after it.
  static TextEditingValue insert(TextEditingValue v, String text) {
    final TextSelection s = _selection(v);
    return TextEditingValue(
      text: v.text.replaceRange(s.start, s.end, text),
      selection: TextSelection.collapsed(offset: s.start + text.length),
    );
  }

  static TextSelection _selection(TextEditingValue v) => v.selection.isValid
      ? TextSelection(baseOffset: v.selection.start, extentOffset: v.selection.end)
      : TextSelection.collapsed(offset: v.text.length);

  static TextEditingValue _toggleWrap(TextEditingValue v, String marker) {
    final TextSelection s = _selection(v);
    final int m = marker.length;
    final String text = v.text;
    final bool wrapped =
        s.start >= m &&
        s.end + m <= text.length &&
        text.substring(s.start - m, s.start) == marker &&
        text.substring(s.end, s.end + m) == marker;
    if (wrapped) {
      return TextEditingValue(
        text: text.replaceRange(s.end, s.end + m, '').replaceRange(s.start - m, s.start, ''),
        selection: TextSelection(baseOffset: s.start - m, extentOffset: s.end - m),
      );
    }
    final String selected = s.textInside(text);
    return TextEditingValue(
      text: text.replaceRange(s.start, s.end, '$marker$selected$marker'),
      selection: TextSelection(baseOffset: s.start + m, extentOffset: s.end + m),
    );
  }

  static TextEditingValue _mapLines(TextEditingValue v, String Function(String line) map) {
    final _Lines lines = _Lines.of(v);
    final String replaced = lines.lines.map(map).join('\n');
    final String text = v.text.replaceRange(lines.start, lines.end, replaced);
    final bool collapsed = _selection(v).isCollapsed;
    return TextEditingValue(
      text: text,
      selection: collapsed
          ? TextSelection.collapsed(offset: lines.start + replaced.length)
          : TextSelection(baseOffset: lines.start, extentOffset: lines.start + replaced.length),
    );
  }
}

/// The whole lines the selection touches.
class _Lines {
  const _Lines(this.start, this.end, this.lines);

  factory _Lines.of(TextEditingValue v) {
    final TextSelection s = MarkdownEdits._selection(v);
    final String text = v.text;
    final int start = s.start == 0 ? 0 : text.lastIndexOf('\n', s.start - 1) + 1;
    final int lastChar = s.isCollapsed || s.end == start ? s.end : s.end - 1;
    final int newline = text.indexOf('\n', lastChar);
    final int end = newline < 0 ? text.length : newline;
    return _Lines(start, end, text.substring(start, end).split('\n'));
  }

  final int start;
  final int end;
  final List<String> lines;
}
