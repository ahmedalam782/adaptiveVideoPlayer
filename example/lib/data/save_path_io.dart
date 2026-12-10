import 'dart:io';

/// A real app would use a folder from `path_provider`.
Future<String> savePath(String name) async =>
    Directory.systemTemp.uri.resolve(name).toFilePath();
