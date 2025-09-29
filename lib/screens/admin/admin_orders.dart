import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminOrders extends StatefulWidget {
  const AdminOrders({super.key});

  @override
  State<AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<AdminOrders> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'All';

  // Mock data - replace with API calls
  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-001',
      'customerName': 'John Doe',
      'customerEmail': 'john@example.com',
      'total': 299.99,
      'status': 'pending',
      'createdAt': '2024-01-20',
      'items': [
        {'name': 'Wireless Headphones', 'quantity': 1, 'price': 199.99},
        {'name': 'Phone Case', 'quantity': 2, 'price': 50.00},
      ],
    },
    {
      'id': 'ORD-002',
      'customerName': 'Jane Smith',
      'customerEmail': 'jane@example.com',
      'total': 599.99,
      'status': 'shipped',
      'createdAt': '2024-01-19',
      'items': [
        {'name': 'Smart Watch', 'quantity': 1, 'price': 299.99},
        {'name': 'Charging Cable', 'quantity': 3, 'price': 100.00},
      ],
    },
    {
      'id': 'ORD-003',
      'customerName': 'Bob Johnson',
      'customerEmail': 'bob@example.com',
      'total': 149.99,
      'status': 'delivered',
      'createdAt': '2024-01-18',
      'items': [
        {'name': 'Bluetooth Speaker', 'quantity': 1, 'price': 149.99},
      ],
    },
    {
      'id': 'ORD-004',
      'customerName': 'Alice Brown',
      'customerEmail': 'alice@example.com',
      'total': 799.99,
      'status': 'cancelled',
      'createdAt': '2024-01-17',
      'items': [
        {'name': 'Office Chair', 'quantity': 1, 'price': 399.99},
        {'name': 'Desk Lamp', 'quantity': 2, 'price': 200.00},
      ],
    },
  ];

  final List<String> _statuses = ['All', 'Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredOrders {
    return _orders.where((order) {
      final matchesSearch = order['id'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           order['customerName'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           order['customerEmail'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _selectedStatus == 'All' || 
                           order['status'].toString().toLowerCase() == _selectedStatus.toLowerCase();
      return matchesSearch && matchesStatus;
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending;
      case 'processing':
        return Icons.settings;
      case 'shipped':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders Management'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshOrders(),
            tooltip: 'Refresh Orders',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search orders...',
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
                Row(
                  children: [
                    const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _statuses.map((status) {
                            final isSelected = _selectedStatus == status;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(status),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedStatus = status;
                                  });
                                },
                                selectedColor: Colors.purple.withOpacity(0.2),
                                checkmarkColor: Colors.purple,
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
          
          // Orders list
          Expanded(
            child: _filteredOrders.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No orders found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = _filteredOrders[index];
                      return _buildOrderCard(order);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status'] as String;
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order ${order['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order['customerName'],
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        order['customerEmail'],
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, color: statusColor, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${order['total'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Order items
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Items:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...(order['items'] as List).map<Widget>((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['name'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            'Qty: ${item['quantity']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '\$${item['price'].toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Order footer
            Row(
              children: [
                Text(
                  'Created: ${order['createdAt']}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleOrderAction(value, order),
                  itemBuilder: (context) => [
                    if (status == 'pending') ...[
                      const PopupMenuItem(
                        value: 'process',
                        child: Row(
                          children: [
                            Icon(Icons.settings, size: 20, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Process Order'),
                          ],
                        ),
                      ),
                    ],
                    if (status == 'processing') ...[
                      const PopupMenuItem(
                        value: 'ship',
                        child: Row(
                          children: [
                            Icon(Icons.local_shipping, size: 20, color: Colors.purple),
                            SizedBox(width: 8),
                            Text('Mark as Shipped'),
                          ],
                        ),
                      ),
                    ],
                    if (status == 'shipped') ...[
                      const PopupMenuItem(
                        value: 'deliver',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, size: 20, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Mark as Delivered'),
                          ],
                        ),
                      ),
                    ],
                    if (status != 'cancelled' && status != 'delivered') ...[
                      const PopupMenuItem(
                        value: 'cancel',
                        child: Row(
                          children: [
                            Icon(Icons.cancel, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Cancel Order'),
                          ],
                        ),
                      ),
                    ],
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 20),
                          SizedBox(width: 8),
                          Text('View Details'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleOrderAction(String action, Map<String, dynamic> order) {
    switch (action) {
      case 'process':
        _updateOrderStatus(order, 'processing');
        break;
      case 'ship':
        _updateOrderStatus(order, 'shipped');
        break;
      case 'deliver':
        _updateOrderStatus(order, 'delivered');
        break;
      case 'cancel':
        _updateOrderStatus(order, 'cancelled');
        break;
      case 'view':
        _showOrderDetails(order);
        break;
    }
  }

  void _updateOrderStatus(Map<String, dynamic> order, String newStatus) {
    setState(() {
      order['status'] = newStatus;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order ${order['id']} status updated to $newStatus'),
        backgroundColor: _getStatusColor(newStatus),
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order ${order['id']} Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Customer: ${order['customerName']}'),
              Text('Email: ${order['customerEmail']}'),
              Text('Total: \$${order['total'].toStringAsFixed(2)}'),
              Text('Status: ${order['status']}'),
              Text('Created: ${order['createdAt']}'),
              const SizedBox(height: 16),
              const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...(order['items'] as List).map<Widget>((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('• ${item['name']} x${item['quantity']} - \$${item['price'].toStringAsFixed(2)}'),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _refreshOrders() {
    setState(() {
      // Simulate refresh
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Orders refreshed'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
