import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/theme/tokens.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/section_header.dart';
import '../../../common/components/segmented_tabs.dart';
import '../../../common/components/split_list_group.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/error_toast.dart';
import '../providers/app_settings_provider.dart';
import '../../../common/formatters/value_labels.dart';

class AppSettingsPage extends ConsumerStatefulWidget {
  const AppSettingsPage({super.key});

  @override
  ConsumerState<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends ConsumerState<AppSettingsPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version}+${info.buildNumber}');
      }
    });
  }

  Future<void> _editTimeout() async {
    final l10n = AppLocalizations.of(context);
    final current =
        ref
            .read(appSettingsControllerProvider)
            .valueOrNull
            ?.requestTimeoutSeconds ??
        AppSettingsController.defaultRequestTimeoutSeconds;
    final controller = TextEditingController(text: '$current');
    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settings_request_timeout),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.action_cancel),
          ),
          FilledButton(
            onPressed: () {
              final seconds = int.tryParse(controller.text.trim());
              if (seconds == null || seconds < 5 || seconds > 300) {
                showErrorToast(
                  dialogContext,
                  FormatException(l10n.settings_request_timeout_invalid),
                );
                return;
              }
              Navigator.of(dialogContext).pop(seconds);
            },
            child: Text(l10n.action_save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    try {
      await ref
          .read(appSettingsControllerProvider.notifier)
          .setRequestTimeoutSeconds(value);
    } catch (error) {
      if (mounted) showErrorToast(context, error);
    }
  }

  Future<void> _editHeaders() async {
    final l10n = AppLocalizations.of(context);
    final current =
        ref.read(appSettingsControllerProvider).valueOrNull?.customHeaders ??
        const <String, String>{};
    final controller = TextEditingController(
      text: const JsonEncoder.withIndent('  ').convert(current),
    );
    final headers = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settings_custom_headers),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settings_custom_headers_hint,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              minLines: 4,
              maxLines: 10,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.action_cancel),
          ),
          FilledButton(
            onPressed: () {
              final parsed = _parseHeaders(controller.text);
              if (parsed == null) {
                showErrorToast(
                  dialogContext,
                  FormatException(l10n.settings_custom_headers_invalid),
                );
                return;
              }
              Navigator.of(dialogContext).pop(parsed);
            },
            child: Text(l10n.action_save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (headers == null || !mounted) return;
    try {
      await ref
          .read(appSettingsControllerProvider.notifier)
          .setCustomHeaders(headers);
    } catch (error) {
      if (mounted) showErrorToast(context, error);
    }
  }

  static Map<String, String>? _parseHeaders(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final result = <String, String>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is! String || value is! String) return null;
        result[key] = value;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = ref.watch(themeControllerProvider);
    final localeOption = ref.watch(localeControllerProvider);
    final settings = ref.watch(appSettingsControllerProvider).valueOrNull;
    final darkActive = Theme.of(context).brightness == Brightness.dark;
    final scrollableThemeTabs =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(1) > AppTokens.textScaleCompact;

    return Scaffold(
      appBar: AppBarLarge(title: l10n.settings_title),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.s16,
          0,
          AppTokens.s16,
          AppTokens.s40,
        ),
        children: [
          SectionHeader(title: l10n.settings_appearance),
          TonalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settings_theme_mode, style: AppTextStyles.bodyM),
                const SizedBox(height: AppTokens.s8),
                SegmentedTabs(
                  labels: [
                    l10n.common_systemDefault,
                    l10n.settings_appearance_modeLight,
                    l10n.settings_appearance_modeDark,
                  ],
                  selectedIndex: theme.mode.index,
                  scrollable: scrollableThemeTabs,
                  padding: EdgeInsets.zero,
                  onChanged: (index) => ref
                      .read(themeControllerProvider.notifier)
                      .setMode(AppThemeMode.values[index]),
                ),
                const SizedBox(height: AppTokens.s20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.settings_accent,
                        style: AppTextStyles.bodyM,
                      ),
                    ),
                    Text(
                      _accentLabel(l10n, theme.accent),
                      style: AppTextStyles.bodyS.copyWith(
                        color: context.scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.s8),
                Wrap(
                  spacing: AppTokens.s12,
                  runSpacing: AppTokens.s12,
                  children: [
                    for (final preset in AccentPreset.values)
                      _AccentSwatch(
                        color: preset.color,
                        label: _accentLabel(l10n, preset),
                        selected: theme.accent == preset,
                        onTap: () => ref
                            .read(themeControllerProvider.notifier)
                            .setAccent(preset),
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settings_dynamic_color),
                  subtitle: Text(
                    l10n.settings_dynamic_color_hint,
                    style: AppTextStyles.bodyS.copyWith(
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                  value: theme.dynamicColor,
                  onChanged: (value) => ref
                      .read(themeControllerProvider.notifier)
                      .setDynamicColor(value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settings_oled),
                  subtitle: Text(
                    l10n.settings_oled_hint,
                    style: AppTextStyles.bodyS.copyWith(
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                  value: theme.oled,
                  onChanged: darkActive
                      ? (value) => ref
                            .read(themeControllerProvider.notifier)
                            .setOled(value)
                      : null,
                ),
                const SizedBox(height: AppTokens.s8),
                Text(
                  '${l10n.settings_text_scale} ${theme.textScale.toStringAsFixed(2)}×',
                  style: AppTextStyles.bodyM,
                ),
                Slider(
                  value: theme.textScale,
                  min: 0.9,
                  max: 1.25,
                  divisions: 7,
                  label: '${theme.textScale.toStringAsFixed(2)}×',
                  onChanged: (value) => ref
                      .read(themeControllerProvider.notifier)
                      .setTextScale(value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s24),
          SectionHeader(title: l10n.settings_interaction),
          SplitListGroup(
            children: [
              SwitchListTile(
                title: Text(l10n.settings_haptics),
                value: settings?.hapticsEnabled ?? true,
                onChanged: (value) => ref
                    .read(appSettingsControllerProvider.notifier)
                    .setHapticsEnabled(value),
              ),
              SwitchListTile(
                title: Text(l10n.settings_list_animations),
                value: settings?.listAnimationsEnabled ?? true,
                onChanged: (value) => ref
                    .read(appSettingsControllerProvider.notifier)
                    .setListAnimationsEnabled(value),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s24),
          SectionHeader(title: l10n.settings_appLanguage),
          TonalCard(
            child: SegmentedTabs(
              labels: [
                l10n.common_systemDefault,
                l10n.settings_appLanguageZh,
                l10n.settings_appLanguageEn,
              ],
              selectedIndex: localeOption.index,
              scrollable: scrollableThemeTabs,
              padding: EdgeInsets.zero,
              onChanged: (index) => ref
                  .read(localeControllerProvider.notifier)
                  .setOption(AppLocaleOption.values[index]),
            ),
          ),
          const SizedBox(height: AppTokens.s24),
          SectionHeader(title: l10n.settings_security),
          SplitListGroup(
            children: [
              SwitchListTile(
                title: Text(l10n.settings_secure_screen),
                value: settings?.secureScreenEnabled ?? false,
                onChanged: (value) => ref
                    .read(appSettingsControllerProvider.notifier)
                    .setSecureScreenEnabled(value),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s24),
          SectionHeader(title: l10n.settings_network),
          SplitListGroup(
            children: [
              SplitListTile(
                leading: const Icon(TablerIcons.clock),
                title: l10n.settings_request_timeout,
                subtitle: l10n.settings_request_timeout_seconds(
                  settings?.requestTimeoutSeconds ??
                      AppSettingsController.defaultRequestTimeoutSeconds,
                ),
                trailing: const Icon(TablerIcons.chevron_right),
                onTap: _editTimeout,
              ),
              SplitListTile(
                leading: const Icon(TablerIcons.adjustments),
                title: l10n.settings_custom_headers,
                subtitle: (settings?.customHeaders.isEmpty ?? true)
                    ? l10n.settings_custom_headers_empty
                    : l10n.settings_custom_headers_count(
                        settings!.customHeaders.length,
                      ),
                trailing: const Icon(TablerIcons.chevron_right),
                onTap: _editHeaders,
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s24),
          SectionHeader(title: l10n.settings_about),
          SplitListGroup(
            children: [
              SplitListTile(
                leading: const Icon(TablerIcons.info_circle),
                title: l10n.settings_version,
                subtitle: displayValue(context, _version),
              ),
              SplitListTile(
                leading: const Icon(TablerIcons.license),
                title: l10n.settings_licenses,
                trailing: const Icon(TablerIcons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'OneDash',
                  applicationVersion: _version,
                ),
              ),
              SplitListTile(
                leading: const Icon(TablerIcons.shield_lock),
                title: l10n.settings_privacy,
                subtitle: 'GPL-3.0 · ${l10n.settings_localOnly}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _accentLabel(AppLocalizations l10n, AccentPreset preset) {
  return switch (preset) {
    AccentPreset.forest => l10n.settings_accent_forest,
    AccentPreset.ocean => l10n.settings_accent_ocean,
    AccentPreset.indigo => l10n.settings_accent_indigo,
    AccentPreset.violet => l10n.settings_accent_violet,
    AccentPreset.rose => l10n.settings_accent_rose,
    AccentPreset.amber => l10n.settings_accent_amber,
    AccentPreset.teal => l10n.settings_accent_teal,
    AccentPreset.graphite => l10n.settings_accent_graphite,
  };
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          child: SizedBox(
            width: AppTokens.minTapTarget,
            height: AppTokens.minTapTarget,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? context.scheme.onSurface
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Icon(TablerIcons.check, size: 20, color: checkColor)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
