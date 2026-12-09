import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../view_models/editor_view_model.dart';

class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.text, required this.state, required this.error});

  final String text;
  final SaveState state;
  final String? error;

  /// A run of letters or digits; Markdown markers such as `#` or `-` are
  /// not words.
  static final RegExp _word = RegExp(r"[\p{L}\p{N}][\p{L}\p{N}'’_-]*", unicode: true);

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextStyle style = Theme.of(context).textTheme.labelMedium!.copyWith(
      color: c.ink3,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final int words = _word.allMatches(text).length;
    final int characters = text.runes.length;
    final Widget saveState = switch (state) {
      SaveState.saved => Text(
        'Saved',
        key: const ValueKey<SaveState>(SaveState.saved),
        style: style,
      ),
      SaveState.saving => Text(
        'Saving…',
        key: const ValueKey<SaveState>(SaveState.saving),
        style: style,
      ),
      SaveState.failed => Tooltip(
        key: const ValueKey<SaveState>(SaveState.failed),
        message: error ?? '',
        child: Text("Couldn't save", style: style.copyWith(color: c.danger)),
      ),
    };
    return SizedBox(
      height: Sizes.statusLineHeight,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              '${Format.count(words)} ${words == 1 ? 'word' : 'words'} · '
              '${Format.count(characters)} ${characters == 1 ? 'character' : 'characters'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.colorChange),
            switchInCurve: AppMotion.standard,
            switchOutCurve: AppMotion.standard,
            child: saveState,
          ),
        ],
      ),
    );
  }
}
