import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sure_wholesaler/core/constants/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sure_wholesaler/core/routing/app_routes.dart';
import 'package:sure_wholesaler/notifiers/brand_notifier.dart';
import 'package:sure_wholesaler/widgets/app_loader.dart';

class BrandsScreen extends ConsumerWidget {
  const BrandsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brands = ref.watch(brandsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
          centerTitle: true,
          elevation: 0,
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          title: Text(
            'Brands',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search),
            )
          ]),
      body: brands.when(
        loading: () => const Center(child: AppLoader()),
        error: (error, stackTrace) {
          if (kDebugMode == true) debugPrint('BrandsScreen error: $error');
          return Center(
            child: Text(
              'Something went wrong',
              style: theme.textTheme.bodyMedium,
            ),
          );
        },
        data: (data) {
          if (data.isEmpty) {
            return Center(
              child: Text(
                'No brands found',
                style: theme.textTheme.bodyMedium,
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: data.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final brand = data[index];

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  context.push(
                    AppRoutes.categoryItemsPath('all'),
                    extra: {
                      'brandId': brand.id,
                      'brandName': brand.name,
                      'categoryName': brand.name,
                    },
                  );
                },
                child: Stack(
                  children: [
                    /// 🔹 Card
                    Container(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.shadow.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// 🔹 Image
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: brand.logoUrl != null &&
                                            brand.logoUrl!.trim().isNotEmpty &&
                                            brand.logoUrl!.startsWith('http')
                                        ? Image.network(
                                            brand.logoUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _imageFallback(scheme),
                                          )
                                        : _imageFallback(scheme),
                                  ),

                                  /// Gradient overlay
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppColors.transparentColor,
                                            scheme.scrim.withOpacity(0.45),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          /// 🔹 Brand name
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              brand.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// 🔹 Status chip
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _statusChip(
                        context,
                        isActive: brand.isActive,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 🔹 Status chip (theme-based)
  Widget _statusChip(BuildContext context, {required bool isActive}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final bgColor = isActive ? scheme.primary : scheme.error;
    final fgColor = isActive ? scheme.onPrimary : scheme.onError;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Available' : 'Unavailable',
        style: theme.textTheme.labelSmall?.copyWith(
          color: fgColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// 🔹 Image fallback (theme-based)
  Widget _imageFallback(ColorScheme scheme) {
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.store,
          size: 42,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
