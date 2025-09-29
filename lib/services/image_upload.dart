import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:defender/services/api.dart';
import 'package:defender/services/auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class ImageUploadService {
  final AuthService _authService = AuthService();
  late final ApiService _apiService;

  ImageUploadService() {
    _apiService = _authService.api;
  }

  /// Upload a single image file
  Future<String?> uploadImage(File imageFile, {String? folder}) async {
    try {
      final token = await _authService.token;
      if (token == null || token.isEmpty) {
        throw Exception('User not authenticated');
      }

      final uri = Uri.parse('${_apiService.baseUrl}/uploads/images');
      final request = http.MultipartRequest('POST', uri);
      
      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add the image file
      final fileName = path.basename(imageFile.path);
      final fileStream = http.ByteStream(imageFile.openRead());
      final fileLength = await imageFile.length();
      
      final multipartFile = http.MultipartFile(
        'images',
        fileStream,
        fileLength,
        filename: fileName,
      );
      
      request.files.add(multipartFile);
      
      // Add folder parameter if provided
      if (folder != null) {
        request.fields['folder'] = folder;
      }

      print('🔄 Uploading image: $fileName');
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        // Parse the response to get the image URL
        final responseData = json.decode(responseBody);
        print('🔍 Upload response: $responseData');
        
        // The API returns files array under data
        final files = responseData['data']?['files'];
        if (files == null || files.isEmpty) {
          throw Exception('No files returned from upload API');
        }
        
        final imageUrl = files[0]['url'];
        if (imageUrl == null) {
          throw Exception('No URL returned from upload API');
        }
        
        print('✅ Image uploaded successfully: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Image upload failed: ${response.statusCode} - $responseBody');
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      rethrow;
    }
  }

  /// Upload multiple image files
  Future<List<String>> uploadImages(List<File> imageFiles, {String? folder}) async {
    final uploadedUrls = <String>[];
    
    for (final imageFile in imageFiles) {
      try {
        final url = await uploadImage(imageFile, folder: folder);
        if (url != null) {
          uploadedUrls.add(url);
        }
      } catch (e) {
        print('❌ Failed to upload image ${imageFile.path}: $e');
        // Continue with other images even if one fails
      }
    }
    
    return uploadedUrls;
  }

  /// Upload product icon
  Future<String?> uploadProductIcon(File imageFile) async {
    return await uploadImage(imageFile, folder: 'products/icons');
  }

  /// Upload product images
  Future<List<String>> uploadProductImages(List<File> imageFiles) async {
    return await uploadImages(imageFiles, folder: 'products/images');
  }

  /// Upload image from bytes (web-compatible)
  Future<String?> uploadImageFromBytes(Uint8List imageBytes, {String? folder, String? fileName}) async {
    try {
      final token = await _authService.token;
      if (token == null || token.isEmpty) {
        throw Exception('User not authenticated');
      }

      final uri = Uri.parse('${_apiService.baseUrl}/uploads/images');
      final request = http.MultipartRequest('POST', uri);
      
      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add the image bytes
      final multipartFile = http.MultipartFile.fromBytes(
        'images',
        imageBytes,
        filename: fileName ?? 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      
      request.files.add(multipartFile);
      
      // Add folder parameter if provided
      if (folder != null) {
        request.fields['folder'] = folder;
      }

      print('🔄 Uploading image from bytes: ${fileName ?? 'unnamed'}');
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        // Parse the response to get the image URL
        final responseData = json.decode(responseBody);
        print('🔍 Upload response: $responseData');
        
        // The API returns files array under data
        final files = responseData['data']?['files'];
        if (files == null || files.isEmpty) {
          throw Exception('No files returned from upload API');
        }
        
        final imageUrl = files[0]['url'];
        if (imageUrl == null) {
          throw Exception('No URL returned from upload API');
        }
        
        print('✅ Image uploaded successfully: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Image upload failed: ${response.statusCode} - $responseBody');
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      rethrow;
    }
  }

  /// Upload multiple images from bytes (web-compatible)
  Future<List<String>> uploadImagesFromBytes(List<Uint8List> imageBytesList, {String? folder}) async {
    final uploadedUrls = <String>[];
    
    for (int i = 0; i < imageBytesList.length; i++) {
      try {
        final url = await uploadImageFromBytes(
          imageBytesList[i], 
          folder: folder,
          fileName: 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
        );
        if (url != null) {
          uploadedUrls.add(url);
        }
      } catch (e) {
        print('❌ Failed to upload image $i: $e');
        // Continue with other images even if one fails
      }
    }
    
    return uploadedUrls;
  }

  /// Upload product icon from bytes (web-compatible)
  Future<String?> uploadProductIconFromBytes(Uint8List imageBytes) async {
    return await uploadImageFromBytes(imageBytes, folder: 'products/icons');
  }

  /// Upload product images from bytes (web-compatible)
  Future<List<String>> uploadProductImagesFromBytes(List<Uint8List> imageBytesList) async {
    return await uploadImagesFromBytes(imageBytesList, folder: 'products/images');
  }
}
