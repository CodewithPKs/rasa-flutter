import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';

import '../../../domain/entities/my_profile.dart';
import '../bloc/profile_builder_bloc.dart';
import '../builder_catalogue.dart';
import '../utils/profile_failure_message.dart';

/// Step-by-step profile builder. Pops `true` once saved.
class ProfileBuilderPage extends StatelessWidget {
  const ProfileBuilderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileBuilderBloc>()..add(const BuilderStarted()),
      child: const _BuilderView(),
    );
  }
}

class _BuilderView extends StatelessWidget {
  const _BuilderView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.fg),
        title: Text(
          context.l10n.profile.builderTitle,
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: MelaBackground(
        child: BlocConsumer<ProfileBuilderBloc, BuilderState>(
          listenWhen: (a, b) => a.tick != b.tick,
          listener: (context, state) {
            if (state.status == BuilderStatus.saved) {
              final words = context.l10n.profile;
              final msg = state.draft.isComplete
                  ? words.savedLive
                  : words.savedNeedsMore;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(msg)));
              Navigator.of(context).pop(true);
            } else if (state.failure != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      profileFailureMessage(state.failure!, context.l10n),
                    ),
                  ),
                );
            }
          },
          builder: (context, state) {
            if (state.status == BuilderStatus.loading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            return Column(
              children: [
                _Header(state: state),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey(state.step),
                      child: switch (state.step) {
                        0 => const _BasicsStep(),
                        1 => const _PhotosStep(),
                        2 => const _AboutStep(),
                        3 => const _VibesStep(),
                        _ => const _PromptsStep(),
                      },
                    ),
                  ),
                ),
                _Footer(state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});
  final BuilderState state;

  @override
  Widget build(BuildContext context) {
    final pct = state.draft.completion;
    final words = context.l10n.profile;
    final steps = words.steps;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                words.stepOf(state.step + 1, steps.length),
                style: MelaText.muted(context, size: 12),
              ),
              const Spacer(),
              Text(
                words.percentDone(pct),
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              backgroundColor: AppColors.surface,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: steps.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => MelaChip(
                label: steps[i],
                selected: state.step == i,
                onTap: () =>
                    context.read<ProfileBuilderBloc>().add(BuilderStepTo(i)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});
  final BuilderState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBuilderBloc>();
    final last = state.step == BuilderState.lastStep;
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xF2341143),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          if (state.step > 0) ...[
            MelaButton(
              label: context.l10n.common.back,
              expand: false,
              style: MelaButtonStyle.line,
              onPressed: () => bloc.add(BuilderStepTo(state.step - 1)),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: MelaButton(
              key: Key(last ? 'builder_done' : 'builder_next'),
              label: last
                  ? context.l10n.profile.goLive
                  : context.l10n.profile.next,
              isLoading: state.status == BuilderStatus.saving,
              onPressed: last
                  ? () => bloc.add(const BuilderSaveRequested())
                  : state.stepValid
                  ? () => bloc.add(BuilderStepTo(state.step + 1))
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- step 1

class _BasicsStep extends StatefulWidget {
  const _BasicsStep();
  @override
  State<_BasicsStep> createState() => _BasicsStepState();
}

class _BasicsStepState extends State<_BasicsStep> {
  late final _name = TextEditingController(
    text: context.read<ProfileBuilderBloc>().state.draft.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDob(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final adult = DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 22, now.month, now.day),
      firstDate: DateTime(now.year - 80),
      lastDate: adult,
      helpText: context.l10n.profile.birthdayPickerTitle,
    );
    if (picked != null && context.mounted) {
      context.read<ProfileBuilderBloc>().add(BuilderDobChanged(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = context.select((ProfileBuilderBloc b) => b.state.draft);
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(words.basicsTitle, style: MelaText.h2(context)),
        const SizedBox(height: 4),
        Text(words.basicsHint, style: MelaText.muted(context)),
        const SizedBox(height: 20),
        _label(words.nameLabel),
        _field(
          _name,
          words.nameHint,
          (v) => bloc.add(BuilderNameChanged(v)),
          maxLength: 40,
        ),
        const SizedBox(height: 16),
        _label(words.birthdayLabel),
        GestureDetector(
          onTap: () => _pickDob(context, d.dob),
          child: _box(
            Row(
              children: [
                const Icon(
                  Icons.cake_rounded,
                  color: AppColors.muted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  d.dob == null
                      ? words.pickBirthday
                      : words.birthdayWithAge(
                          '${d.dob!.day}/${d.dob!.month}/${d.dob!.year}',
                          d.age ?? 0,
                        ),
                  style: TextStyle(
                    color: d.dob == null ? AppColors.muted : AppColors.fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _label(words.iAm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in kGenders)
              MelaChip(
                label: genderLabel(words, g),
                selected: d.gender == g,
                onTap: () => bloc.add(BuilderGenderChanged(g)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _label(words.showMe),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in kShowMe.entries)
              MelaChip(
                label: showMeLabel(words, e.key),
                selected: _sameSet(d.showMe, e.value),
                onTap: () => bloc.add(BuilderShowMeChanged(e.value)),
              ),
          ],
        ),
      ],
    );
  }

  bool _sameSet(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);
}

// ---------------------------------------------------------------- step 2

class _PhotosStep extends StatelessWidget {
  const _PhotosStep();

  Future<void> _pick(BuildContext context) async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1440,
    );
    if (x == null || !context.mounted) return;
    final bytes = await x.readAsBytes();
    final ct =
        x.mimeType ??
        (x.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
    if (context.mounted) {
      context.read<ProfileBuilderBloc>().add(
        BuilderPhotoAdded(bytes: bytes, contentType: ct),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProfileBuilderBloc>().state;
    final photos = s.draft.photos;
    final words = context.l10n.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(words.photosTitle, style: MelaText.h2(context)),
        const SizedBox(height: 4),
        Text(words.photosHint, style: MelaText.muted(context)),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.75,
          children: [
            for (var i = 0; i < MyProfile.maxPhotos; i++)
              if (i < photos.length)
                _PhotoTile(
                  url: photos[i],
                  primary: i == 0,
                  onRemove: () => context.read<ProfileBuilderBloc>().add(
                    BuilderPhotoRemoved(i),
                  ),
                )
              else if (i == photos.length)
                _AddTile(
                  loading: s.uploading,
                  onTap: s.uploading ? null : () => _pick(context),
                )
              else
                const _EmptyTile(),
          ],
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.url,
    required this.primary,
    required this.onRemove,
  });
  final String url;
  final bool primary;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ArtImage(url: url, radius: 16, icon: Icons.person_rounded),
        ),
        if (primary)
          Positioned(
            left: 6,
            bottom: 6,
            child: MelaPill(
              label: context.l10n.profile.mainPhoto,
              tone: PillTone.gold,
            ),
          ),
        Positioned(
          right: 4,
          top: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xAA000000),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.loading, required this.onTap});
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('builder_addPhoto'),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.accent, width: 1.5),
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.accent,
                  ),
                )
              : const Icon(
                  Icons.add_a_photo_rounded,
                  color: AppColors.accent,
                  size: 28,
                ),
        ),
      ),
    );
  }
}

