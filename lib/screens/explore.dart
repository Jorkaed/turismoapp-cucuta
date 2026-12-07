import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/models.dart';
import '../l10n/strings.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/ui.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  int _lastFocusSignal = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.app;
    if (_controller.text != app.explore.query) _controller.text = app.explore.query;
    if (app.exploreFocus != _lastFocusSignal) {
      _lastFocusSignal = app.exploreFocus;
      if (_lastFocusSignal > 0) WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final st = app.explore;
    final pad = MediaQuery.paddingOf(context);
    final results = app.sites
        .where((s) => matchesSearch(s, st.query) && (st.filters.isEmpty || s.tags.any(st.filters.contains)))
        .toList();
    final hasFilters = st.filters.isNotEmpty || st.query.trim().isNotEmpty;
    final routeIds = app.route?.stopIds ?? const <String>[];

    void toggle(TagId tag) => app.setExplore(st.copyWith(
        filters: st.filters.contains(tag) ? st.filters.where((x) => x != tag).toList() : [...st.filters, tag]));
    void clear() {
      _controller.clear();
      app.setExplore(st.copyWith(query: '', filters: []));
    }

    String countLine = t.count(results.length);
    if (st.filters.isNotEmpty) countLine += ' · ${t.tagList(st.filters)}';
    if (app.offline) countLine += ' · ${t.savedOnPhone}';

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: pad.top),
          if (app.offline) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
            child: Row(children: [
              Expanded(child: Text(t.exploreTitle, style: txt(26, weight: FontWeight.w700, spacing: -0.5))),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(999)),
                child: Row(children: [
                  for (final (view, icon, label) in [
                    (CatalogView.list, Symbols.view_agenda_rounded, t.listView),
                    (CatalogView.grid, Symbols.grid_view_rounded, t.gridView),
                  ])
                    Tooltip(
                      message: label,
                      child: GestureDetector(
                        onTap: () => app.setExplore(st.copyWith(view: view)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 48,
                          height: 40,
                          decoration: BoxDecoration(
                            color: st.view == view ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: st.view == view
                                ? [BoxShadow(color: AppColors.ink.withValues(alpha: 0.18), blurRadius: 3, offset: const Offset(0, 1))]
                                : null,
                          ),
                          child: AppIcon(icon,
                              size: 22,
                              fill: st.view == view,
                              color: st.view == view ? AppColors.wine : AppColors.inkMuted),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 56,
              padding: const EdgeInsets.only(left: 20, right: 6),
              decoration: BoxDecoration(
                color: AppColors.blushStrong,
                borderRadius: BorderRadius.circular(999),
                border: _focus.hasFocus ? Border.all(color: AppColors.brick, width: 2) : null,
              ),
              child: Row(children: [
                const AppIcon(Symbols.search_rounded, color: AppColors.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    onChanged: (v) => app.setExplore(st.copyWith(query: v)),
                    style: txt(16),
                    cursorColor: AppColors.brick,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: t.searchPlaceholder,
                      hintStyle: txt(16, color: AppColors.inkMuted),
                    ),
                  ),
                ),
                if (st.query.isNotEmpty)
                  AppIconButton(
                    icon: Symbols.close_rounded,
                    label: t.clearSearch,
                    onPressed: () {
                      _controller.clear();
                      app.setExplore(st.copyWith(query: ''));
                    },
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: tagStyles.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => Center(
                child: FilterTagChip(
                  tag: tagStyles[i].id,
                  selected: st.filters.contains(tagStyles[i].id),
                  onToggle: () => toggle(tagStyles[i].id),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
            child: SizedBox(
              height: 40,
              child: Row(children: [
                Expanded(child: Text(countLine, style: txt(14, weight: FontWeight.w500, color: AppColors.inkMuted))),
                if (hasFilters)
                  TextButton(
                    onPressed: clear,
                    style: TextButton.styleFrom(foregroundColor: AppColors.brick, shape: const StadiumBorder()),
                    child: Text(t.clear, style: txt(14, weight: FontWeight.w600, color: AppColors.brick)),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? _Empty(onClear: clear)
                : st.view == CatalogView.list
                    ? ListView.separated(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom + 104),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final site = results[i];
                          return Tappable(
                            onTap: () => app.openSite(site.id),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: SizedBox(
                                    width: 88,
                                    height: 88,
                                    child: ColoredBox(
                                      color: AppColors.blushStrong,
                                      child: Photo(site.image,
                                          semanticLabel: app.lang == Lang.es ? site.imageAlt.es : site.imageAlt.en),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(site.name, style: txt(16, weight: FontWeight.w600, height: 22 / 16)),
                                      const SizedBox(height: 8),
                                      TagChips(site.tags, small: true),
                                      if (routeIds.contains(site.id) || app.offline) ...[
                                        const SizedBox(height: 8),
                                        Wrap(spacing: 12, runSpacing: 4, children: [
                                          if (routeIds.contains(site.id))
                                            _Meta(Symbols.route_rounded, t.inYourRoute, AppColors.brick, fill: true),
                                          if (app.offline) _Meta(Symbols.offline_pin_rounded, t.saved, AppColors.inkMuted),
                                        ]),
                                      ],
                                    ]),
                                  ),
                                ),
                              ]),
                            ),
                          );
                        },
                      )
                    : GridView.builder(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom + 104),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 224,
                        ),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final site = results[i];
                          return Tappable(
                            onTap: () => app.openSite(site.id),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              SizedBox(
                                height: 118,
                                child: Stack(fit: StackFit.expand, children: [
                                  ColoredBox(color: AppColors.blushStrong, child: Photo(site.image)),
                                  if (routeIds.contains(site.id))
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: const AppIcon(Symbols.route_rounded, size: 18, fill: true, color: AppColors.brick),
                                      ),
                                    ),
                                ]),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(site.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: txt(15, weight: FontWeight.w600, height: 20 / 15)),
                                    const Spacer(),
                                    TagChips(site.tags, small: true, max: 1),
                                  ]),
                                ),
                              ),
                            ]),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.label, this.color, {this.fill = false});
  final IconData icon;
  final String label;
  final Color color;
  final bool fill;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        AppIcon(icon, size: 16, fill: fill, color: color),
        const SizedBox(width: 4),
        Text(label, style: txt(14, weight: FontWeight.w500, color: color)),
      ]);
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
      child: Column(children: [
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
          child: const AppIcon(Symbols.search_off_rounded, size: 36, color: AppColors.brick),
        ),
        const SizedBox(height: 16),
        Text(t.noResults, style: txt(18, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(t.noResultsText, textAlign: TextAlign.center, style: txt(15, color: AppColors.inkMuted)),
        const SizedBox(height: 20),
        AppButton(label: t.clearFilters, variant: ButtonVariant.tonal, icon: Symbols.filter_alt_off_rounded, onPressed: onClear),
      ]),
    );
  }
}
