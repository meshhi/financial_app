import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String directory) sync* {
  final root = Directory(directory);
  if (!root.existsSync()) return;
  for (final entity in root.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      yield entity;
    }
  }
}

String _normalize(String path) => path.replaceAll('\\', '/');

void main() {
  test('package:fl_chart встречается только в charts/internal', () {
    final offenders = <String>[];
    for (final file in _dartFiles('lib')) {
      if (!file.readAsStringSync().contains('package:fl_chart')) continue;
      final path = _normalize(file.path);
      if (!path.startsWith('lib/design_system/charts/internal/')) {
        offenders.add(path);
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'fl_chart разрешён только во внутренних адаптерах',
    );
  });

  test('lib/app не импортирует демонстрацию из development/', () {
    final offenders = <String>[];
    for (final file in _dartFiles('lib/app')) {
      if (file.readAsStringSync().contains('development/')) {
        offenders.add(_normalize(file.path));
      }
    }

    expect(offenders, isEmpty);
  });

  test('router.dart не содержит маршрута демонстрации', () {
    final router = File('lib/app/router.dart').readAsStringSync();
    expect(router.contains('development'), isFalse);
    expect(router.contains('chart_gallery'), isFalse);
  });
}
