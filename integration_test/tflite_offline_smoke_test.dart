import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled plant model loads and infers offline', (tester) async {
    const asset = 'assets/models/plant_nonplant_classifier.tflite';
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    if (!manifest.listAssets().contains(asset)) {
      markTestSkipped(
        'Plant model asset is not available; Android inference is unverified.',
      );
    }

    final interpreter = await Interpreter.fromAsset(asset);
    try {
      final inputs = interpreter.getInputTensors();
      final outputs = interpreter.getOutputTensors();
      expect(inputs, hasLength(1));
      expect(outputs, hasLength(1));
      expect(inputs.single.shape, [1, 224, 224, 3]);
      expect(inputs.single.type, TensorType.float32);
      expect(outputs.single.shape, [1, 2]);
      expect(outputs.single.type, TensorType.float32);

      final input = Float32List(224 * 224 * 3);
      final inputBytes = input.buffer.asUint8List();
      inputs.single.data = inputBytes;
      interpreter.invoke();

      final outputBytes = outputs.single.data;
      final output = ByteData.sublistView(outputBytes);
      final nonPlant = output.getFloat32(0, Endian.little);
      final plant = output.getFloat32(4, Endian.little);
      expect(nonPlant.isFinite && plant.isFinite, isTrue);
      expect(nonPlant, inInclusiveRange(0, 1));
      expect(plant, inInclusiveRange(0, 1));
      expect(nonPlant + plant, closeTo(1, 0.02));
    } finally {
      interpreter.close();
    }
  });
}
