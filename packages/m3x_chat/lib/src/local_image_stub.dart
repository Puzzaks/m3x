import 'package:flutter/widgets.dart';

/// Web/non-IO stub: local filesystem image paths are unavailable on platforms
/// without `dart:io`.
bool localImageFileExistsSync(String path) => false;

/// Web/non-IO stub: returns `null` since `Image.file` is unsupported without
/// `dart:io`.
Widget? buildLocalImageWidget(
  String path, {
  required BoxFit fit,
  double? height,
}) =>
    null;
