import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/anim.dart';
import '../widgets/ui.dart';

const quizSteps = 5;

const _durationIcons = {
  TimeBudget.h1: Symbols.timer_rounded,
  TimeBudget.h2: Symbols.schedule_rounded,
  TimeBudget.h3: Symbols.hourglass_top_rounded,
  TimeBudget.half: Symbols.wb_sunny_rounded,
};
const _companionIcons = {
  Companion.solo: Symbols.person_rounded,
  Companion.pareja: Symbols.favorite_rounded,
  Companion.familia: Symbols.family_restroom_rounded,
  Companion.amigos: Symbols.groups_rounded,
};
const _paceIcons = {
  Pace.tranquilo: Symbols.self_improvement_rounded,
  Pace.moderado: Symbols.directions_walk_rounded,
  Pace.intenso: Symbols.directions_run_rounded,
};
const _startIcons = {StartPoint.ubicacion: Symbols.my_location_rounded, StartPoint.parque: Symbols.flag_rounded};

/// Perfil del visitante: 5 preguntas cerradas (RF3).
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final step = app.quizStep;
    final draft = app.draft;
    final pad = MediaQuery.paddingOf(context);
    final canContinue = step != 0 || draft.interests.isNotEmpty;
    final isLast = step == quizSteps - 1;

    Widget body;
    switch (step) {
      case 0:
        body = Column(children: [
          for (final tag in tagStyles)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionRow(
                multi: true,
                selected: draft.interests.contains(tag.id),
                icon: tag.icon,
                iconBg: tag.bg,
                iconFg: tag.fg,
                label: t.tags[tag.id]!,
                onTap: () => app.setDraft(draft.copyWith(
                    interests: draft.interests.contains(tag.id)
                        ? draft.interests.where((x) => x != tag.id).toList()
                        : [...draft.interests, tag.id])),
              ),
            ),
        ]);
      case 1:
        body = _TileGrid(children: [
          for (final v in TimeBudget.values)
            _OptionTile(
              selected: draft.duration == v,
              icon: _durationIcons[v]!,
              label: t.duration[v]!,
              onTap: () => app.setDraft(draft.copyWith(duration: v)),
            ),
        ]);
      case 2:
        body = _TileGrid(children: [
          for (final v in Companion.values)
            _OptionTile(
              selected: draft.companion == v,
              icon: _companionIcons[v]!,
              label: t.companion[v]!,
              onTap: () => app.setDraft(draft.copyWith(companion: v)),
            ),
        ]);
      case 3:
        body = Column(children: [
          for (final v in Pace.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionRow(
                selected: draft.pace == v,
                icon: _paceIcons[v]!,
                label: t.pace[v]!,
                description: t.paceDescription[v],
                onTap: () => app.setDraft(draft.copyWith(pace: v)),
              ),
            ),
        ]);
      default:
        body = Column(children: [
          for (final v in StartPoint.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionRow(
                selected: draft.start == v,
                icon: _startIcons[v]!,
                label: t.start[v]!,
                description: t.startDescription[v],
                onTap: () => app.setDraft(draft.copyWith(start: v)),
              ),
            ),
        ]);
    }

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: pad.top),
          Padding(
            padding: const EdgeInsets.all(4),
            child: Row(children: [
              AppIconButton(icon: Symbols.close_rounded, label: t.quizTitle, onPressed: app.closeQuiz),
              const SizedBox(width: 4),
              Expanded(child: Text(t.quizTitle, style: txt(17, weight: FontWeight.w600))),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(t.stepOf(step + 1, quizSteps),
                    style: txt(14, weight: FontWeight.w600, color: AppColors.inkMuted)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(children: [
              for (var i = 0; i < quizSteps; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      height: 6,
                      color: AppColors.rose,
                      child: AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 500),
                        alignment: Alignment.centerLeft,
                        widthFactor: i <= step ? 1 : 0,
                        child: Container(
                          decoration: BoxDecoration(color: AppColors.brick, borderRadius: BorderRadius.circular(99)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
          ),
          Expanded(
            child: ScreenIn(
              key: ValueKey(step),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                children: [
                  Text(t.question(step + 1).toUpperCase(),
                      style: txt(14, weight: FontWeight.w600, color: AppColors.brick, spacing: 1.1)),
                  const SizedBox(height: 4),
                  Text(t.questions[step], style: txt(28, weight: FontWeight.w700, height: 34 / 28, spacing: -0.5)),
                  const SizedBox(height: 6),
                  Text(step == 0 ? t.multiHelper : t.singleHelper, style: txt(15, color: AppColors.inkMuted)),
                  const SizedBox(height: 20),
                  body,
                  if (isLast) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(16)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.profileSummary, style: txt(14, weight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        _SummaryLine(Symbols.interests_rounded, t.tagList(draft.interests)),
                        _SummaryLine(Symbols.schedule_rounded, '${t.duration[draft.duration]} · ${t.pace[draft.pace]}'),
                        _SummaryLine(Symbols.group_rounded, t.companion[draft.companion]!),
                      ]),
                    ),
                  ],
                  if (step == 0 && !canContinue) ...[
                    const SizedBox(height: 16),
                    Row(children: [
                      const AppIcon(Symbols.info_rounded, size: 20, color: AppColors.brick),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(t.needInterest, style: txt(14, weight: FontWeight.w500, color: AppColors.brick)),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, pad.bottom + 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.outlineSoft.withValues(alpha: 0.7))),
            ),
            child: Row(children: [
              AppButton(
                label: t.quizBack,
                variant: ButtonVariant.outlined,
                icon: Symbols.arrow_back_rounded,
                onPressed: app.quizBack,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: isLast ? t.generate : t.quizNext,
                  trailingIcon: isLast ? Symbols.route_rounded : Symbols.arrow_forward_rounded,
                  onPressed: canContinue ? app.quizNext : null,
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          AppIcon(icon, size: 18, color: AppColors.wine),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: txt(14, color: AppColors.inkMuted))),
        ]),
      );
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: children,
      );
}

BoxDecoration _optionDecoration(bool selected, double radius) => BoxDecoration(
      color: selected ? AppColors.blush : Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: selected ? AppColors.brick : AppColors.outlineSoft, width: selected ? 2 : 1),
    );

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.label,
    this.iconBg,
    this.iconFg,
    this.description,
    this.multi = false,
  });
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final Color? iconBg;
  final Color? iconFg;
  final String label;
  final String? description;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.all(selected ? 13 : 14),
        decoration: _optionDecoration(selected, 16),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: iconBg ?? AppColors.rose, borderRadius: BorderRadius.circular(12)),
            child: AppIcon(icon, fill: selected, color: iconFg ?? AppColors.wine),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: txt(17, weight: FontWeight.w600, height: 24 / 17)),
              if (description != null) Text(description!, style: txt(14, color: AppColors.inkMuted, height: 20 / 14)),
            ]),
          ),
          if (multi)
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? AppColors.brick : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: selected ? AppColors.brick : AppColors.outline, width: 2),
              ),
              child: selected ? const AppIcon(Symbols.check_rounded, size: 18, weight: 600, color: Colors.white) : null,
            )
          else
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? AppColors.brick : AppColors.outline, width: 2),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(color: AppColors.brick, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
        ]),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.selected, required this.onTap, required this.icon, required this.label});
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.all(selected ? 15 : 16),
        decoration: _optionDecoration(selected, 16),
        child: Stack(children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? AppColors.brick : AppColors.rose,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppIcon(icon, fill: selected, color: selected ? Colors.white : AppColors.wine),
              ),
              Text(label, style: txt(17, weight: FontWeight.w600, height: 24 / 17)),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: selected
                ? const AppIcon(Symbols.check_circle_rounded, fill: true, color: AppColors.brick)
                : Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.outlineSoft, width: 2),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

