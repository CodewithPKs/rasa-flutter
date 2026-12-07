import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';

import '../../domain/entities/dating_entities.dart';
import 'chat_page.dart';

class DatingMatchPage extends StatelessWidget {
  const DatingMatchPage({
    super.key,
    required this.profile,
    this.conversationId,
  });
  final DiscoverProfile profile;
  final String? conversationId;

  void _openChat(BuildContext context) {
    if (conversationId == null) {
      Navigator.of(context).maybePop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DatingChatPage(
          conversationId: conversationId!,
          title: profile.name,
          otherUserId: profile.userId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.2,
            colors: [AppColors.pink, AppColors.bg],
            stops: [0.0, 0.7],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.rotate(angle: -0.12, child: _photo('R')),
                    Transform.translate(
                      offset: const Offset(-18, 0),
                      child: Transform.rotate(
                        angle: 0.12,
                        child: _photo(
                          profile.name.isEmpty ? '?' : profile.name[0],
                          url: profile.firstPhoto,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  words.matchTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  words.matchBody(profile.name),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xDDFFFFFF),
                    fontSize: 15,
                  ),
                ),
                const Spacer(),
                MelaButton(
                  label: words.sendMessage,
                  onPressed: () => _openChat(context),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    words.keepLooking,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(String initial, {String? url}) => Container(
    width: 120,
    height: 160,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x59000000),
          offset: Offset(0, 12),
          blurRadius: 30,
        ),
      ],
    ),
    child: ArtImage(
      url: url,
      seed: initial.codeUnitAt(0),
      icon: Icons.person_rounded,
    ),
  );
}
