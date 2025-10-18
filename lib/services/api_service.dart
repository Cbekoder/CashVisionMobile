import 'package:dio/dio.dart';
import '../models/banknote_result.dart';

class ApiService {
  static const String baseUrl = 'http://172.20.10.8:8000';
  static const String recognizeEndpoint = '/recognize/';

  // Timeout configurations
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  late final Dio _dio;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize Dio with optimizations
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: {'accept': 'text/plain'},
        // Validate status codes
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    // Add logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false, // Don't log image data
        responseBody: true,
        error: true,
        logPrint: (obj) => print('[API] $obj'),
      ),
    );

    _isInitialized = true;
  }

  /// Sends an image to the API for banknote recognition
  /// Returns BanknoteResult with the detected denomination
  Future<BanknoteResult?> recognizeBanknote(String imagePath) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // Create form data with the image
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: 'banknote.png',
          contentType: DioMediaType('image', 'png'),
        ),
      });

      // Send POST request
      final response = await _dio.post(
        recognizeEndpoint,
        data: formData,
        options: Options(
          responseType: ResponseType.plain,
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 200) {
        final responseText = response.data.toString().trim();
        print('[API] Response: $responseText');

        return _parseApiResponse(responseText);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'API returned status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('[API] Error: ${e.message}');

      // Handle different error types
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your network.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception('Cannot connect to server. Please check API server.');
      } else {
        throw Exception('Request failed: ${e.message}');
      }
    } catch (e) {
      print('[API] Unexpected error: $e');
      rethrow;
    }
  }

  /// Parses the API response text (e.g., "5000_Sum") into BanknoteResult
  BanknoteResult? _parseApiResponse(String responseText) {
    try {
      // Expected format: "2000_Sum", "5000_Sum", "10000_Sum", "20000_Sum", "50000_Sum", "100000_Sum"
      // Remove "_Sum" suffix and extract denomination
      final parts = responseText.split('_');

      if (parts.isEmpty) {
        return null;
      }

      final denomination = parts[0];

      // Validate denomination
      if (!_isValidDenomination(denomination)) {
        return null;
      }

      return BanknoteResult(
        denomination: denomination,
        currency: 'UZS',
        confidence: 1.0, // API doesn't return confidence, so we set it to 1.0
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('[API] Parse error: $e');
      return null;
    }
  }

  /// Validates if the denomination is one of the expected values
  bool _isValidDenomination(String denomination) {
    const validDenominations = [
      '2000',
      '5000',
      '10000',
      '20000',
      '50000',
      '100000',
    ];
    return validDenominations.contains(denomination);
  }

  void dispose() {
    if (_isInitialized) {
      _dio.close();
    }
  }
}
