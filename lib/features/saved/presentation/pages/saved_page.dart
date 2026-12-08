import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/section_header.dart';

import '../bloc/saved_bloc.dart';
import '../widgets/saved_board.dart';

/// The spas, events and stays the user hearted on a board of photos, then a
/// rail of the ones they opened.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.saved;
    final shelf = context.select((SavedBloc b) => b.state.shelf);
    final recent = shelf.recent
        .where((p) => !shelf.isSaved(p.kind, p.id))
        .toList();
    const side = EdgeInsets.symmetric(horizontal: AppSpace.page);
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: words.title,
            subtitle: shelf.saved.isEmpty ? null : words.rowHint,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(
                top: AppSpace.sm,
                bottom: AppSpace.section,
              ),
              children: [
                if (shelf.saved.isEmpty)
                  EmptyState(
                    padding: side,
                    title: words.emptyTitle,
                    message: words.emptyBody,
                    photoAsset: AppAssets.staysPhoto,
                  )
                else
                  Padding(
                    padding: side,
                    child: SavedBoard(places: shelf.saved),
                  ),
                if (recent.isNotEmpty) ...[
                  Padding(
                    padding: side.copyWith(
                      top: AppSpace.section,
                      bottom: AppSpace.lg,
                    ),
                    child: SectionHeader(title: words.recent),
                  ),
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(40) + 176,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      padding: side,
                      itemCount: recent.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpace.md),
                      itemBuilder: (_, i) => SizedBox(
                        key: Key(
                          'recent_${recent[i].kind.name}_${recent[i].id}',
                        ),
                        width: 168,
                        child: PlacePhoto(place: recent[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
