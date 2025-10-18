import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import '../models/banknote_result.dart';
import '../utils/constants.dart';

class MlModelService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load the model
      _interpreter = await Interpreter.fromAsset(AppConstants.modelPath);

      // Load labels
      final labelsData = await rootBundle.loadString(AppConstants.labelsPath);
      _labels = labelsData
          .split('\n')
          .where((label) => label.isNotEmpty)
          .toList();

      _isInitialized = true;
    } catch (e) {
      // If model doesn't exist, we'll use mock predictions
      _labels = AppConstants.uzsdenominations;
      _isInitialized =
          true; // Set to true to allow the app to run without model
    }
  }

  Future<BanknoteResult?> detectBanknote(CameraImage image) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // Convert CameraImage to image format suitable for the model
      final inputImage = _convertCameraImage(image);

      if (inputImage == null) return null;

      // Preprocess image
      final input = _preprocessImage(inputImage);

      // Run inference
      final output = _runInference(input);

      // Post-process output
      return _postprocessOutput(output);
    } catch (e) {
      // Return null on error
      return null;
    }
  }

  img.Image? _convertCameraImage(CameraImage image) {
    try {
      if (Platform.isAndroid) {
        // NV21 format (Android)
        return _convertNV21(image);
      } else {
        // BGRA8888 format (iOS)
        return _convertBGRA8888(image);
      }
    } catch (e) {
      return null;
    }
  }

  img.Image? _convertNV21(CameraImage image) {
    final width = image.width;
    final height = image.height;

    final yPlane = image.planes[0];
    final uvPlane = image.planes[1];

    final imgData = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * uvPlane.bytesPerRow + (x ~/ 2) * 2;

        final yValue = yPlane.bytes[yIndex];
        final uValue = uvPlane.bytes[uvIndex];
        final vValue = uvPlane.bytes[uvIndex + 1];

        // YUV to RGB conversion
        final r = (yValue + 1.370705 * (vValue - 128)).clamp(0, 255).toInt();
        final g =
            (yValue - 0.337633 * (uValue - 128) - 0.698001 * (vValue - 128))
                .clamp(0, 255)
                .toInt();
        final b = (yValue + 1.732446 * (uValue - 128)).clamp(0, 255).toInt();

        imgData.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    return imgData;
  }

  img.Image _convertBGRA8888(CameraImage image) {
    final width = image.width;
    final height = image.height;

    return img.Image.fromBytes(
      width: width,
      height: height,
      bytes: image.planes[0].bytes.buffer,
      order: img.ChannelOrder.bgra,
    );
  }

  List<List<List<List<double>>>> _preprocessImage(img.Image image) {
    // Resize image to model input size (typically 224x224 for MobileNet)
    const inputSize = 224;
    final resizedImage = img.copyResize(
      image,
      width: inputSize,
      height: inputSize,
    );

    // Normalize pixel values to [0, 1]
    final input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    );

    return input;
  }

  List<double> _runInference(List<List<List<List<double>>>> input) {
    if (_interpreter == null) {
      // Return mock predictions if no model loaded
      return _getMockPrediction();
    }

    // Output shape: [1, num_classes]
    final output = List.filled(
      _labels.length,
      0.0,
    ).reshape([1, _labels.length]);

    _interpreter!.run(input, output);

    return output[0] as List<double>;
  }

  List<double> _getMockPrediction() {
    // For demonstration purposes, return random confidence for first denomination
    return List.generate(_labels.length, (index) {
      if (index == 0) return 0.85; // High confidence for first label
      return 0.05; // Low confidence for others
    });
  }

  BanknoteResult? _postprocessOutput(List<double> output) {
    // Find class with highest confidence
    double maxConfidence = 0.0;
    int maxIndex = 0;

    for (int i = 0; i < output.length; i++) {
      if (output[i] > maxConfidence) {
        maxConfidence = output[i];
        maxIndex = i;
      }
    }

    // Check if confidence meets threshold
    if (maxConfidence < AppConstants.confidenceThreshold) {
      return null;
    }

    // Create result
    return BanknoteResult(
      denomination: _labels[maxIndex],
      currency: AppConstants.defaultCurrency,
      confidence: maxConfidence,
      timestamp: DateTime.now(),
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}
