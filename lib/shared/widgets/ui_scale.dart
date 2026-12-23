import 'package:flutter/widgets.dart';

/// Enlarges fixed-size controls on tablets.
double uiScaleOf(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600 ? 1.4 : 1;
