import 'dart:io';
import 'package:dog_life_backend/dog_life_backend.dart';

Future main(List<String> args) async {
  final app = Application<DogLifeBackendChannel>()
    ..options.configurationFilePath = "config.yaml";

  app.options.port = int.tryParse(Platform.environment['PORT'] ?? '8889') ?? 8889;

  final isolates = int.tryParse(Platform.environment['CONDUIT_ISOLATES'] ?? '1') ?? 1;
  await app.start(numberOfInstances: isolates);

  print('Server started on port: ${app.options.port}, isolates: $isolates');
}
