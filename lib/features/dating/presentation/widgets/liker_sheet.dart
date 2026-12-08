import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/name_plate.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/photo_scrim.dart';

import '../../domain/entities/dating_entities.dart';
import '../bloc/chats_bloc.dart';
import 'discover_card.dart';

/// A person from "Likes you", their photo filling the sheet: like back (it's
/// a match at once) or pass.
class LikerSheet extends StatelessWidget {
  const LikerSheet({super.key, required this.profile, required this.bloc});

  final DiscoverProfile profile;
  final ChatsBloc bloc;

  static Future<void> show(BuildContext context, DiscoverProfile p) {
    final bloc = context.read<ChatsBloc>();
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      clipBehavior: Clip.antiAlias,
      builder: (_) => LikerSheet(profile: p, bloc: bloc),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _portrait(context),
                  if (p.bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.page,
                        AppSpace.lg,
                        AppSpace.page,
                        0,
                      ),
                      child: Text(p.bio, style: theme.textTheme.bodyLarge),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.lg,
              AppSpace.page,
              AppSpace.lg,
            ),
            child: _choices(context),
          ),
        ],
      ),
    );
  }

  Widget _portrait(BuildContext context) {
    final p = profile;
    final words = context.l10n.dating;
    final tones = AppTones.of(context);
    return AspectRatio(
      aspectRatio: p.photosHidden ? 1.25 : 4 / 5,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: p.firstPhoto,
            alignment: const Alignment(0, -0.3),
            placeholder: NamePlate(
              name: p.name,
              scale: 0.6,
              alignment: const Alignment(0, -0.5),
            ),
          ),
          const PhotoScrim(top: true, strength: 0.96),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: tones.onPhoto.withValues(alpha: 0.8),
                borderRadius: AppRadius.fullAll,
              ),
            ),
          ),
          Positioned(
            left: AppSpace.page,
            right: AppSpace.page,
            bottom: AppSpace.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.superLike)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: PhotoTag(
                      label: words.superLikedYou(p.name),
                      icon: Icons.star_rounded,
                      hot: true,
                    ),
                  ),
                ProfileName(profile: p, color: tones.onPhoto),
                if (p.photosHidden)
                  Text(
                    words.photosOnlyAfterMatch(p.name),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tones.art.champagne,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choices(BuildContext context) {
    final p = profile;
    final words = context.l10n.dating;
    return Row(
      children: [
        SecondaryButton(
          key: const Key('liker_pass'),
          label: words.pass,
          expand: false,
          onPressed: () {
            bloc.add(LikerPassed(p.userId));
            Navigator.of(context).pop();
          },
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: PrimaryButton(
            key: const Key('liker_like'),
            label: words.likeBack,
            leadingIcon: Icons.favorite_rounded,
            onPressed: () {
              bloc.add(LikeBackPressed(p));
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}
