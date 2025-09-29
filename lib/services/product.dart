import 'dart:io';
import 'package:defender/services/api.dart';
import 'package:defender/services/auth.dart';
import 'package:defender/storages/models/product.dart';

class ProductService {
  final AuthService _authService = AuthService();
  late final ApiService _apiService;

  ProductService() {
    _apiService = _authService.api;
  }

  // No demo products - use API only

  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int limit = 20,
    String? category,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (category != null && category != 'All') {
        queryParams['category'] = category;
      }
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _apiService.request<Map<String, dynamic>>(
        '/products',
        method: 'get',
        queryParams: queryParams,
        fromJson: (data) => data,
      );

      if (response?.status == 200 && response?.data != null) {
        final data = response!.data!;
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        
        // Handle pagination from the API response
        final pagination = data['pagination'] as Map<String, dynamic>?;
        
        return {
          'products': products,
          'currentPage': pagination?['currentPage'] ?? page,
          'totalPages': pagination?['totalPages'] ?? 1,
          'totalProducts': pagination?['totalProducts'] ?? products.length,
          'hasNextPage': pagination?['hasNext'] ?? false,
        };
           } else {
             // Don't fallback to demo data, throw error instead
             throw Exception('API returned status ${response?.status}');
           }
         } catch (e) {
           print('❌ Error fetching products: $e');
           // Don't fallback to demo data, rethrow the error
           rethrow;
         }
  }

  Future<List<Product>> getFeaturedProducts() async {
    try {
      final response = await _apiService.request<Map<String, dynamic>>(
        '/products/featured',
        method: 'get',
        fromJson: (data) => data,
      );

      if (response?.status == 200 && response?.data != null) {
        return (response!.data!['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
           } else {
             // Don't fallback to demo data, throw error instead
             throw Exception('API returned status ${response?.status}');
           }
         } catch (e) {
           print('❌ Error fetching featured products: $e');
           rethrow;
         }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _apiService.request<Map<String, dynamic>>(
        '/products/categories',
        method: 'get',
        fromJson: (data) => data,
      );

      if (response?.status == 200 && response?.data != null) {
        return List<String>.from(response!.data!['categories'] ?? []);
           } else {
             // Don't fallback to demo data, throw error instead
             throw Exception('API returned status ${response?.status}');
           }
         } catch (e) {
           print('❌ Error fetching categories: $e');
           rethrow;
         }
  }

  Future<Product?> getProduct(String id) async {
    try {
      final response = await _apiService.request<Map<String, dynamic>>(
        '/products/$id',
        method: 'get',
        fromJson: (data) => data,
      );

      if (response?.status == 200 && response?.data != null) {
        return Product.fromJson(response!.data!);
      } else {
        // Don't fallback to demo data, throw error instead
        throw Exception('API returned status ${response?.status}');
      }
    } catch (e) {
      print('❌ Error fetching product: $e');
      rethrow;
    }
  }

  Future<Product?> updateProduct(String id, Map<String, dynamic> productData) async {
    try {
      print('🔄 Updating product with ID: $id');
      print('📝 Product data: $productData');

      final response = await _apiService.request<Map<String, dynamic>>(
        '/products/$id',
        method: 'put',
        body: productData,
        authType: ApiAuthType.jwt,
        fromJson: (data) => data,
      );

      if (response?.status == 200 && response?.data != null) {
        print('✅ Product updated successfully');
        return Product.fromJson(response!.data!);
      } else {
        throw Exception('API returned status ${response?.status}');
      }
    } catch (e) {
      print('❌ Error updating product: $e');
      rethrow;
    }
  }

  Future<Product?> updateProductWithImages(
    String id, 
    Map<String, dynamic> productData, 
    {String? iconImagePath, List<String>? imagePaths}
  ) async {
    try {
      // If there are image paths, we need to handle them differently
      // For now, we'll update the product data and let the frontend handle image uploads
      // In a real implementation, you might want to upload images first, then update the product
      return await updateProduct(id, productData);
    } catch (e) {
      print('❌ Error updating product with images: $e');
      rethrow;
    }
  }

  /// Update product with multipart data (including images)
  Future<Product?> updateProductMultipart(
    String id,
    Map<String, dynamic> productData,
    {File? iconImage, List<File>? additionalImages}
  ) async {
    try {
      print('🔄 Updating product with multipart data: $id');
      
      // For now, we'll use the regular update method
      // TODO: Implement actual multipart PUT request
      return await updateProduct(id, productData);
    } catch (e) {
      print('❌ Error updating product with multipart: $e');
      rethrow;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final response = await _apiService.request<Map<String, dynamic>>(
        '/products/$id',
        method: 'delete',
        authType: ApiAuthType.jwt,
        fromJson: (data) => data,
      );

      return response?.status == 200;
    } catch (e) {
      print('❌ Error deleting product: $e');
      rethrow;
    }
  }


}
