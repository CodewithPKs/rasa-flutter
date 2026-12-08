import 'package:flutter/material.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/app_avatar.dart';

/// A round place for each trusted person there is room for: the initial of
/// who is in it, or an open place.
class CircleOfThree extends StatelessWidget {
  const CircleOfThree({super.key, required this.names, required this.places});

  /// An empty name is someone still being filled in.
  final List<String> names;
  final int places;

  static const double _size = 52;
  static const double _step = 40;

  @override
  Widget build(BuildContext context) {
    final art = AppTones.of(context).art;
    return ExcludeSemantics(
      child: SizedBox(
        width: _step * (places - 1) + _size,
        height: _size,
        child: Stack(
          children: [
            for (var i = 0; i < places; i++)
              Positioned(
                left: _step * i,
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.change),
                  transitionBuilder: (child, t) =>
                      ScaleTransition(scale: t, child: child),
                  child: Container(
                    key: ValueKey(i < names.length),
                    width: _size,
                    height: _size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < names.length ? art.champagne : art.night,
                      border: Border.all(color: art.champagne, width: 2),
                    ),
                    child: i < names.length && names[i].trim().isNotEmpty
                        ? AppAvatar(name: names[i], size: _size - 4)
                        : Icon(
                            i < names.length
                                ? Icons.person_rounded
                                : Icons.add_rounded,
                            size: 22,
                            color: i < names.length ? art.wine : art.champagne,
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
