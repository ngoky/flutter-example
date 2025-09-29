import 'dart:io';
import 'dart:typed_data';
import 'package:defender/services/product.dart';
import 'package:defender/services/image_upload.dart';
import 'package:defender/storages/models/product.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;
  
  const EditProductScreen({
    super.key,
    required this.productId,
  });

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final ProductService _productService = ProductService();
  final ImageUploadService _imageUploadService = ImageUploadService();
  final ImagePicker _imagePicker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageUrlController = TextEditingController();
  
  Product? _product;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  List<String> _categories = [];
  
  // Image selection
  File? _selectedIconImage;
  Uint8List? _selectedIconImageBytes;
  List<File> _selectedImages = [];
  List<Uint8List> _selectedImageBytes = [];
  List<String> _currentImageUrls = [];
  bool _isUploadingImages = false;

  @override
  void initState() {
    super.initState();
    print('🔍 === EDIT PRODUCT SCREEN INIT ===');
    print('   - Product ID: ${widget.productId}');
    _loadProduct();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product = await _productService.getProduct(widget.productId);
      if (product != null) {
        print('🔍 === LOAD PRODUCT DEBUG ===');
        print('   - product.imageUrl: ${product.imageUrl}');
        print('   - product.images: ${product.images}');
        setState(() {
          _product = product;
          _nameController.text = product.name;
          _descriptionController.text = product.description;
          _priceController.text = product.price.toString();
          _stockController.text = product.stock.toString();
          _categoryController.text = product.category;
          _imageUrlController.text = product.imageUrl ?? '';
          _currentImageUrls = List<String>.from(product.images);
          _isLoading = false;
        });
        print('   - _imageUrlController.text after load: "${_imageUrlController.text}"');
      } else {
        setState(() {
          _error = 'Product not found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _productService.getCategories();
      setState(() {
        _categories = categories;
      });
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  Future<void> _selectIconImage() async {
    try {
      print('🔍 === SELECT ICON IMAGE DEBUG ===');
      print('   - Current _imageUrlController.text: "${_imageUrlController.text}"');
      print('   - Current _selectedIconImageBytes: ${_selectedIconImageBytes != null}');
      print('   - Current _selectedIconImage: ${_selectedIconImage != null}');
      
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        print('   - Selected image: ${image.name}');
        final bytes = await image.readAsBytes();
        print('   - Image bytes length: ${bytes.length}');
        
        setState(() {
          if (kIsWeb) {
            _selectedIconImageBytes = bytes;
            print('   - Set _selectedIconImageBytes: ${_selectedIconImageBytes != null}');
          } else {
            _selectedIconImage = File(image.path);
            print('   - Set _selectedIconImage: ${_selectedIconImage != null}');
          }
          // Clear the imageUrl field to indicate a new image has been selected
          _imageUrlController.text = '';
          print('   - Cleared _imageUrlController.text: "${_imageUrlController.text}"');
        });
      } else {
        print('   - No image selected');
      }
    } catch (e) {
      print('   - Error selecting image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (images.isNotEmpty) {
        final List<Uint8List> imageBytes = [];
        for (final image in images) {
          final bytes = await image.readAsBytes();
          imageBytes.add(bytes);
        }
        
        setState(() {
          if (kIsWeb) {
            _selectedImageBytes = imageBytes;
          } else {
            _selectedImages = images.map((image) => File(image.path)).toList();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeSelectedImage(int index) {
    setState(() {
      if (kIsWeb) {
        _selectedImageBytes.removeAt(index);
      } else {
        _selectedImages.removeAt(index);
      }
    });
  }

  void _removeCurrentImage(int index) {
    setState(() {
      _currentImageUrls.removeAt(index);
    });
  }

  Widget _getIconImageWidget() {
    print('🔍 === GET ICON IMAGE WIDGET DEBUG ===');
    print('   - kIsWeb: $kIsWeb');
    print('   - _selectedIconImageBytes: ${_selectedIconImageBytes != null}');
    print('   - _selectedIconImage: ${_selectedIconImage != null}');
    print('   - _imageUrlController.text: "${_imageUrlController.text}"');
    print('   - _product?.imageUrl: ${_product?.imageUrl}');
    
    if (kIsWeb) {
      if (_selectedIconImageBytes != null) {
        print('   - Using selected image bytes (web)');
        return Image.memory(
          _selectedIconImageBytes!,
          fit: BoxFit.cover,
        );
      }
    } else {
      if (_selectedIconImage != null) {
        print('   - Using selected image file (mobile)');
        return Image.file(
          _selectedIconImage!,
          fit: BoxFit.cover,
        );
      }
    }
    
    // Fallback to network image
    final imageUrl = _imageUrlController.text.isNotEmpty 
        ? _imageUrlController.text 
        : _product?.imageUrl ?? '';
    print('   - Using network image: $imageUrl');
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey.shade100,
          child: const Icon(
            Icons.image,
            size: 64,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _isUploadingImages = true;
      _error = null;
    });

    try {
      print('🔍 === SAVE PRODUCT DEBUG ===');
      print('   - kIsWeb: $kIsWeb');
      print('   - _selectedIconImageBytes: ${_selectedIconImageBytes != null}');
      print('   - _selectedIconImage: ${_selectedIconImage != null}');
      print('   - _imageUrlController.text: "${_imageUrlController.text}"');
      
      String? iconImageUrl;
      List<String> imageUrls = List.from(_currentImageUrls);

      // Check if a new icon image was selected
      bool hasNewIconImage = kIsWeb ? _selectedIconImageBytes != null : _selectedIconImage != null;
      print('   - hasNewIconImage: $hasNewIconImage');
      
      if (hasNewIconImage) {
        print('   - Uploading new icon image...');
        // Upload new icon image
        if (kIsWeb) {
          iconImageUrl = await _imageUploadService.uploadProductIconFromBytes(_selectedIconImageBytes!);
        } else {
          iconImageUrl = await _imageUploadService.uploadProductIcon(_selectedIconImage!);
        }
        print('   - Uploaded iconImageUrl: $iconImageUrl');
      } else {
        print('   - Using existing imageUrl from form...');
        // Use existing imageUrl from the form (preserve existing)
        iconImageUrl = _imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim();
        print('   - Using iconImageUrl: $iconImageUrl');
      }

      // Upload additional images if selected
      if (kIsWeb) {
        if (_selectedImageBytes.isNotEmpty) {
          final uploadedUrls = await _imageUploadService.uploadProductImagesFromBytes(_selectedImageBytes);
          imageUrls.addAll(uploadedUrls);
        }
      } else {
        if (_selectedImages.isNotEmpty) {
          final uploadedUrls = await _imageUploadService.uploadProductImages(_selectedImages);
          imageUrls.addAll(uploadedUrls);
        }
      }

      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text),
        'stock': int.parse(_stockController.text),
        'category': _categoryController.text.trim(),
        'imageUrl': iconImageUrl,
        'images': imageUrls,
      };

      print('🔍 === EDIT PRODUCT DEBUG ===');
      print('   - iconImageUrl: $iconImageUrl');
      print('   - _imageUrlController.text: "${_imageUrlController.text}"');
      print('   - imageUrls: $imageUrls');
      print('   - productData: $productData');

      final updatedProduct = await _productService.updateProduct(
        widget.productId,
        productData,
      );

      if (updatedProduct != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.go('/admin/products');
        }
      } else {
        setState(() {
          _error = 'Failed to update product';
          _isSaving = false;
          _isUploadingImages = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isSaving = false;
        _isUploadingImages = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Product'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _isLoading ? null : _saveProduct,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProduct,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_product == null) {
      return const Center(
        child: Text('Product not found'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(),
            const SizedBox(height: 24),
            _buildFormFields(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _getIconImageWidget(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  print('🔍 === BUTTON PRESSED: Select Icon ===');
                  _selectIconImage();
                },
                icon: const Icon(Icons.photo_library),
                label: const Text('Select Icon'),
              ),
              if ((kIsWeb ? _selectedIconImageBytes != null : _selectedIconImage != null)) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (kIsWeb) {
                        _selectedIconImageBytes = null;
                      } else {
                        _selectedIconImage = null;
                      }
                      // Restore the original imageUrl when clearing
                      _imageUrlController.text = _product?.imageUrl ?? '';
                    });
                  },
                  icon: const Icon(Icons.clear, color: Colors.red),
                  tooltip: 'Remove selected icon',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        // Product Name
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Product Name *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.shopping_bag),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Product name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Description
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 16),

        // Price and Stock Row
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Price *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Price is required';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid price';
                  }
                  if (double.parse(value) < 0) {
                    return 'Price must be positive';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Stock *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Stock is required';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid stock number';
                  }
                  if (int.parse(value) < 0) {
                    return 'Stock must be non-negative';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category
        DropdownButtonFormField<String>(
          initialValue: _categoryController.text.isNotEmpty ? _categoryController.text : null,
          decoration: const InputDecoration(
            labelText: 'Category *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category),
          ),
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              _categoryController.text = value;
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Category is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Image URL
        TextFormField(
          controller: _imageUrlController,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.image),
            hintText: 'https://example.com/image.jpg',
          ),
          onChanged: (value) {
            setState(() {}); // Refresh image preview
          },
        ),
        const SizedBox(height: 24),
        
        // Image Gallery Section
        _buildImageGallerySection(),
        
        // Information about image handling
        Container(
          margin: const EdgeInsets.symmetric(vertical: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            border: Border.all(color: Colors.blue.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Image Management',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '• Select images using the buttons below to upload them\n'
                '• Current images are displayed above (you can remove them)\n'
                '• Uploaded images will be automatically added to the product\n'
                '• You can also use the Image URL field for external images',
                style: TextStyle(color: Colors.blue.shade700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageGallerySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Product Images',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _selectImages,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Add Images'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Current images
        if (_currentImageUrls.isNotEmpty) ...[
          const Text(
            'Current Images:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _currentImageUrls.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _currentImageUrls[index],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 120,
                              height: 120,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeCurrentImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
        
        // Selected images
        if ((kIsWeb ? _selectedImageBytes.isNotEmpty : _selectedImages.isNotEmpty)) ...[
          const Text(
            'New Images:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: kIsWeb ? _selectedImageBytes.length : _selectedImages.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? Image.memory(
                                _selectedImageBytes[index],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                _selectedImages[index],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeSelectedImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSaving ? null : () => context.pop(),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveProduct,
            child: _isSaving
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(_isUploadingImages ? 'Uploading...' : 'Saving...'),
                    ],
                  )
                : const Text('Save Changes'),
          ),
        ),
      ],
    );
  }
}
