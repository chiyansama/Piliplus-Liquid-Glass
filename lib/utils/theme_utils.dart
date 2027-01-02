import 'dart:io' show Platform;

import 'package:PiliPlus/common/widgets/capsule_tab_indicator.dart';
import 'package:PiliPlus/common/widgets/glass_panel.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

class ThemeExt extends ThemeExtension<ThemeExt> {
  final FontWeight bold;

  const ThemeExt({this.bold = .bold});

  @override
  ThemeExt copyWith({FontWeight? bold}) {
    return ThemeExt(bold: bold ?? this.bold);
  }

  @override
  ThemeExt lerp(ThemeExtension<ThemeExt>? other, double t) {
    if (other is! ThemeExt) return this;

    return ThemeExt(bold: bold);
  }
}

abstract final class ThemeUtils {
  static late ThemeData lightTheme;

  static late ThemeData darkTheme;

  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    final fontWeight = Pref.appFontWeight;
    final customFont = FontUtils.fontFamily;
    // TODO: remove in next flutter stable
    // https://github.com/flutter/flutter/issues/196630
    // On iOS, leaving fontFamily null resolves Material 3's 'CupertinoSystemText',
    // which CoreText does not recognize and falls back through Helvetica per CJK
    // character (~138x slower TextPainter.layout() on iOS 27.2.1, causing 80-220ms
    // flushLayout() stalls during scrolling). Defaulting to 'PingFang SC' with
    // native CJK fallbacks avoids CoreText fallback while preserving iOS typography.
    final fontFamily = customFont ?? (Platform.isIOS ? 'PingFang SC' : null);
    final fontFamilyFallback = Platform.isIOS
        ? (customFont != null
              ? const [
                  'PingFang SC',
                  'PingFang TC',
                  'PingFang HK',
                  '.AppleSystemUIFont',
                ]
              : const ['PingFang TC', 'PingFang HK', '.AppleSystemUIFont'])
        : null;

    TextTheme? textTheme;
    // iOS 的中文排版不加字距；MD3 默认的正字距看起来很“安卓”
    if (fontWeight != .normal || Platform.isIOS) {
      final textStyle = TextStyle(
        fontWeight: fontWeight == .normal ? null : fontWeight,
        letterSpacing: Platform.isIOS ? 0 : null,
      );
      textTheme = TextTheme(
        displayLarge: textStyle,
        displayMedium: textStyle,
        displaySmall: textStyle,
        headlineLarge: textStyle,
        headlineMedium: textStyle,
        headlineSmall: textStyle,
        titleLarge: textStyle,
        titleMedium: textStyle,
        titleSmall: textStyle,
        bodyLarge: textStyle,
        bodyMedium: textStyle,
        bodySmall: textStyle,
        labelLarge: textStyle,
        labelMedium: textStyle,
        labelSmall: textStyle,
      );
    }

    // iOS 上按苹果的观感：连续圆角、无水波纹、圆形勾选框
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    final appleStyle = isIOS && Pref.appleColors;
    if (appleStyle) {
      colorScheme = _appleColorScheme(colorScheme, isDark);
    }
    // 深色模式下浮层用比背景亮一级的灰
    final overlayColor = appleStyle && isDark
        ? colorScheme.surfaceContainer
        : colorScheme.surface;

