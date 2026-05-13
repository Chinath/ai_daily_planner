import 'package:flutter/widgets.dart';

class Responsive {
  const Responsive._();

  static bool isCompact(BuildContext context) {
    return MediaQuery.sizeOf(context).width < 600;
  }

  static int columnsFor(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1000) return 4;
    if (width >= 700) return 3;
    return 2;
  }

  static double pageMaxWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 900 ? 900 : double.infinity;
  }
}
