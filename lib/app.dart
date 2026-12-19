import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';

import 'core/localization/generated/app_localizations.dart';
import 'core/localization/locale_controller.dart';
import 'core/platform/secure_screen.dart';
import 'core/motion/list_animation_scope.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/tokens.dart';
import 'core/theme/theme_controller.dart';
import 'presentation/features/settings/providers/app_settings_provider.dart';

class OneDashApp extends ConsumerStatefulWidget {
  const OneDashApp({super.key});

  @override
  ConsumerState<OneDashApp> createState() => _OneDashAppState();
}

class _OneDashAppState extends ConsumerState<OneDashApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final enabled = ref
          .read(appSettingsControllerProvider)
          .valueOrNull
          ?.secureScreenEnabled;
      if (enabled != null) unawaited(setSecureScreen(enabled));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeControllerProvider);
    final localeOption = ref.watch(localeControllerProvider);
    final listAnimations = ref.watch(
      appSettingsControllerProvider.select(
        (value) => value.valueOrNull?.listAnimationsEnabled ?? true,
      ),
    );
    final systemReduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ??
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
    ref.listen(
      appSettingsControllerProvider.select(
        (value) => value.valueOrNull?.secureScreenEnabled,
      ),
      (_, enabled) {
        if (enabled != null) unawaited(setSecureScreen(enabled));
      },
    );

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return ToastificationWrapper(
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) =>
                AppLocalizations.of(context).app_title,
            title: 'OneDash',
            theme: AppTheme.build(
              Brightness.light,
              dynamicScheme: theme.dynamicColor ? lightDynamic : null,
              seedColor: seedOf(theme),
              schemeVariant: theme.accent.schemeVariant,
            ),
            darkTheme: AppTheme.build(
              Brightness.dark,
              dynamicScheme: theme.dynamicColor ? darkDynamic : null,
              seedColor: seedOf(theme),
              schemeVariant: theme.accent.schemeVariant,
              oled: theme.oled,
            ),
            themeMode: theme.mode.themeMode,
            themeAnimationDuration: listAnimations && !systemReduceMotion
                ? AppTokens.dPage
                : Duration.zero,
            themeAnimationCurve: AppTokens.curveBase,
            routerConfig: appRouter,
            locale: localeOption.toLocale(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            builder: (context, child) {
              final systemScale = MediaQuery.textScalerOf(context).scale(1);
              final scale = (systemScale * theme.textScale).clamp(0.85, 1.5);
              final reduceMotion = MediaQuery.disableAnimationsOf(context);
              return ListAnimationScope(
                enabled: listAnimations && !reduceMotion,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                    disableAnimations: reduceMotion,
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
