import 'package:defender/services/product.dart';
import 'package:defender/storages/models/product.dart';
import 'package:defender/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminProducts extends StatefulWidget {
  const AdminProducts({super.key});

  @override
  State<AdminProducts> createState() => _AdminProductsState();
}

class _AdminProductsState extends State<AdminProducts> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _searchQuery = '';
  String _selectedCategory = 'All';
  
  List<Product> _products = [];
  List<String> _categories = [];
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadCategories();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreProducts();
    }
  }

  Future<void> _loadProducts({bool reset = true}) async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      if (reset) {
        _currentPage = 1;
        _products.clear();
      }
    });

    try {
      final result = await _productService.getProducts(
        page: _currentPage,
        limit: 20,
        category: _selectedCategory == 'All' ? null : _selectedCategory,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );

      setState(() {
        if (reset) {
          _products = List<Product>.from(result['products']);
        } else {
          _products.addAll(List<Product>.from(result['products']));
        }
        _currentPage = result['currentPage'];
        _hasNextPage = result['hasNextPage'];
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreProducts() async {
    if (_isLoadingMore || !_hasNextPage) return;
    
    setState(() {
      _isLoadingMore = true;
    });

    _currentPage++;
    await _loadProducts(reset: false);
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _productService.getCategories();
      setState(() {
        _categories = ['All', ...categories];
      });
    } catch (e) {
      print('Error loading categories: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Products Management',
          style: TextStyle(fontSize: ResponsiveHelper.getTitleFontSize(context)),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: ResponsiveHelper.getIconSize(context),
          ),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add,
              size: ResponsiveHelper.getIconSize(context),
            ),
            onPressed: () => _showAddProductDialog(),
            tooltip: 'Add Product',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: ResponsiveHelper.getScreenPadding(context),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                // Category Filter - Mobile-friendly layout
                if (ResponsiveHelper.isMobile(context))
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Category:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _categories.length,
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            final isSelected = _selectedCategory == category;
                            return Padding(
                              padding: EdgeInsets.only(right: ResponsiveHelper.getSpacing(context) / 2),
                              child: FilterChip(
                                label: Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.getSubtitleFontSize(context),
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = category;
                                  });
                                },
                                selectedColor: Colors.green.withOpacity(0.2),
                                checkmarkColor: Colors.green,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      const Text('Category:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _categories.map((category) {
                              final isSelected = _selectedCategory == category;
                              return Padding(
                                padding: EdgeInsets.only(right: ResponsiveHelper.getSpacing(context) / 2),
                                child: FilterChip(
                                  label: Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: ResponsiveHelper.getSubtitleFontSize(context),
                                    ),
                                  ),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedCategory = category;
                                    });
                                  },
                                  selectedColor: Colors.green.withOpacity(0.2),
                                  checkmarkColor: Colors.green,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          
          // Products list
          Expanded(
            child: _buildProductsContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsContent() {
    if (_isLoading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadProducts(reset: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_products.isEmpty && !_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Table header
        _buildTableHeader(),
        // Products list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: ResponsiveHelper.getScreenPadding(context),
            itemCount: _products.length + (_hasNextPage ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= _products.length) {
                return _buildLoadMoreIndicator();
              }
              return _buildProductRow(_products[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: ResponsiveHelper.getScreenPadding(context),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          // Image column
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: Text(
              'Image',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product details column
          Expanded(
            flex: 3,
            child: Text(
              'Product Details',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
            ),
          ),
          // Price column
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 80 : 100,
            child: Text(
              'Price',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Stock column
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: Text(
              'Stock',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Status column
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: Text(
              'Status',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Actions column
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 100 : 120,
            child: Text(
              'Actions',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductRow(Product product) {
    final isActive = product.isInStock;
    final stock = product.stock;
    final isLowStock = stock < 10;
    
    return Container(
      padding: ResponsiveHelper.getScreenPadding(context),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          // Product image
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            height: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product details
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: ResponsiveHelper.getSubtitleFontSize(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product.category,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: ResponsiveHelper.getSubtitleFontSize(context) - 2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ID: ${product.apiId}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: ResponsiveHelper.getSubtitleFontSize(context) - 4,
                  ),
                ),
              ],
            ),
          ),
          // Price
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 80 : 100,
            child: Text(
              product.formattedPrice,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                fontSize: ResponsiveHelper.getSubtitleFontSize(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Stock
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: Column(
              children: [
                Text(
                  stock.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isLowStock ? Colors.red : Colors.grey.shade700,
                    fontSize: ResponsiveHelper.getSubtitleFontSize(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (isLowStock)
                  Text(
                    'Low',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: ResponsiveHelper.getSubtitleFontSize(context) - 4,
                    ),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
          // Status
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 60 : 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isActive ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
                ),
              ),
              child: Text(
                isActive ? 'Active' : 'Inactive',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.red,
                  fontSize: ResponsiveHelper.getSubtitleFontSize(context) - 4,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Actions
          SizedBox(
            width: ResponsiveHelper.isMobile(context) ? 100 : 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _showEditProductDialog(product),
                  icon: const Icon(Icons.edit, size: 20),
                  tooltip: 'Edit',
                  color: Colors.blue,
                ),
                IconButton(
                  onPressed: () => _showDeleteProductDialog(product),
                  icon: const Icon(Icons.delete, size: 20),
                  tooltip: 'Delete',
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: _isLoadingMore
          ? const Center(child: CircularProgressIndicator())
          : const Center(
              child: Text(
                'Load more products...',
                style: TextStyle(color: Colors.grey),
              ),
            ),
    );
  }






  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Product'),
        content: const Text('Add product functionality coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showEditProductDialog(Product product) {
    // Navigate to edit product screen
    print('🔍 Navigating to edit product: ${product.apiId}');
    print('🔍 Full URL: /admin/products/${product.apiId}');
    context.go('/admin/products/${product.apiId}');
  }

  void _showDeleteProductDialog(Product product) {
    _showDeleteConfirmation(product);
  }


  void _showDeleteConfirmation(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteProduct(product);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    try {
      final success = await _productService.deleteProduct(product.apiId);
      if (success) {
        setState(() {
          _products.removeWhere((p) => p.apiId == product.apiId);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to delete product'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting product: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
