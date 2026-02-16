import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/providers/theme_provider.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onCookingCountTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.onDelete,
    this.onCookingCountTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final isCompleted = recipe.status == RecipeStatus.completed;
    final statusColor = isCompleted ? const Color(0xFF4CAF50) : Colors.grey;
    final statusText = isCompleted ? '已完成' : '待完成';

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showDeleteDialog(context),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? ThemeProvider.darkSurface
              : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isDark
              ? themeProvider.neumorphismDarkShadow
              : themeProvider.neumorphismLightShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                topRight: Radius.circular(20.r),
              ),
              child: AspectRatio(
                aspectRatio: 1.2,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildCoverImage(isDark),
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: statusColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    if (recipe.tags.isNotEmpty)
                      Wrap(
                        spacing: 4.w,
                        children: recipe.tags.take(2).map((tag) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ThemeProvider.darkSurface
                                  : ThemeProvider.lightSurface,
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: isDark
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(1, 1),
                                        blurRadius: 3,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.05),
                                        offset: const Offset(-1, -1),
                                        blurRadius: 3,
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        offset: const Offset(1, 1),
                                        blurRadius: 3,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.8),
                                        offset: const Offset(-1, -1),
                                        blurRadius: 3,
                                      ),
                                    ],
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    const Spacer(),
                    Row(
                      children: [
                        if (recipe.cookingTime != null) ...[
                          Icon(
                            Icons.timer_outlined,
                            size: 12.sp,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            '${recipe.cookingTime}分钟',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(width: 8.w),
                        ],
                        if (recipe.date != null) ...[
                          Icon(
                            Icons.calendar_today,
                            size: 12.sp,
                            color: isDark ? Colors.grey.shade400 : Colors.grey,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _formatDate(recipe.date!),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: isDark ? Colors.grey.shade400 : Colors.grey,
                            ),
                          ),
                        ],
                        const Spacer(),
                        GestureDetector(
                          onTap: onCookingCountTap,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ThemeProvider.darkSurface
                                  : ThemeProvider.lightSurface,
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: isDark
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(1, 1),
                                        blurRadius: 3,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.05),
                                        offset: const Offset(-1, -1),
                                        blurRadius: 3,
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        offset: const Offset(1, 1),
                                        blurRadius: 3,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.8),
                                        offset: const Offset(-1, -1),
                                        blurRadius: 3,
                                      ),
                                    ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.restaurant_menu,
                                  size: 10.sp,
                                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  '做${recipe.cookingCount}次',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _buildCoverImage(bool isDark) {
    if (recipe.coverImage != null) {
      final file = File(recipe.coverImage!);
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(isDark),
      );
    }
    return _buildPlaceholder(isDark);
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF3D3D3D) : const Color(0xFFD8D8D8),
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 40.sp,
          color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }

  void _showDeleteDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _NeumorphicBottomSheet(
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text('删除菜品'),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeumorphicBottomSheet extends StatelessWidget {
  final Widget child;

  const _NeumorphicBottomSheet({required this.child});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? ThemeProvider.darkSurface
            : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: child,
    );
  }
}
