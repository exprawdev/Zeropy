
import 'package:flutter/widgets.dart';

import 'app_dimensions.dart';

class AppSpacing {
  AppSpacing._();

  // Vertical Spacing
  static const SizedBox vertical2 = SizedBox(height: 2);
  static const SizedBox vertical4 = SizedBox(height: 4);
  static const SizedBox vertical8 = SizedBox(height: 8);
  static const SizedBox vertical12 = SizedBox(height: 12);
  static const SizedBox vertical16 = SizedBox(height: 16);
  static const SizedBox vertical20 = SizedBox(height: 20);
  static const SizedBox vertical24 = SizedBox(height: 24);
  static const SizedBox vertical32 = SizedBox(height: 32);
  static const SizedBox vertical40 = SizedBox(height: 40);

  // Horizontal Spacing
  static const SizedBox horizontal4 = SizedBox(width: 4);
  static const SizedBox horizontal8 = SizedBox(width: 8);
  static const SizedBox horizontal12 = SizedBox(width: 12);
  static const SizedBox horizontal16 = SizedBox(width: 16);
  static const SizedBox horizontal20 = SizedBox(width: 20);
  static const SizedBox horizontal24 = SizedBox(width: 24);

  // Standard Padding
  static const EdgeInsets pagePadding = EdgeInsets.all(
    AppDimensions.mobileContentPadding,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(
    AppDimensions.spacing16,
  );

  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    vertical: AppDimensions.spacing12,
  );

  static const EdgeInsets horizontalPagePadding = EdgeInsets.symmetric(
    horizontal: AppDimensions.mobileContentPadding,
  );

  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: AppDimensions.spacing20,
    vertical: AppDimensions.spacing12,
  );
}
