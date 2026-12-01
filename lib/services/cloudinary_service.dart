import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'firebase_service.dart';

class CloudinaryService {
  static const String cloudName = 'diut63biv';
  static const String uploadPreset = 'hc6sufp9';
  static const String profileUploadPreset = 'portfolio_profile';
  static const String folder = 'portfolio/photography';
  static const String profileFolder = 'portfolio/profile';
  static const String certFolder = 'portfolio-certs';
  static const String certUploadPreset = 'portfolio_certs';
  static const String designsFolder = 'portfolio/presentations_graphics';

  static String get imageUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
  static String get uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/upload';

  static String getThumbnailUrl(String publicId, {int width = 600}) =>
      'https://res.cloudinary.com/$cloudName/image/upload/w_$width,c_limit,q_auto/$publicId';

  static String getPdfThumbnailUrl(String publicId, {int width = 600}) =>
      'https://res.cloudinary.com/$cloudName/image/upload/w_$width,c_limit,q_auto,f_auto,pg_1/$publicId.pdf';

  static String getPdfPageUrl(String publicId, int page, {int width = 1200}) =>
      'https://res.cloudinary.com/$cloudName/image/upload/w_$width,c_limit,q_auto,f_auto,pg_$page/$publicId.pdf';

  static String getOriginalUrl(String publicId) =>
      'https://res.cloudinary.com/$cloudName/image/upload/$publicId';

  /// Upload gallery photo → saves to Firestore
  static Future<CloudinaryUploadResult> uploadPhoto({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(imageUploadUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = folder;
      request.fields['resource_type'] = 'image';
      request.files
          .add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
      final streamed =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        String msg = 'Upload failed (${response.statusCode})';
        try {
          msg = jsonDecode(response.body)['error']?['message'] ?? msg;
        } catch (_) {}
        return CloudinaryUploadResult(success: false, error: msg);
      }
      final data = jsonDecode(response.body);
      final publicId = data['public_id'] as String;
      final url = data['secure_url'] as String;
      final saveError = await FirebaseService.addPhoto(PhotoEntry(
        publicId: publicId,
        url: url,
        fileName: fileName,
        width: data['width'] as int?,
        height: data['height'] as int?,
        bytes: data['bytes'] as int?,
        uploadedAt: DateTime.now(),
      ));
      if (saveError != null) {
        return CloudinaryUploadResult(
            success: false,
            error: 'Image uploaded, but Firestore save failed: $saveError');
      }
      return CloudinaryUploadResult(
          success: true, url: url, publicId: publicId);
    } on TimeoutException {
      return CloudinaryUploadResult(success: false, error: 'Upload timed out.');
    } catch (e) {
      return CloudinaryUploadResult(success: false, error: e.toString());
    }
  }

  /// Upload design or presentation asset
  static Future<CloudinaryUploadResult> uploadDesignAsset({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = designsFolder;
      request.fields['resource_type'] =
          mimeType == 'application/pdf' ? 'auto' : 'image';
      request.files
          .add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
      final streamed =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        String msg = 'Upload failed (${response.statusCode})';
        try {
          msg = jsonDecode(response.body)['error']?['message'] ?? msg;
        } catch (_) {}
        return CloudinaryUploadResult(success: false, error: msg);
      }
      final data = jsonDecode(response.body);
      final publicId = data['public_id'] as String;
      final url = data['secure_url'] as String;
      return CloudinaryUploadResult(
        success: true,
        url: url,
        publicId: publicId,
        pages: (data['pages'] as num?)?.toInt(),
      );
    } on TimeoutException {
      return CloudinaryUploadResult(success: false, error: 'Upload timed out.');
    } catch (e) {
      return CloudinaryUploadResult(success: false, error: e.toString());
    }
  }

  /// Upload profile photo → portfolio/profile folder
  static Future<CloudinaryUploadResult> uploadProfilePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(imageUploadUrl));
      request.fields['upload_preset'] = profileUploadPreset;
      request.fields['folder'] = profileFolder;
      request.fields['resource_type'] = 'image';
      request.files
          .add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
      final streamed =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return CloudinaryUploadResult(
            success: true,
            url: data['secure_url'],
            publicId: data['public_id']);
      }
      String msg = 'Upload failed (${response.statusCode})';
      try {
        msg = jsonDecode(response.body)['error']?['message'] ?? msg;
      } catch (_) {}
      return CloudinaryUploadResult(success: false, error: msg);
    } on TimeoutException {
      return CloudinaryUploadResult(success: false, error: 'Timed out.');
    } catch (e) {
      return CloudinaryUploadResult(success: false, error: e.toString());
    }
  }

  /// Upload certificate image (JPG/PNG) → dedicated portfolio-certs folder
  static Future<CloudinaryUploadResult> uploadCertificateImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(imageUploadUrl));
      request.fields['upload_preset'] = certUploadPreset;
      request.fields['folder'] = certFolder;
      request.fields['resource_type'] = 'image';
      request.fields['quality'] = 'auto:good';
      request.fields['fetch_format'] = 'auto';
      request.fields['flags'] = 'progressive:steep';
      request.files
          .add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
      final streamed =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return CloudinaryUploadResult(
          success: true,
          url: data['secure_url'],
          publicId: data['public_id'],
        );
      }
      String msg = 'Upload failed (${response.statusCode})';
      try {
        msg = jsonDecode(response.body)['error']?['message'] ?? msg;
      } catch (_) {}
      return CloudinaryUploadResult(success: false, error: msg);
    } on TimeoutException {
      return CloudinaryUploadResult(success: false, error: 'Upload timed out.');
    } catch (e) {
      return CloudinaryUploadResult(success: false, error: e.toString());
    }
  }
}

class CloudinaryUploadResult {
  final bool success;
  final String? url, publicId, error;
  final int? pages;
  CloudinaryUploadResult(
      {required this.success, this.url, this.publicId, this.error, this.pages});
}
