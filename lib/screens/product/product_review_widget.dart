import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/constants/app_debug.dart';
import 'package:ag_mall/notifiers/product_review_notifier.dart';
import 'package:ag_mall/screens/product/product_review_model.dart';
import 'package:ag_mall/widgets/app_loader.dart';

class ProductReviewWidget extends ConsumerStatefulWidget {
  final String productId;
  final bool onlyMyReview;
  final bool showTitle;

  const ProductReviewWidget({
    super.key,
    required this.productId,
    this.onlyMyReview = true,
    this.showTitle = true,
  });

  @override
  ConsumerState<ProductReviewWidget> createState() => _ProductReviewWidgetState();
}

class _ProductReviewWidgetState extends ConsumerState<ProductReviewWidget> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final productReviews = ref.watch(
      widget.onlyMyReview ? myProductReviewsProvider(widget.productId) : productReviewsProvider(widget.productId),
    );

    return productReviews.when(
      data: (reviews) {
        if (reviews.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showTitle) ...[
              Text(
                widget.onlyMyReview ? 'Your Review' : 'Customer Reviews',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12.h),
            ],
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final review = reviews[index];

                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: List.generate(5, (i) {
                              return Icon(
                                i < review.rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                                size: 18.sp,
                                color: i < review.rating.round() ? Colors.amber : Colors.grey.shade400,
                              );
                            }),
                          ),
                          Text(
                            review.createdAt != null ? "${review.createdAt!.day} ${_getMonth(review.createdAt!.month)} ${review.createdAt!.year}" : "",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      if (review.title.isNotEmpty) ...[
                        Text(
                          review.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        SizedBox(height: 4.h),
                      ],
                      Text(
                        review.comment,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.4,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.verified_user_rounded, size: 12.sp, color: Colors.green),
                                SizedBox(width: 4.w),
                                Text(
                                  "Verified Purchase",
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.sp,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, _) {
        AppDebug.log(e);
        return const SizedBox.shrink();
      },
    );
  }

  String _getMonth(int m) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[m];
  }

  /// 🔹 Empty UI
  Widget _emptyState(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: Text(
          widget.onlyMyReview ? 'You haven\'t reviewed this product yet.' : 'No reviews yet. Be the first to review this product!',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
