import 'package:defender/services/product.dart';
import 'package:defender/services/auth.dart';
import 'package:defender/storages/models/product.dart';
import 'package:defender/widgets/account_icon.dart';
import 'package:defender/widgets/role_display.dart';
import 'package:defender/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _productService = ProductService();
  final AuthService _authService = AuthService();
  final ScrollController _scrollController = ScrollController();
  
  List<Product> _products = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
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
    _debugJwtToken();
  }

  Future<void> _debugJwtToken() async {
    await _authService.debugParseCurrentUserToken();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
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
        _categories = categories;
      });
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  void _filterProducts() {
    _loadProducts(reset: true);
  }

  void _searchProducts() {
    _loadProducts(reset: true);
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search or filters',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: ResponsiveHelper.getScreenPadding(context),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: ResponsiveHelper.getGridColumns(context),
        childAspectRatio: ResponsiveHelper.isMobile(context) ? 0.7 : 0.8,
        crossAxisSpacing: ResponsiveHelper.getSpacing(context),
        mainAxisSpacing: ResponsiveHelper.getSpacing(context),
      ),
      itemCount: _products.length + (_hasNextPage ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _products.length) {
          // Load more indicator
          return _buildLoadMoreIndicator();
        }
        
        final product = _products[index];
        return ProductCard(
          product: product,
          onTap: () {
            // Navigate to products/:id using the _id from the API
            context.go('/products/${product.apiId}');
          },
        );
      },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Products',
          style: TextStyle(fontSize: ResponsiveHelper.getTitleFontSize(context)),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          const RoleDisplay(),
          SizedBox(width: ResponsiveHelper.getSpacing(context) / 2),
          IconButton(
            icon: Icon(
              Icons.search,
              size: ResponsiveHelper.getIconSize(context),
            ),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ProductSearchDelegate(_productService),
              );
            },
          ),
          const SizedBox(width: 8),
          const AccountIcon(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: ResponsiveHelper.getScreenPadding(context),
            child: SizedBox(
              width: ResponsiveHelper.getFormFieldWidth(context),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(
                    Icons.search,
                    size: ResponsiveHelper.getIconSize(context),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            size: ResponsiveHelper.getIconSize(context),
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                            _searchQuery = '';
                          });
                          _filterProducts();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                if (value.isEmpty) {
                  _filterProducts();
                }
              },
              onSubmitted: (value) {
                _searchProducts();
              },
            ),
            ),
          ),

          // Category Filter
          if (_categories.isNotEmpty)
            SizedBox(
              height: ResponsiveHelper.isMobile(context) ? 50 : 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: ResponsiveHelper.getScreenPadding(context),
                itemCount: ['All', ..._categories].length,
                itemBuilder: (context, index) {
                  final category = ['All', ..._categories][index];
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
                        _filterProducts();
                      },
                      selectedColor: Colors.blue.withValues(alpha: 0.2),
                      checkmarkColor: Colors.blue,
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 16),

          // Products Grid
          Expanded(
            child: _buildProductsContent(),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  image: DecorationImage(
                    image: NetworkImage(product.imageUrl),
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {
                      // Handle image loading error
                    },
                  ),
                ),
                child: Stack(
                  children: [
                    // Featured Badge
                    if (product.isFeatured)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Featured',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    // Stock Status
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.isInStock ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.stockStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Category
                    Text(
                      product.category,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Price
                    Text(
                      product.formattedPrice,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.blue,
                      ),
                    ),
                    const Spacer(),

                    // Rating
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${product.reviewCount})',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductSearchDelegate extends SearchDelegate {
  final ProductService _productService;

  ProductSearchDelegate(this._productService);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Text('Enter a search term to find products'),
      );
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _productService.getProducts(
        page: 1,
        limit: 50,
        search: query,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final data = snapshot.data;
        final products = data != null ? List<Product>.from(data['products']) : <Product>[];

        if (products.isEmpty) {
          return Center(
            child: Text('No products found for "$query"'),
          );
        }

        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  product.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image),
                    );
                  },
                ),
              ),
              title: Text(product.name),
              subtitle: Text(product.formattedPrice),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                close(context, null);
                // Navigate to products/:id using the _id from the API
                context.go('/products/${product.apiId}');
              },
            );
          },
        );
      },
    );
  }
}