    final theme = ThemeData(
      splashFactory: isIOS ? NoSplash.splashFactory : null,
      checkboxTheme: isIOS
          ? const CheckboxThemeData(shape: CircleBorder())
          : null,
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
        centerTitle: appleStyle,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        titleTextStyle: TextStyle(
          fontSize: isIOS ? 17 : 16,
          fontWeight: isIOS && fontWeight == .normal ? .w600 : fontWeight,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: colorScheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        surfaceTintColor: isDark ? colorScheme.surfaceContainerHighest : null,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: isIOS ? SnackBarBehavior.floating : null,
        shape: isIOS
            ? const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(22)),
              )
            : null,
        elevation: 20,
        actionTextColor: colorScheme.primary,
        closeIconColor: colorScheme.secondary,
        backgroundColor: colorScheme.secondaryContainer,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: fontWeight,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        shape: isIOS
            ? const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              )
            : null,
        surfaceTintColor: isDark ? colorScheme.surfaceContainerHighest : null,
      ),
      // iOS 细分隔线
      dividerTheme: isIOS
          ? DividerThemeData(
              thickness: 0.5,
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            )
          : null,
      cardTheme: CardThemeData(
        shape: isIOS
            // 信息流里卡片很多，用普通圆角裁剪，开销更低
            ? const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              )
            : null,
        elevation: isIOS ? 0 : 1,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        surfaceTintColor: isDark ? colorScheme.onSurfaceVariant : null,
      ),
      progressIndicatorTheme: isDark
          ? ProgressIndicatorThemeData(
              // ignore: deprecated_member_use
              year2023: false,
              refreshBackgroundColor: colorScheme.onInverseSurface,
            )
          // ignore: deprecated_member_use
          : const ProgressIndicatorThemeData(year2023: false),
      dialogTheme: DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: isIOS ? 17 : 18,
          fontWeight: isIOS && fontWeight == .normal ? .w600 : fontWeight,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          color: colorScheme.onSurface,
        ),
        backgroundColor: overlayColor,
        barrierColor: isIOS ? kGlassBarrierColor : null,
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
        shape: isIOS
            ? const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(30)),
              )
            : null,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: overlayColor,
        modalBarrierColor: isIOS ? kGlassBarrierColor : null,
        shape: isIOS
            ? const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              )
            : const RoundedRectangleBorder(
                borderRadius: Style.bottomSheetRadius,
              ),
      ),
      tabBarTheme: isIOS
          ? TabBarThemeData(
              indicator: CapsuleTabIndicator(
                color: colorScheme.primary.withValues(alpha: 0.12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              splashBorderRadius: const BorderRadius.all(Radius.circular(18)),
            )
          : null,
      sliderTheme: isIOS
          ? _appleSliderTheme(colorScheme)
          // ignore: deprecated_member_use
          : const SliderThemeData(year2023: false),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: 14,
          color: Colors.white,
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: fontWeight,
        ),
        decoration: const BoxDecoration(
          color: Color(0xE6616161), // Colors.grey[700]!.withValues(alpha: 0.9)
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        selectionHandleColor: colorScheme.primary,
      ),
      switchTheme: appleStyle ? _appleSwitchTheme(isDark) : const SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbIcon: WidgetStateProperty<Icon?>.fromMap(
          <WidgetStatesConstraint, Icon?>{
            WidgetState.selected: Icon(Icons.done),
            WidgetState.any: null,
          },
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      listTileTheme: const ListTileThemeData(controlAffinity: .leading),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          shadowColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
        },
      ),
      extensions: [
        fontWeight == .normal ? const ThemeExt() : ThemeExt(bold: fontWeight),
      ],
    );
    // 苹果配色本身就是纯黑底，再压暗会让分组卡片和背景糊在一起
    if (isDark && Pref.isPureBlackTheme && !appleStyle) {
      return darkenTheme(theme);
    }
    return theme;
  }

  /// iOS 系统配色
  static ColorScheme _appleColorScheme(ColorScheme base, bool isDark) {
    Color pick(int light, int dark) => Color(isDark ? dark : light);
    final blue = pick(0xFF007AFF, 0xFF0A84FF);
    final label = pick(0xFF000000, 0xFFFFFFFF);
    return base.copyWith(
      primary: blue,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: pick(0xFFD6E9FF, 0xFF0A3766),
      onPrimaryContainer: pick(0xFF00356E, 0xFFD6E9FF),
      secondary: blue,
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: pick(0xFFE9E9EB, 0xFF2C2C2E),
      onSecondaryContainer: label,
      error: pick(0xFFFF3B30, 0xFFFF453A),
      surface: pick(0xFFFFFFFF, 0xFF000000),
      onSurface: label,
      onSurfaceVariant: pick(0xFF48484A, 0xFFD1D1D6),
      surfaceContainerLowest: pick(0xFFFFFFFF, 0xFF000000),
      surfaceContainerLow: pick(0xFFF9F9FB, 0xFF141416),
      surfaceContainer: pick(0xFFF2F2F7, 0xFF1C1C1E),
      surfaceContainerHigh: pick(0xFFECECF1, 0xFF242426),
      surfaceContainerHighest: pick(0xFFE5E5EA, 0xFF2C2C2E),
      outline: pick(0xFF636366, 0xFFAEAEB2),
      outlineVariant: pick(0xFFD1D1D6, 0xFF38383A),
      surfaceTint: const Color(0x00000000),
      // 下面这些也要覆盖，否则会露出应用主题色（如全屏播放器进度条）
      inversePrimary: pick(0xFF0A84FF, 0xFF007AFF),
      inverseSurface: pick(0xFF2C2C2E, 0xFFF2F2F7),
      onInverseSurface: pick(0xFFF2F2F7, 0xFF1C1C1E),
      tertiary: blue,
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: pick(0xFFD6E9FF, 0xFF0A3766),
      onTertiaryContainer: pick(0xFF00356E, 0xFFD6E9FF),
      errorContainer: pick(0xFFFFDAD6, 0xFF5C1512),
      onErrorContainer: pick(0xFF8A0F08, 0xFFFFDAD6),
      surfaceDim: pick(0xFFE5E5EA, 0xFF000000),
      surfaceBright: pick(0xFFFFFFFF, 0xFF2C2C2E),
      primaryFixed: const Color(0xFFD6E9FF),
      primaryFixedDim: const Color(0xFFA8D1FF),
      onPrimaryFixed: const Color(0xFF001B3D),
      onPrimaryFixedVariant: const Color(0xFF00458C),
      secondaryFixed: const Color(0xFFD6E9FF),
      secondaryFixedDim: const Color(0xFFA8D1FF),
      onSecondaryFixed: const Color(0xFF001B3D),
      onSecondaryFixedVariant: const Color(0xFF00458C),
      tertiaryFixed: const Color(0xFFD6E9FF),
      tertiaryFixedDim: const Color(0xFFA8D1FF),
      onTertiaryFixed: const Color(0xFF001B3D),
      onTertiaryFixedVariant: const Color(0xFF00458C),
    );
  }

  /// iOS 样式滑块：细轨道、带阴影的白色圆钮
  static SliderThemeData _appleSliderTheme(ColorScheme colorScheme) {
    return SliderThemeData(
      // ignore: deprecated_member_use
      year2023: false,
      trackHeight: 4,
      trackGap: 0,
      trackShape: const RoundedRectSliderTrackShape(),
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: colorScheme.surfaceContainerHighest,
      thumbColor: const Color(0xFFFFFFFF),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 12,
        elevation: 4,
        pressedElevation: 6,
      ),
      overlayShape: SliderComponentShape.noOverlay,
    );
  }

  /// iOS 样式开关：绿色轨道、白色圆钮
  static SwitchThemeData _appleSwitchTheme(bool isDark) {
    return SwitchThemeData(
      padding: .zero,
      materialTapTargetSize: .shrinkWrap,
      thumbColor: const WidgetStatePropertyAll(Color(0xFFFFFFFF)),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Color(isDark ? 0xFF30D158 : 0xFF34C759)
            : Color(isDark ? 0xFF39393D : 0xFFE9E9EA),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Color(0x00000000)),
      // 透明图标让关闭状态的圆钮和开启时一样大
      thumbIcon: const WidgetStatePropertyAll(
        Icon(Icons.circle, color: Color(0x00000000)),
      ),
    );
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final color = colorScheme.surfaceContainerHighest.darken(0.7);
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: colorScheme.surfaceContainer.darken(0.75),
      ),
      dialogTheme: theme.dialogTheme.copyWith(backgroundColor: color),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: color,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(color: color),
      colorScheme: colorScheme.copyWith(
        primary: colorScheme.primary.darken(0.1),
        onPrimary: colorScheme.onPrimary.darken(0.1),
        primaryContainer: colorScheme.primaryContainer.darken(0.1),
        onPrimaryContainer: colorScheme.onPrimaryContainer.darken(0.1),
        inversePrimary: colorScheme.inversePrimary.darken(0.1),
        secondary: colorScheme.secondary.darken(0.05),
        onSecondary: colorScheme.onSecondary.darken(0.05),
        secondaryContainer: colorScheme.secondaryContainer.darken(0.05),
        onSecondaryContainer: colorScheme.onSecondaryContainer.darken(0.05),
        error: colorScheme.error.darken(0.05),
        surface: Colors.black,
        onSurface: colorScheme.onSurface.darken(0.15),
        surfaceTint: colorScheme.surfaceTint.darken(),
        inverseSurface: colorScheme.inverseSurface.darken(),
        onInverseSurface: colorScheme.onInverseSurface.darken(),
        surfaceContainer: colorScheme.surfaceContainer.darken(),
        surfaceContainerHigh: colorScheme.surfaceContainerHigh.darken(),
        surfaceContainerHighest: colorScheme.surfaceContainerHighest.darken(
          0.4,
        ),
      ),
    );
  }
}
