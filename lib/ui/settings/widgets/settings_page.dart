import 'package:flutter/material.dart';

import '../../../domain/models/editor_text_size.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/group_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/page_scroll_view.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/segmented_control.dart';
import '../../shell/breakpoint.dart';
import '../view_models/settings_view_model.dart';
import 'shortcut_list.dart';
import 'theme_selector.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final bool twoColumns = Breakpoint.of(context).hasSideNav;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final bool bold = MediaQuery.boldTextOf(context);
    final bool compact = Breakpoint.of(context).isCompact;

    final Widget main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionLabel(text: 'Appearance'),
        GroupCard(
          children: <Widget>[
            ListenableBuilder(
              listenable: viewModel,
              builder: (BuildContext context, _) => InfoRow(
                label: 'Theme',
                stackTrailing: compact,
                trailing: ThemeSelector(
                  value: viewModel.themeMode,
                  onChanged: viewModel.setThemeMode,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: viewModel,
              builder: (BuildContext context, _) => InfoRow(
                label: 'Editor text',
                stackTrailing: compact,
                trailing: SegmentedControl<EditorTextSize>(
                  segments: <EditorTextSize, String>{
                    for (final EditorTextSize size in EditorTextSize.values) size: size.label,
                  },
                  value: viewModel.editorTextSize,
                  onChanged: viewModel.setEditorTextSize,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: viewModel,
              builder: (BuildContext context, _) => MergeSemantics(
                child: InfoRow(
                  label: 'Show preview when opening a document',
                  trailing: Switch(
                    value: viewModel.showPreview,
                    onChanged: viewModel.setShowPreview,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SectionLabel(text: 'Text'),
        GroupCard(
          children: <Widget>[
            InfoRow(
              label: 'Text size',
              subtitle: 'Follows HarmonyOS',
              value: '${scaler.scale(1).toStringAsFixed(2)}×',
            ),
            InfoRow(label: 'Bold text', subtitle: 'Follows HarmonyOS', value: bold ? 'On' : 'Off'),
          ],
        ),
        const SectionLabel(text: 'Window'),
        GroupCard(
          children: <Widget>[
            InfoRow(label: 'Opens at', value: _size(SettingsViewModel.openSize)),
            InfoRow(label: 'Minimum size', value: _size(SettingsViewModel.minimumSize)),
          ],
        ),
      ],
    );

    const Widget shortcuts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionLabel(text: 'Keyboard shortcuts'),
        ShortcutList(),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PageFrame(bottomPadding: false, child: PageHeader(title: 'Settings')),
        Expanded(
          child: PageScrollView(
            child: PageFrame(
              child: twoColumns
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: main),
                        const SizedBox(width: Sizes.settingsColumnGap),
                        const SizedBox(width: Sizes.settingsSideColumnWidth, child: shortcuts),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[main, shortcuts],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  static String _size(Size size) => '${size.width.round()} × ${size.height.round()}';
}
