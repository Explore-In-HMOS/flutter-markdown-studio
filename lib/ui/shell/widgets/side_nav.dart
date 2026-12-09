import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../view_models/shell_view_model.dart';
import 'side_nav_item.dart';

class SideNav extends StatelessWidget {
  const SideNav({super.key, required this.viewModel});

  final ShellViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Sizes.sideNavWidth,
      color: ShellColors.of(context).canvas,
      padding: const EdgeInsets.all(Sizes.gap12),
      child: FocusTraversalGroup(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (BuildContext context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Sizes.gap16,
                  Sizes.gap8,
                  Sizes.gap16,
                  Sizes.gap16,
                ),
                child: Text(appTitle, style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final AppPage page in AppPage.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sizes.gap4),
                  child: SideNavItem(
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
