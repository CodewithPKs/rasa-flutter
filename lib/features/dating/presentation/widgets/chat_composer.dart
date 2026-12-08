import 'package:flutter/material.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/theme/app_tones.dart';
import 'package:rasa/core/widgets/buttons/circle_icon_button.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

/// The message box, one line growing to five, and the send button.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.dating;
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: KeyedSubtree(
                  key: const Key('chat_input'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: '',
                        controller: controller,
                        useController: true,
                        onChanged: (_) {},
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: words.messageHint,
                          textInputType: TextInputType.multiline,
                          focusNode: focusNode,
                          minLines: 1,
                          maxLines: 5,
                        ),
                      ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.xs),
                child: ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    final ready = value.text.trim().isNotEmpty;
                    // Grows and glows once there is something to send.
                    return AnimatedScale(
                      scale: ready ? 1 : 0.88,
                      duration: AppMotion.of(context, AppMotion.change),
                      curve: AppMotion.curve,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: ready ? AppTones.of(context).glow : null,
                        ),
                        child: CircleIconButton(
                          key: const Key('chat_send'),
                          icon: Icons.send_rounded,
                          tooltip: words.send,
                          size: 48,
                          filled: ready,
                          onPressed: onSend,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
