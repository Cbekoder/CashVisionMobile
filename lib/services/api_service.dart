import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/banknote_result.dart';

class ApiService {
  static const String baseUrl = 'http://172.20.10.8:8000';
  static const String recognizeEndpoint = '/recognize/';

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    // No initialization needed for HTTP client
    _isInitialized = true;
  }

  /// Sends an image to the API for banknote recognition
  /// Returns BanknoteResult with the detected denomination
  Future<BanknoteResult?> recognizeBanknote(String imagePath) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final uri = Uri.parse('$baseUrl$recognizeEndpoint');

      // Create multipart request
      final request = http.MultipartRequest('POST', uri);

      // Add the image file
      final file = await http.MultipartFile.fromPath(
        'image',
        imagePath,
        contentType: MediaType('image', 'png'),
      );
      request.files.add(file);

      // Add headers
      request.headers['accept'] = 'text/plain';

      // Send request
      final streamedResponse = await request.send();

      // Get response
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print(response.body);
        // Parse response (expected format: "5000_Sum", "10000_Sum", etc.)
        final responseText = response.body.trim();

        return _parseApiResponse(responseText);
      } else {
        throw Exception('API returned status code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Parses the API response text (e.g., "5000_Sum") into BanknoteResult
  BanknoteResult? _parseApiResponse(String responseText) {
    try {
      // Expected format: "5000_Sum", "10000_Sum", "20000_Sum", "50000_Sum"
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
      return null;
    }
  }

  /// Validates if the denomination is one of the expected values
  bool _isValidDenomination(String denomination) {
    const validDenominations = ['5000', '10000', '20000', '50000'];
    return validDenominations.contains(denomination);
  }

  void dispose() {
    // No cleanup needed for HTTP client
  }
}
