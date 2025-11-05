import 'package:flutter/material.dart';
import '../models/product.dart';

class HomePage extends StatefulWidget {
  final List<Product> products;
  final String? query;
  final int currentPage;
  final int totalPages;
  final Function(String)? onSearch;
  final Function(int)? onPageChanged;

  const HomePage({
    super.key,
    required this.products,
    this.query,
    this.currentPage = 1,
    this.totalPages = 1,
    this.onSearch,
    this.onPageChanged,
  });

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late TextEditingController _searchController;
  List<Product> _searchResults = [];
  bool _showSearchDropdown = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query ?? '');
  }

  void _handleSearchChanged(String value) async {
    if (widget.onSearch == null) return;

    if (value.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchDropdown = false;
      });
      return;
    }

    widget.onSearch!(value);

    // For demo, just filter locally by product name.
    // In real app, call your backend or API for live search.
    final results = widget.products
        .where((p) => p.productName.toLowerCase().contains(value.toLowerCase()))
        .toList();

    setState(() {
      _searchResults = results;
      _showSearchDropdown = true;
    });
  }

  Widget _highlightQuery(String text, String query) {
    if (query.isEmpty) return Text(text);

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();

    final spans = <TextSpan>[];
    int start = 0;
    int index;

    while ((index = lowerText.indexOf(lowerQuery, start)) != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: const TextStyle(backgroundColor: Colors.yellow),
        ),
      );
      start = index + query.length;
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black),
        children: spans,
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final placeholderImage =
        'https://via.placeholder.com/300x200?text=No+Image';
    final imageUrl = product.imageUrl ?? placeholderImage;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Image.network(placeholderImage, fit: BoxFit.cover),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name with optional highlighting
                GestureDetector(
                  onTap: () {
                    // Navigate to product detail page (implement your own)
                    // Navigator.pushNamed(context, '/product/${product.slug}');
                  },
                  child: widget.query != null && widget.query!.isNotEmpty
                      ? _highlightQuery(product.productName, widget.query!)
                      : Text(
                          product.productName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 4),

                // Category & Brand badges
                Wrap(
                  spacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        product.category.categoryName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 2,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        product.brand.brandName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Dealer info
                if (product.dealer != null)
                  GestureDetector(
                    onTap: () {
                      // Navigate to dealer detail page (implement your own)
                      // Navigator.pushNamed(context, '/dealer/${product.dealer!.dealerName}');
                    },
                    child: Text(
                      'Dealer: ${product.dealer!.dealerName}',
                      style: TextStyle(
                        color: Colors.blue[800],
                        decoration: TextDecoration.underline,
                        fontSize: 14,
                      ),
                    ),
                  ),

                const SizedBox(height: 6),

                Text(
                  'Price: ${product.price.toStringAsFixed(2)} TK',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),

                Text('Stock: ${product.stock}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    final current = widget.currentPage;
    final total = widget.totalPages;

    List<Widget> pages = [];

    void addPage(int page) {
      final isActive = page == current;
      pages.add(
        InkWell(
          onTap: isActive
              ? null
              : () {
                  if (widget.onPageChanged != null) widget.onPageChanged!(page);
                },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: isActive ? Colors.blue : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.blue),
            ),
            child: Text(
              '$page',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }

    if (current > 1) {
      pages.add(
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.onPageChanged != null) {
              widget.onPageChanged!(current - 1);
            }
          },
        ),
      );
    } else {
      pages.add(
        const IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: null,
          color: Colors.grey,
        ),
      );
    }

    for (int i = 1; i <= total; i++) {
      addPage(i);
    }

    if (current < total) {
      pages.add(
        IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: () {
            if (widget.onPageChanged != null) {
              widget.onPageChanged!(current + 1);
            }
          },
        ),
      );
    } else {
      pages.add(
        const IconButton(
          icon: Icon(Icons.arrow_forward),
          onPressed: null,
          color: Colors.grey,
        ),
      );
    }

    return Row(mainAxisAlignment: MainAxisAlignment.center, children: pages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ALIF Electronics - All Products'),
        backgroundColor: Colors.grey[100],
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Stack(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _handleSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 16,
                    ),
                  ),
                ),
                if (_showSearchDropdown && _searchResults.isNotEmpty)
                  Positioned(
                    top: 48,
                    left: 0,
                    right: 0,
                    child: Material(
                      elevation: 5,
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 300),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final product = _searchResults[index];
                            return ListTile(
                              leading: Image.network(
                                product.imageUrl ??
                                    'https://via.placeholder.com/50?text=No+Image',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                              title: Text(product.productName),
                              subtitle: Text(
                                '${product.category.categoryName} / ${product.brand.brandName}'
                                '${product.dealer != null ? ' - Dealer: ${product.dealer!.dealerName}' : ''}'
                                ' - ${product.price.toStringAsFixed(2)} TK',
                              ),
                              onTap: () {
                                // Navigate to product detail page
                                // Navigator.pushNamed(context, '/product/${product.slug}');
                                setState(() {
                                  _showSearchDropdown = false;
                                  _searchController.text = product.productName;
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: widget.products.isEmpty
          ? const Center(child: Text('No products found.'))
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      itemCount: widget.products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.65,
                          ),
                      itemBuilder: (context, index) {
                        return _buildProductCard(widget.products[index]);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildPagination(),
                ],
              ),
            ),
    );
  }
}
