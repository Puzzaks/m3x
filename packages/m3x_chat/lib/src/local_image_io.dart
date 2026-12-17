import 'dart:io';

import 'package:flutter/widgets.dart';

/// Checks whether the local image file at [path] exists on disk.
///
/// Returns `false` if any filesystem error occurs.
bool localImageFileExistsSync(String path) {
  try {
    return File(path).existsSync();
  } catch (_) {
    return false;
  }
}

/// Builds an [Image.file] widget for the local file at [path].
Widget? buildLocalImageWidget(
  String path, {
  required BoxFit fit,
  double? height,
}) {
  return Image.file(
    File(path),
    fit: fit,
    height: height,
  );
}