class _EmptyTile extends StatelessWidget {
  const _EmptyTile();
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.line),
    ),
  );
}

// ---------------------------------------------------------------- step 3

class _AboutStep extends StatefulWidget {
  const _AboutStep();
  @override
  State<_AboutStep> createState() => _AboutStepState();
}

class _AboutStepState extends State<_AboutStep> {
  late final _bio = TextEditingController(
    text: context.read<ProfileBuilderBloc>().state.draft.bio,
  );
  late final _job = TextEditingController(
    text: context.read<ProfileBuilderBloc>().state.draft.job,
  );

  @override
  void dispose() {
    _bio.dispose();
    _job.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(words.aboutTitle, style: MelaText.h2(context)),
        const SizedBox(height: 4),
        Text(words.aboutHint, style: MelaText.muted(context)),
        const SizedBox(height: 20),
        _label(words.bioLabel),
        _field(
          _bio,
          words.bioHint,
          (v) => bloc.add(BuilderBioChanged(v)),
          maxLength: 500,
          lines: 5,
        ),
        const SizedBox(height: 16),
        _label(words.jobLabel),
        _field(
          _job,
          words.jobHint,
          (v) => bloc.add(BuilderJobChanged(v)),
          maxLength: 60,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- step 4

class _VibesStep extends StatelessWidget {
  const _VibesStep();

  @override
  Widget build(BuildContext context) {
    final picked = context.select(
      (ProfileBuilderBloc b) => b.state.draft.interests,
    );
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(words.vibesTitle, style: MelaText.h2(context)),
        const SizedBox(height: 4),
        Text(
          words.vibesHint(MyProfile.minInterests),
          style: MelaText.muted(context),
        ),
        const SizedBox(height: 6),
        Text(
          words.vibesPicked(picked.length, MyProfile.maxInterests),
          style: TextStyle(
            color: picked.length >= MyProfile.minInterests
                ? AppColors.leaf
                : AppColors.accent,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final v in kVibes.keys)
              MelaChip(
                label: vibeLabel(v),
                selected: picked.contains(v),
                onTap: () => bloc.add(BuilderVibeToggled(v)),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- step 5

class _PromptsStep extends StatelessWidget {
  const _PromptsStep();

  @override
  Widget build(BuildContext context) {
    final prompts = context.select(
      (ProfileBuilderBloc b) => b.state.draft.prompts,
    );
    final bloc = context.read<ProfileBuilderBloc>();
    final available = kPrompts
        .where((q) => !prompts.any((p) => p.question == q))
        .toList();
    final words = context.l10n.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        Text(words.promptsTitle, style: MelaText.h2(context)),
        const SizedBox(height: 4),
        Text(
          words.promptsHint(MyProfile.maxPrompts),
          style: MelaText.muted(context),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < prompts.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PromptCard(
              key: ValueKey(prompts[i].question),
              index: i,
              question: prompts[i].question,
              answer: prompts[i].answer,
            ),
          ),
        if (prompts.length < MyProfile.maxPrompts) ...[
          const SizedBox(height: 6),
          Text(words.pickPrompt, style: MelaText.muted(context, size: 11)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in available)
                MelaChip(
                  label: promptLabel(words, q),
                  selected: false,
                  onTap: () => bloc.add(BuilderPromptPicked(q)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PromptCard extends StatefulWidget {
  const _PromptCard({
    super.key,
    required this.index,
    required this.question,
    required this.answer,
  });
  final int index;
  final String question;
  final String answer;
  @override
  State<_PromptCard> createState() => _PromptCardState();
}

class _PromptCardState extends State<_PromptCard> {
  late final _c = TextEditingController(text: widget.answer);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBuilderBloc>();
    final words = context.l10n.profile;
    return MelaCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  promptLabel(words, widget.question),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: words.removePrompt,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.muted,
                  size: 20,
                ),
                onPressed: () => bloc.add(BuilderPromptRemoved(widget.index)),
              ),
            ],
          ),
          TextField(
            controller: _c,
            maxLength: 280,
            maxLines: 3,
            minLines: 1,
            style: const TextStyle(color: AppColors.fg),
            onChanged: (v) => bloc.add(BuilderPromptAnswered(widget.index, v)),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: words.answerHint,
              hintStyle: const TextStyle(color: AppColors.muted),
              counterStyle: const TextStyle(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- shared bits

Widget _label(String t) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: Text(
    t.toUpperCase(),
    style: const TextStyle(
      color: AppColors.muted,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    ),
  ),
);

Widget _box(Widget child) => Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: const Color(0x12FFFFFF),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.line),
  ),
  child: child,
);

Widget _field(
  TextEditingController c,
  String hint,
  ValueChanged<String> onChanged, {
  int? maxLength,
  int lines = 1,
}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
  decoration: BoxDecoration(
    color: const Color(0x12FFFFFF),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.line),
  ),
  child: TextField(
    controller: c,
    maxLength: maxLength,
    maxLines: lines,
    minLines: 1,
    onChanged: onChanged,
    style: const TextStyle(color: AppColors.fg),
    decoration: InputDecoration(
      border: InputBorder.none,
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted),
      counterStyle: const TextStyle(color: AppColors.muted),
    ),
  ),
);
