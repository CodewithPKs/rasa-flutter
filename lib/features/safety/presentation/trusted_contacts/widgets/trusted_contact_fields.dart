import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/utils/input_rules.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/form_helper/field_config.dart';
import 'package:rasa/core/widgets/form_helper/universal_form_field.dart';

import '../bloc/trusted_contacts_bloc.dart';

/// One trusted person: a name, a phone number and a way to remove them.
class TrustedContactFields extends StatelessWidget {
  const TrustedContactFields({super.key, required this.contact});
  final ContactDraft contact;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TrustedContactsBloc>();
    final words = context.l10n.safety;
    final id = contact.id;
    final label = Theme.of(context).textTheme.labelLarge;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(words.contactName, style: label),
                const SizedBox(height: AppSpace.sm),
                KeyedSubtree(
                  key: Key('trusted_name_$id'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: '',
                        initialValue: contact.name,
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? context.l10n.common.required
                            : null,
                        onChanged: (v) => bloc.add(
                          TrustedContactEdited(id, name: (v ?? '').toString()),
                        ),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: words.contactNameHint,
                          maxLength: 40,
                          autovalidateMode: AutovalidateMode.onUnfocus,
                          textInputType: TextInputType.name,
                          inputFormatters: [InputRules.name],
                          showCounter: false,
                        ),
                      ),
                ),
                const SizedBox(height: AppSpace.md),
                Text(words.contactPhone, style: label),
                const SizedBox(height: AppSpace.sm),
                KeyedSubtree(
                  key: Key('trusted_phone_$id'),
                  child:
                      UniversalFormField(
                        fieldType: UFFType.text,
                        label: '',
                        initialValue: contact.phone,
                        validator: (v) => InputRules.isPhone(v ?? '')
                            ? null
                            : context.l10n.common.phoneInvalid,
                        onChanged: (v) => bloc.add(
                          TrustedContactEdited(id, phone: (v ?? '').toString()),
                        ),
                      ).build(
                        textInputConfig: TextInputConfig(
                          hintText: '9876543210',
                          autovalidateMode: AutovalidateMode.onUnfocus,
                          textInputType: TextInputType.phone,
                          inputFormatters: [InputRules.phone],
                        ),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          IconButton(
            key: Key('trusted_remove_$id'),
            tooltip: words.removeContact,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => bloc.add(TrustedContactRemoved(id)),
          ),
        ],
      ),
    );
  }
}
