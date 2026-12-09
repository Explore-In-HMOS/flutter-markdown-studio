class Document {
  const Document({
    required this.id,
    required this.text,
    required this.created,
    required this.updated,
    required this.pinned,
  });

  static const String untitled = 'Untitled';

  static final RegExp _h1 = RegExp(r'^#\s+(.*\S)\s*$');
  static final RegExp _blockMarker = RegExp(r'^(#{1,6}\s+|>\s*|[-*+]\s+|\d+[.)]\s+)');
  static final RegExp _link = RegExp(r'!?\[([^\]]*)\]\([^)]*\)');
  static final RegExp _inlineMarker = RegExp(r'(\*\*|__|[*_`~])');

  final int id;
  final String text;
  final DateTime created;
  final DateTime updated;
  final bool pinned;

  /// The first `#` heading, else the first non-empty line, else "Untitled".
  String get title => titleOf(text);

  /// The first non-empty line after the title line, without its block marker.
  String get excerpt {
    final List<String> lines = text.split('\n');
    final int titleLine = _titleLineIndex(lines);
    for (int i = 0; i < lines.length; i++) {
      if (i == titleLine) continue;
      final String line = lines[i].trim();
      if (line.isEmpty || line.startsWith('```')) continue;
      return _plain(line.replaceFirst(_blockMarker, ''));
    }
    return '';
  }

  Document copyWith({String? text, DateTime? updated, bool? pinned}) => Document(
    id: id,
    text: text ?? this.text,
    created: created,
    updated: updated ?? this.updated,
    pinned: pinned ?? this.pinned,
  );

  static String titleOf(String text) {
    final List<String> lines = text.split('\n');
    final int index = _titleLineIndex(lines);
    if (index < 0) return untitled;
    final String line = lines[index].trim();
    final RegExpMatch? h1 = _h1.firstMatch(line);
    final String title = _plain(h1 != null ? h1.group(1)! : line.replaceFirst(_blockMarker, ''));
    return title.isEmpty ? untitled : title;
  }

  /// [text] with its title set to [title]: the first `#` heading is replaced,
  /// or `# title` is added at the top when there is none.
  static String retitle(String text, String title) {
    final List<String> lines = text.split('\n');
    final int h1 = lines.indexWhere((String l) => _h1.hasMatch(l.trim()));
    if (h1 >= 0) {
      lines[h1] = '# $title';
      return lines.join('\n');
    }
    return text.trim().isEmpty ? '# $title\n' : '# $title\n\n$text';
  }

  /// [line] without links and emphasis markers, as it reads in the preview.
  static String _plain(String line) =>
      line.replaceAllMapped(_link, (Match m) => m.group(1)!).replaceAll(_inlineMarker, '').trim();

  static int _titleLineIndex(List<String> lines) {
    final int h1 = lines.indexWhere((String l) => _h1.hasMatch(l.trim()));
    if (h1 >= 0) return h1;
    return lines.indexWhere((String l) => l.trim().isNotEmpty);
  }
}
