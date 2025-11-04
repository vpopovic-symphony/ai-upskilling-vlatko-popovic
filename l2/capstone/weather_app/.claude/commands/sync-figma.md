---
name: Figma Design System (MCP)
description: Pull design tokens from Figma using MCP and generate Flutter resources (colors, typography, spacing, icons)
version: 2.0.0
---

# Figma Design System - Direct Integration (MCP)

Use your existing Figma MCP connection to pull design tokens and auto-generate Flutter resource files.

## Prerequisites

✅ Figma MCP already connected (you have this)
✅ Figma file with organized tokens:
- `Colors/` collection with color styles
- `Typography/` collection with text styles
- `Spacing/` variables (XS, S, M, L, XL, XXL)
- `Icons/` component set

## Quick Setup

### Step 1: Get Figma File Data

Use Claude to query your Figma MCP:

```
Use your Figma MCP to get all color styles from my design file.
Return the full style data as JSON.
```

**Sample Response:**
```json
{
  "colors": {
    "primary": {"hex": "FF6B5FFF", "name": "Primary"},
    "primaryLight": {"hex": "FF8B7FFF", "name": "Primary/Light"},
    "error": {"hex": "FFE63946", "name": "Error"},
    "success": {"hex": "FF2A9D8F", "name": "Success"}
  }
}
```

### Step 2: Generate AppColors.dart

```dart
// presentation/resources/colors/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primary = Color(0xFF6B5FFF);
  static const Color primaryLight = Color(0xFF8B7FFF);
  static const Color primaryDark = Color(0xFF4B3FFF);

  // Semantic
  static const Color error = Color(0xFFE63946);
  static const Color success = Color(0xFF2A9D8F);
  static const Color warning = Color(0xFFF4A261);

  // Neutral
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8F9FA);
  static const Color onSurface = Color(0xFF1F2937);
  static const Color onSurfaceLight = Color(0xFF6B7280);
  static const Color onSurfaceLighter = Color(0xFF9CA3AF);
  static const Color onSurfaceLightest = Color(0xFFE5E7EB);
}
```

### Step 3: Get Typography Styles

```
Use Figma MCP to get all text styles from my design file.
Include font family, size, weight, line height for each.
```

**Generate AppTextStyles.dart:**

```dart
// presentation/resources/typography/app_text_styles.dart
import 'package:flutter/material.dart';

class AppTextStyles {
  // Headings
  static const TextStyle heading1 = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle heading3 = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  // Body
  static const TextStyle bodyText = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.5,
  );

  static const TextStyle bodyTextSmall = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
  );

  // Caption
  static const TextStyle caption = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    height: 1.33,
  );
}
```

### Step 4: Get Spacing Variables

```
Use Figma MCP to get all spacing variables (XS, S, M, L, XL, XXL).
Return the numeric pixel values.
```

**Generate AppDimens.dart:**

```dart
// presentation/resources/dimens/app_dimens.dart

class AppDimens {
  // Semantic spacing scale
  static const double spacingXS = 4;      // Extra small
  static const double spacingS = 8;       // Small
  static const double spacingM = 16;      // Medium
  static const double spacingL = 24;      // Large
  static const double spacingXL = 32;     // Extra large
  static const double spacingXXL = 48;    // Extra extra large

  // Icon sizes
  static const double iconSizeXS = 12;
  static const double iconSizeS = 16;
  static const double iconSizeM = 24;
  static const double iconSizeL = 32;
  static const double iconSizeXL = 48;

  // Button sizes
  static const double buttonHeightS = 32;
  static const double buttonHeightM = 44;
  static const double buttonHeightL = 56;

  // Radius
  static const double radiusXS = 2;
  static const double radiusS = 4;
  static const double radiusM = 8;
  static const double radiusL = 12;
  static const double radiusXL = 16;
}
```

### Step 5: Export Icons as SVGs

```
Use Figma MCP to export all icons from the Icons/ component set as SVG files.
Download them to assets/icons/ directory.
Structure: assets/icons/[category]/[icon-name].svg
```

**Generate AppIcons.dart:**

```dart
// presentation/resources/icons/app_icons.dart

class AppIcons {
  // Navigation
  static const String iconHome = 'assets/icons/navigation/home.svg';
  static const String iconSettings = 'assets/icons/navigation/settings.svg';
  static const String iconProfile = 'assets/icons/navigation/profile.svg';

  // Action
  static const String iconAdd = 'assets/icons/action/add.svg';
  static const String iconDelete = 'assets/icons/action/delete.svg';
  static const String iconEdit = 'assets/icons/action/edit.svg';
  static const String iconSave = 'assets/icons/action/save.svg';
  static const String iconCancel = 'assets/icons/action/cancel.svg';

  // Common
  static const String iconMenu = 'assets/icons/common/menu.svg';
  static const String iconSearch = 'assets/icons/common/search.svg';
  static const String iconClose = 'assets/icons/common/close.svg';
  static const String iconCheck = 'assets/icons/common/check.svg';
  static const String iconError = 'assets/icons/common/error.svg';
  static const String iconWarning = 'assets/icons/common/warning.svg';
  static const String iconInfo = 'assets/icons/common/info.svg';
}
```

