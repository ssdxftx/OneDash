import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/dto/website/website_dto.dart';
import '../../../../data/dto/website/website_search_req.dart';
import '../../../../data/repositories_impl/website_repository_impl.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/status_pill.dart';
import '../../../common/states/error_toast.dart';
import '../../../common/formatters/enum_labels.dart';
import '../website_status.dart';
import '../../../common/components/app_bar_large.dart';
import '../providers/websites_provider.dart';

/// 网站全局排序页（支持拖动排序、收藏分组边界保护）。
class WebsiteSortPage extends ConsumerStatefulWidget {
  const WebsiteSortPage({super.key});

  @override
  ConsumerState<WebsiteSortPage> createState() => _WebsiteSortPageState();
}

class _WebsiteSortPageState extends ConsumerState<WebsiteSortPage> {
  List<WebsiteDto> _sites = [];
  bool _loading = true;
  bool _saving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final sites = <WebsiteDto>[];
      var pageNumber = 1;
      while (true) {
        final page = await repository.searchWebsites(
          WebsiteSearchReq(
            page: pageNumber,
            pageSize: 1000,
            orderBy: 'sort_order',
            order: 'ascending',
          ),
        );
        sites.addAll(page.items);
        // 1Panel 会用提交的 ids 校验当前全部网站，只取一页会在网站数超过
        // 1000 时导致保存失败，因此这里分页拉全。
        if (page.items.isEmpty || sites.length >= page.total) break;
        pageNumber++;
      }
      if (!mounted) return;
      setState(() {
        _sites = sites;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_sites.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.updateWebsiteSort(
        _sites.map((site) => site.id).toList(growable: false),
      );
      if (!mounted) return;
      AppToast.success(context, l10n.websites_sortSaved);
      await ref.read(websitesProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
      // 1Panel validates the submitted ids against the current full list.
      // If another client added or removed a site while this page was open,
      // reload so the user can review the new list before retrying.
      await _load();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    final l10n = AppLocalizations.of(context);
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex < 0 || newIndex >= _sites.length) return;
    final moved = _sites[oldIndex];
    final favoriteCount = _sites.where((site) => site.favorite).length;
    if (moved.favorite && newIndex >= favoriteCount) {
      AppToast.warning(context, l10n.websites_sortHint);
      return;
    }
    if (!moved.favorite && newIndex < favoriteCount) {
      AppToast.warning(context, l10n.websites_sortHint);
      return;
    }
    setState(() {
      final item = _sites.removeAt(oldIndex);
      _sites.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = context.scheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppBarLarge(
              title: l10n.websites_sort,
              leading: BackButton(
                onPressed: _saving
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
              actions: [
                if (!_loading && _error == null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppTokens.s16),
                    child: FilledButton(
                      onPressed: _saving || _sites.isEmpty ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.action_save),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.s24),
                        child: Text('${_error!}', textAlign: TextAlign.center),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.s16,
                            vertical: AppTokens.s8,
                          ),
                          child: Text(
                            l10n.websites_sortHint,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                        Expanded(
                          child: _sites.isEmpty
                              ? Center(child: Text(l10n.websites_empty_title))
                              : ReorderableListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppTokens.s16,
                                    0,
                                    AppTokens.s16,
                                    AppTokens.s24,
                                  ),
                                  itemCount: _sites.length,
                                  onReorder: _onReorder,
                                  buildDefaultDragHandles: false,
                                  itemBuilder: (context, index) {
                                    final site = _sites[index];
                                    return Padding(
                                      key: ValueKey(site.id),
                                      padding: const EdgeInsets.only(
                                        bottom: AppTokens.s8,
                                      ),
                                      child: TonalCard(
                                        child: Row(
                                          children: [
                                            const SizedBox(width: AppTokens.s8),
                                            Icon(
                                              site.favorite
                                                  ? TablerIcons.star_filled
                                                  : TablerIcons.star,
                                              size: AppTokens.iconList,
                                              color: site.favorite
                                                  ? context.appColors.warning
                                                  : scheme.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: AppTokens.s8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    site.primaryDomain,
                                                    style: AppTextStyles.titleM,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(
                                                    height: AppTokens.s4,
                                                  ),
                                                  Row(
                                                    children: [
                                                      StatusPill(
                                                        label:
                                                            websiteStatusLabel(
                                                              site.status,
                                                              l10n,
                                                            ),
                                                        tone: context.appColors
                                                            .status(
                                                              site.status,
                                                            ),
                                                        dense: true,
                                                        showDot: true,
                                                      ),
                                                      const SizedBox(
                                                        width: AppTokens.s8,
                                                      ),
                                                      Text(
                                                        websiteTypeLabel(
                                                          site.type,
                                                          l10n,
                                                        ),
                                                        style: AppTextStyles
                                                            .caption
                                                            .copyWith(
                                                              color: scheme
                                                                  .onSurfaceVariant,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ReorderableDragStartListener(
                                              index: index,
                                              enabled: !_saving,
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  AppTokens.s12,
                                                ),
                                                child: Icon(
                                                  TablerIcons.grip_vertical,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
