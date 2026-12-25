import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/command_block.dart';
import '../widgets/flat_card.dart';

enum _PlatformFilter { all, windows, linux, macos, crossPlatform, bookmarked }

class CheatSheetTab extends StatefulWidget {
  const CheatSheetTab({super.key});

  @override
  State<CheatSheetTab> createState() => _CheatSheetTabState();
}

class _CheatSheetTabState extends State<CheatSheetTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _PlatformFilter _platformFilter = _PlatformFilter.all;
  CheatSheetCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CheatSheetCommand> _filtered(AppStore store) {
    final q = _query.trim().toLowerCase();
    return store.curriculum.cheatsheet.where((cmd) {
      switch (_platformFilter) {
        case _PlatformFilter.all:
          break;
        case _PlatformFilter.windows:
          if (cmd.platform != OsPlatform.windows) return false;
        case _PlatformFilter.linux:
          if (cmd.platform != OsPlatform.linux) return false;
        case _PlatformFilter.macos:
          if (cmd.platform != OsPlatform.macos) return false;
        case _PlatformFilter.crossPlatform:
          if (cmd.platform != OsPlatform.crossPlatform) return false;
        case _PlatformFilter.bookmarked:
          if (!store.isBookmarked(cmd.id)) return false;
      }

      if (_categoryFilter != null && cmd.category != _categoryFilter) {
        return false;
      }

      if (q.isEmpty) return true;
      return cmd.command.toLowerCase().contains(q) ||
          cmd.description.toLowerCase().contains(q) ||
          cmd.exampleUsage.toLowerCase().contains(q) ||
          cmd.category.label.toLowerCase().contains(q) ||
          (cmd.notes?.toLowerCase().contains(q) ?? false);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final palette = context.palette;
    final commands = _filtered(store);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CLI Cheat Sheet'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: Text(
                '${commands.length} cmds',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: palette.bg,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search command, flag, or symptom...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All',
                        selected: _platformFilter == _PlatformFilter.all,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.all,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _FilterPill(
                        label: 'Windows',
                        selected: _platformFilter == _PlatformFilter.windows,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.windows,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _FilterPill(
                        label: 'Linux',
                        selected: _platformFilter == _PlatformFilter.linux,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.linux,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _FilterPill(
                        label: 'macOS',
                        selected: _platformFilter == _PlatformFilter.macos,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.macos,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _FilterPill(
                        label: 'Cross-Platform',
                        selected:
                            _platformFilter == _PlatformFilter.crossPlatform,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.crossPlatform,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _FilterPill(
                        label: 'Bookmarked (${store.bookmarkedCommandIds.length})',
                        selected: _platformFilter == _PlatformFilter.bookmarked,
                        onTap: () => setState(
                          () => _platformFilter = _PlatformFilter.bookmarked,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All Categories',
                        compact: true,
                        selected: _categoryFilter == null,
                        onTap: () => setState(() => _categoryFilter = null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      for (final cat in CheatSheetCategory.values) ...[
                        _FilterPill(
                          label: cat.label,
                          compact: true,
                          selected: _categoryFilter == cat,
                          onTap: () => setState(() => _categoryFilter = cat),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: commands.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      FlatCard(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          children: [
                            Icon(
                              _platformFilter == _PlatformFilter.bookmarked
                                  ? Icons.bookmark_border
                                  : Icons.terminal_outlined,
                              size: 32,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _platformFilter == _PlatformFilter.bookmarked
                                  ? 'No bookmarked commands yet'
                                  : 'No matching commands found',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _platformFilter == _PlatformFilter.bookmarked
                                  ? 'Tap the bookmark icon on any command to pin it here for quick desk lookup.'
                                  : 'Try clearing your search or switching platform/category filters.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: commands.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final cmd = commands[index];
                      return CommandBlock(
                        command: cmd,
                        isBookmarked: store.isBookmarked(cmd.id),
                        onToggleBookmark: () => store.toggleBookmark(cmd.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: selected
          ? palette.accent.withValues(alpha: 0.16)
          : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.code),
        side: BorderSide(
          color: selected ? palette.accent : palette.border,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : AppSpacing.sm,
            vertical: compact ? 6 : AppSpacing.xs,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w600,
              color: selected ? palette.accentText : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
