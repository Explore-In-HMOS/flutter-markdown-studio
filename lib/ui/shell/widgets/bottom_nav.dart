import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../view_models/shell_view_model.dart';
import 'nav_chip_item.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.viewModel});

  final ShellViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.canvas,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          // Grows with the system text size, which enlarges the labels.
          height: Sizes.bottomBarHeight + MediaQuery.textScalerOf(context).scale(12) - 12,
          child: FocusTraversalGroup(
            child: ListenableBuilder(
              listenable: viewModel,
              builder: (BuildContext context, _) => Row(
                children: <Widget>[
                  for (final AppPage page in AppPage.values)
                    Expanded(
                      child: Center(
                        child: NavChipItem(
                          page: page,
                          selected: page == viewModel.page,
                          onTap: () => viewModel.select(page),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
