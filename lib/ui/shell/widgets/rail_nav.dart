import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../view_models/shell_view_model.dart';
import 'nav_chip_item.dart';

class RailNav extends StatelessWidget {
  const RailNav({super.key, required this.viewModel});

  final ShellViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Sizes.railWidth,
      color: ShellColors.of(context).canvas,
      padding: const EdgeInsets.only(top: Sizes.gap16),
      child: FocusTraversalGroup(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (BuildContext context, _) => Column(
            children: <Widget>[
              for (final AppPage page in AppPage.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sizes.gap12),
                  child: NavChipItem(
                    page: page,
                    selected: page == viewModel.page,
                    onTap: () => viewModel.select(page),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
