import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/products/controller/review_controllder.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewSubmissionForm extends ConsumerStatefulWidget {
  final int productId;

  const ReviewSubmissionForm({super.key, required this.productId});

  @override
  ConsumerState<ReviewSubmissionForm> createState() =>
      _ReviewSubmissionFormState();
}

class _ReviewSubmissionFormState extends ConsumerState<ReviewSubmissionForm> {
  final TextEditingController _commentController = TextEditingController();
  double _rating = 0.0;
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

  Future<void> _submitReview() async {
    if (_rating == 0.0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a comment')));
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
      final controller = ref.read(
        reviewControllerProvider(widget.productId).notifier,
      );
      final success = await controller.submitReview(
        rating: _rating,
        comment: _commentController.text.trim(),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted successfully!')),
        );

        // Reset form
        _commentController.clear();
        setState(() {
          _rating = 0.0;
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to submit review. Please try again.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(SizeConfig.width(20)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Write a Review',
            style: AppTextStyles.csubblack.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: SizeConfig.width(20)),

          // Rating Section
          Text('Rating', style: AppTextStyles.csubblack.copyWith(fontSize: 16)),
          SizedBox(height: SizeConfig.width(10)),

          Row(
            children: List.generate(5, (index) {
              final isSelected = index < _rating;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _rating = (index + 1).toDouble();
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(right: SizeConfig.width(8)),
                  child: Icon(
                    Icons.star,
                    size: 32,
                    color: isSelected ? AppColors.primary : AppColors.grey,
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: SizeConfig.width(20)),

          // Comment Section
          Text(
            'Comment',
            style: AppTextStyles.csubblack.copyWith(fontSize: 16),
          ),
          SizedBox(height: SizeConfig.width(10)),

          TextField(
            controller: _commentController,
            maxLines: 4,
            onChanged: (value) {
              // Real-time validation feedback
              if (value.trim().isNotEmpty &&
                  _containsInappropriateContent(value.trim())) {
                setState(() {}); // Trigger rebuild to show validation state
              }
            },
            decoration: InputDecoration(
              hintText: 'Share your experience with this product...',
              hintStyle: AppTextStyles.greybody,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color:
                      _commentController.text.trim().isNotEmpty &&
                              _containsInappropriateContent(
                                _commentController.text.trim(),
                              )
                          ? Colors.red
                          : AppColors.grey,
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
              contentPadding: EdgeInsets.all(SizeConfig.width(12)),
            ),
            style: AppTextStyles.csubblack,
          ),

          // Show warning if inappropriate content is detected
          if (_commentController.text.trim().isNotEmpty &&
              _containsInappropriateContent(_commentController.text.trim()))
            Padding(
              padding: EdgeInsets.only(top: SizeConfig.width(8)),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.red, size: 16),
                  SizedBox(width: SizeConfig.width(8)),
                  const Expanded(
                    child: Text(
                      'Please use appropriate language',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: SizeConfig.width(20)),

          // Submit Button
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
                      : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(vertical: SizeConfig.width(12)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:
                  _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                        'Submit Review',
                        style: AppTextStyles.csub.copyWith(color: Colors.white),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
