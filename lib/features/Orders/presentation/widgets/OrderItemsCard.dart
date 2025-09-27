import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/features/products/data/service/review_service.dart';

class OrderProductUI {
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;
  final double rating;
  final int productId; // Add product ID for API calls

  OrderProductUI({
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.rating,
    required this.productId,
  });
}

class ReviewApiService {
  final Dio _dio = Dio();

  ReviewApiService() {
    // Add auth interceptor to handle authentication
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add authentication token
          final token = await StorageService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'JWT $token';
            if (kDebugMode) {
              print('🔑 ReviewApiService: Added JWT token to request');
            }
          } else {
            if (kDebugMode) {
              print('❌ ReviewApiService: No token available');
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (kDebugMode) {
            print('❌ ReviewApiService error: ${error.response?.statusCode}');
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Submit a review for a product
  Future<Map<String, dynamic>> submitReview({
    required int productId,
    required double rating,
    required String comment,
  }) async {
    try {
      final endpoint = '${ReviewService.baseUrl}/products/reviews/';

      if (kDebugMode) {
        print('📝 ===== SUBMIT REVIEW API START =====');
        print('📝 Product ID: $productId');
        print('📝 Rating: $rating');
        print('📝 Comment: $comment');
        print('📝 Endpoint: $endpoint');
      }

      final response = await _dio.post(
        endpoint,
        data: {
          'product': productId,
          'rating': rating.toString(),
          'comment': comment,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (kDebugMode) {
        print('✅ Review submission SUCCESS!');
        print('✅ Response status: ${response.statusCode}');
        print('✅ Response data: ${response.data}');
        print('📝 ===== SUBMIT REVIEW API END =====');
      }

      return response.data as Map<String, dynamic>;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Review submission FAILED!');
        print('❌ Error: $e');

        // Print detailed error information
        if (e is DioException) {
          print('❌ Status Code: ${e.response?.statusCode}');
          print('❌ Response Data: ${e.response?.data}');
          print('❌ Response Headers: ${e.response?.headers}');
        }
        print('📝 ===== SUBMIT REVIEW API END =====');
      }
      rethrow;
    }
  }
}

class OrderItemsCard extends StatefulWidget {
  final List<OrderProductUI> orderItems;
  final VoidCallback? onViewAll;

  const OrderItemsCard({Key? key, required this.orderItems, this.onViewAll})
    : super(key: key);

  @override
  State<OrderItemsCard> createState() => _OrderItemsCardState();
}

class _OrderItemsCardState extends State<OrderItemsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Show only 3 items if not expanded and list > 3
    final itemsToShow =
        _isExpanded || widget.orderItems.length <= 3
            ? widget.orderItems
            : widget.orderItems.sublist(0, 3);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgPicture.asset(
                  'assets/icons/basket.svg',
                  height: 20,
                  width: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${widget.orderItems.length} items',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Products list
          ...itemsToShow.map((item) => _ProductCard(item: item)),

          // View all/Show less button (only if > 3 items)
          if (widget.orderItems.length > 3)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Text(
                  _isExpanded ? 'Show Less' : 'View All',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final OrderProductUI item;
  const _ProductCard({required this.item});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _isExpanded = false;
  int _selectedRating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  /// Check if comment contains inappropriate content
  bool _containsInappropriateContent(String text) {
    final inappropriateWords = [
      'fuck',
      'fucking',
      'fucked',
      'fucks',
      'fuckkk',
      'fuckk',
      'shit',
      'shitting',
      'shitted',
      'shits',
      'damn',
      'damned',
      'damning',
      'hell',
      'hellish',
      'bitch',
      'bitches',
      'bitching',
      'ass',
      'asses',
      'asshole',
      'assholes',
      'crap',
      'crappy',
      'stupid',
      'idiot',
      'moron',
      'hate',
      'hated',
      'hating',
      'kill',
      'killing',
      'killed',
      'die',
      'dying',
      'died',
      'suck',
      'sucks',
      'sucking',
      'sucked',
    ];

    final lowerText = text.toLowerCase();
    return inappropriateWords.any((word) => lowerText.contains(word));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main product info row
            Row(
              children: [
                // Image with border
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        widget.item.imageUrl.isNotEmpty &&
                                Uri.tryParse(
                                      widget.item.imageUrl,
                                    )?.hasAbsolutePath ==
                                    true
                            ? Image.network(
                              widget.item.imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey.shade200,
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 24,
                                  ),
                                );
                              },
                              loadingBuilder: (
                                context,
                                child,
                                loadingProgress,
                              ) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            )
                            : Container(
                              width: 56,
                              height: 56,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 24,
                              ),
                            ),
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${widget.item.price} × ${widget.item.quantity}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Rating and expand icon
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 16, color: AppColors.primary),
                    const SizedBox(width: 2),
                    Text(
                      widget.item.rating.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),

            // Expanded rating section
            if (_isExpanded) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Rate your experience section
              const Text(
                'Rate your experience',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              // Star rating
              Row(
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedRating = index + 1;
                      });
                    },
                    child: Icon(
                      index < _selectedRating ? Icons.star : Icons.star_border,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              // Comment field
              TextField(
                controller: _commentController,
                maxLines: 3,
                onChanged: (value) {
                  // Real-time validation feedback
                  if (value.trim().isNotEmpty &&
                      _containsInappropriateContent(value.trim())) {
                    setState(() {}); // Trigger rebuild to show validation state
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Share your experience with this product...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color:
                          _commentController.text.trim().isNotEmpty &&
                                  _containsInappropriateContent(
                                    _commentController.text.trim(),
                                  )
                              ? Colors.red
                              : Colors.grey.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color:
                          _commentController.text.trim().isNotEmpty &&
                                  _containsInappropriateContent(
                                    _commentController.text.trim(),
                                  )
                              ? Colors.red
                              : AppColors.primary,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),

              // Show warning if inappropriate content is detected
              if (_commentController.text.trim().isNotEmpty &&
                  _containsInappropriateContent(_commentController.text.trim()))
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Please use appropriate language',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _isSubmitting ||
                              _commentController.text.trim().isNotEmpty &&
                                  _containsInappropriateContent(
                                    _commentController.text.trim(),
                                  )
                          ? null
                          : _submitRating,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child:
                      _isSubmitting
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                          : const Text(
                            'Submit Review',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _submitRating() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a comment'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check for inappropriate content
    if (_containsInappropriateContent(_commentController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please use appropriate language in your review'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Call actual API
      final reviewApiService = ReviewApiService();
      await reviewApiService.submitReview(
        productId: widget.item.productId,
        rating: _selectedRating.toDouble(),
        comment: _commentController.text.trim(),
      );

      setState(() {
        _isSubmitting = false;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Thank you for rating ${widget.item.name}!',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );

      // Reset form
      setState(() {
        _selectedRating = 0;
        _commentController.clear();
        _isExpanded = false;
      });
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      // Show specific error message based on error type
      String errorMessage = 'Failed to submit review';
      if (e is DioException) {
        if (e.response?.statusCode == 400) {
          // Check if it's a duplicate review error
          final responseData = e.response?.data;
          if (responseData is Map<String, dynamic>) {
            final errorDetail =
                responseData['detail'] ??
                responseData['error'] ??
                responseData['message'];
            if (errorDetail != null) {
              errorMessage = errorDetail.toString();
            } else {
              errorMessage = 'You have already reviewed this product';
            }
          } else {
            errorMessage = 'You have already reviewed this product';
          }
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'Please login to submit a review';
        } else if (e.response?.statusCode == 403) {
          errorMessage = 'You are not authorized to review this product';
        } else {
          errorMessage = 'Server error: ${e.response?.statusCode}';
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    }
  }
}
