import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'dsl0iqepf';
  static const String uploadPreset = 'turf_time_upload';

  final CloudinaryPublic _cloudinary =
  CloudinaryPublic(cloudName, uploadPreset, cache: false);

  /// 🔹 Universal upload (Web + Mobile)
  Future<String?> uploadImage(XFile imageFile) async {
    try {
      if (kIsWeb) {
        return await _uploadWeb(imageFile);
      } else {
        return await _uploadMobile(imageFile);
      }
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }

  /// 🔹 Mobile upload
  Future<String?> _uploadMobile(XFile imageFile) async {
    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        imageFile.path,
        folder: 'turf_time',
        resourceType: CloudinaryResourceType.Image,
      ),
    );
    return response.secureUrl;
  }

  /// 🔹 Web upload
  Future<String?> _uploadWeb(XFile imageFile) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          await imageFile.readAsBytes(),
          filename: imageFile.name,
        ),
      );

    final response = await request.send();

    if (response.statusCode == 200) {
      final res = await response.stream.bytesToString();
      return jsonDecode(res)['secure_url'];
    }
    return null;
  }

  /// 🔹 Pick single image
  Future<XFile?> pickImage() async {
    final picker = ImagePicker();
    return await picker.pickImage(source: ImageSource.gallery);
  }

  /// 🔹 Pick multiple images
  Future<List<XFile>> pickMultipleImages() async {
    final picker = ImagePicker();
    return await picker.pickMultiImage();
  }
}