## pubspec.yaml Configuration

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_svg: ^2.0.0

flutter:
  assets:
    - assets/icons/
    - assets/icons/navigation/
    - assets/icons/action/
    - assets/icons/common/
```

## Usage in Widgets

```dart
import 'package:flutter_svg/flutter_svg.dart';
import 'presentation/resources/colors/app_colors.dart';
import 'presentation/resources/dimens/app_dimens.dart';
import 'presentation/resources/icons/app_icons.dart';
import 'presentation/resources/typography/app_text_styles.dart';

// ✅ Using synced resources
Container(
  color: AppColors.primary,
  padding: EdgeInsets.all(AppDimens.spacingM),
  child: Text(
    'Add Item',
    style: AppTextStyles.heading3,
  ),
)

// ✅ With SVG icons
IconButton(
  icon: SvgPicture.asset(
    AppIcons.iconAdd,
    width: AppDimens.iconSizeM,
    height: AppDimens.iconSizeM,
    colorFilter: const ColorFilter.mode(
      AppColors.primary,
      BlendMode.srcIn,
    ),
  ),
  onPressed: () => _addItem(),
)

// ✅ Consistent spacing throughout
Card(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppDimens.radiusL),
  ),
  child: Padding(
    padding: EdgeInsets.all(AppDimens.spacingM),
    child: Column(
      spacing: AppDimens.spacingS,
      children: [
        Text('Title', style: AppTextStyles.heading2),
        Text('Description', style: AppTextStyles.bodyText),
      ],
    ),
  ),
)
```

## Workflow Summary

1. **Pull from Figma (via MCP)**
   - Get color styles → Copy hex values
   - Get typography styles → Copy font data
   - Get spacing variables → Copy numeric values
   - Export icons → Download SVGs to `assets/icons/`

2. **Generate Resource Files**
   - Create `AppColors.dart` with color constants
   - Create `AppTextStyles.dart` with TextStyle definitions
   - Create `AppDimens.dart` with spacing/size constants
   - Create `AppIcons.dart` with SVG asset paths

3. **Use in Widgets**
   - Import resource classes
   - Use constants (AppColors.primary, AppDimens.spacingM, etc.)
   - No hardcoding, all centralized

4. **Update Design**
   - Change in Figma
   - Re-pull via MCP
   - Update resource files
   - All widgets update automatically

## Checklist

- ✅ Figma file organized (Colors/, Typography/, Spacing/, Icons/)
- ✅ MCP connection works (test with simple query)
- ✅ Pull all color styles from Figma
- ✅ Pull all typography styles from Figma
- ✅ Pull all spacing variables from Figma
- ✅ Export all icons as SVGs
- ✅ Create `presentation/resources/colors/app_colors.dart`
- ✅ Create `presentation/resources/typography/app_text_styles.dart`
- ✅ Create `presentation/resources/dimens/app_dimens.dart`
- ✅ Create `presentation/resources/icons/app_icons.dart`
- ✅ Add `flutter_svg: ^2.0.0` to pubspec.yaml
- ✅ Configure assets in pubspec.yaml
- ✅ Run `flutter pub get`
- ✅ Verify all resource files generate without errors

## Benefits

✅ **Zero Manual Code** - Only copy/paste from MCP
✅ **Single Source of Truth** - Figma is the design system
✅ **Fast Updates** - Change in Figma, pull with MCP, update files
✅ **Team Aligned** - Everyone uses same colors/typography/spacing
✅ **Type Safe** - All resources are constants, no magic strings
✅ **Scalable** - Add new tokens in Figma, they auto-appear in Flutter

## Common MCP Queries

**Get all colors:**
```
Query my Figma design file and return all color styles with hex values
Format: {colorName: hexValue}
```

**Get all typography:**
```
Query my Figma design file and return all text styles with:
- Font family
- Font size
- Font weight
- Line height
Format: {styleName: {family, size, weight, height}}
```

**Get all spacing:**
```
Query my Figma design file and return all spacing variables
Format: {spacingName: pixelValue}
```

**Export all icons:**
```
Export all icon components from my Figma Icons/ set as SVGs
Download to: assets/icons/[category]/[icon-name].svg
Return: list of exported files
```
