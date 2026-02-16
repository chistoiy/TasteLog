import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/pages/recipe_detail_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';

class TimeStatisticsPage extends StatefulWidget {
  const TimeStatisticsPage({super.key});

  @override
  State<TimeStatisticsPage> createState() => _TimeStatisticsPageState();
}

class _TimeStatisticsPageState extends State<TimeStatisticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('耗时统计'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(48.h),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: isDark
                  ? themeProvider.neumorphismPressedDarkShadow
                  : themeProvider.neumorphismPressedLightShadow,
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: '整体统计'),
                Tab(text: '标签统计'),
                Tab(text: '日期统计'),
              ],
              indicatorSize: TabBarIndicatorSize.label,
              indicator: BoxDecoration(
                color: ThemeProvider.primaryColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              labelColor: Colors.white,
              unselectedLabelColor:
                  isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              labelStyle: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
              dividerColor: Colors.transparent,
            ),
          ),
        ),
      ),
      body: Consumer<RecipeProvider>(
        builder: (context, provider, child) {
          final completedRecipes = provider.recipes
              .where((r) =>
                  r.status == RecipeStatus.completed && r.actualTime != null)
              .toList();

          if (completedRecipes.isEmpty) {
            return _buildEmptyState(isDark);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _OverallStatsTab(recipes: completedRecipes),
              _TagStatsTab(recipes: completedRecipes),
              _DateStatsTab(recipes: completedRecipes),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24.r),
            decoration: BoxDecoration(
              color: isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
              shape: BoxShape.circle,
              boxShadow: isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
            ),
            child: Icon(
              Icons.timer_outlined,
              size: 48.sp,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            '暂无耗时数据',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '完成菜品并记录耗时后即可查看统计',
            style: TextStyle(
              fontSize: 14.sp,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverallStatsTab extends StatelessWidget {
  final List<Recipe> recipes;

  const _OverallStatsTab({required this.recipes});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    if (recipes.isEmpty) {
      return _buildEmptyContent(isDark, '暂无已完成菜品');
    }

    final times = recipes.map((r) => r.actualTime!).toList();
    final totalTime = times.reduce((a, b) => a + b);
    final avgTime = totalTime / times.length;
    final maxTime = times.reduce((a, b) => a > b ? a : b);
    final minTime = times.reduce((a, b) => a < b ? a : b);

    final maxRecipe = recipes.firstWhere((r) => r.actualTime == maxTime);
    final minRecipe = recipes.firstWhere((r) => r.actualTime == minTime);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.r),
      child: Column(
        children: [
          _buildStatCard(
            context,
            icon: Icons.access_time,
            title: '总耗时',
            value: '$totalTime',
            unit: '分钟',
            color: ThemeProvider.primaryColor,
            isDark: isDark,
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.trending_up,
                  title: '平均耗时',
                  value: avgTime.toStringAsFixed(1),
                  unit: '分钟',
                  color: Colors.orange,
                  isDark: isDark,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.restaurant_menu,
                  title: '已完成菜品',
                  value: '${recipes.length}',
                  unit: '道',
                  color: Colors.green,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          _buildRecipeHighlight(
            context,
            title: '最长耗时菜品',
            recipe: maxRecipe,
            time: maxTime,
            icon: Icons.arrow_upward,
            color: Colors.red,
            isDark: isDark,
          ),
          SizedBox(height: 16.h),
          _buildRecipeHighlight(
            context,
            title: '最短耗时菜品',
            recipe: minRecipe,
            time: minTime,
            icon: Icons.arrow_downward,
            color: Colors.blue,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required Color color,
    required bool isDark,
  }) {
    final themeProvider = context.watch<ThemeProvider>();

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: color, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeHighlight(
    BuildContext context, {
    required String title,
    required Recipe recipe,
    required int time,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    final themeProvider = context.watch<ThemeProvider>();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecipeDetailPage(recipeId: recipe.id),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isDark
              ? themeProvider.neumorphismDarkShadow
              : themeProvider.neumorphismLightShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    recipe.name,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF333333),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                '$time分钟',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyContent(bool isDark, String message) {
    return Center(
      child: Text(
        message,
        style: TextStyle(
          fontSize: 14.sp,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
      ),
    );
  }
}

class _TagStatsTab extends StatelessWidget {
  final List<Recipe> recipes;

  const _TagStatsTab({required this.recipes});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final tagStats = <String, List<int>>{};
    for (final recipe in recipes) {
      for (final tag in recipe.tags) {
        tagStats.putIfAbsent(tag, () => []);
        if (recipe.actualTime != null) {
          tagStats[tag]!.add(recipe.actualTime!);
        }
      }
    }

    if (tagStats.isEmpty) {
      return _buildEmptyContent(isDark, '暂无标签统计数据');
    }

    final sortedTags = tagStats.keys.toList()
      ..sort((a, b) {
        final avgA = tagStats[a]!.reduce((x, y) => x + y) / tagStats[a]!.length;
        final avgB = tagStats[b]!.reduce((x, y) => x + y) / tagStats[b]!.length;
        return avgB.compareTo(avgA);
      });

    return ListView.builder(
      padding: EdgeInsets.all(16.r),
      itemCount: sortedTags.length,
      itemBuilder: (context, index) {
        final tag = sortedTags[index];
        final times = tagStats[tag]!;
        final totalTime = times.reduce((a, b) => a + b);
        final avgTime = totalTime / times.length;
        final count = times.length;

        return _buildTagStatItem(
          context,
          tag: tag,
          avgTime: avgTime,
          totalTime: totalTime,
          count: count,
          isDark: isDark,
        );
      },
    );
  }

  Widget _buildTagStatItem(
    BuildContext context, {
    required String tag,
    required double avgTime,
    required int totalTime,
    required int count,
    required bool isDark,
  }) {
    final themeProvider = context.watch<ThemeProvider>();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: ThemeProvider.primaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              tag,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: ThemeProvider.primaryColor,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '平均耗时',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${avgTime.toStringAsFixed(1)}分钟',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      '$count道菜品',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '共${totalTime}分钟',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent(bool isDark, String message) {
    return Center(
      child: Text(
        message,
        style: TextStyle(
          fontSize: 14.sp,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
      ),
    );
  }
}

class _DateStatsTab extends StatelessWidget {
  final List<Recipe> recipes;

  const _DateStatsTab({required this.recipes});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final monthStats = <String, List<int>>{};
    for (final recipe in recipes) {
      if (recipe.date != null && recipe.actualTime != null) {
        final monthKey =
            '${recipe.date!.year}-${recipe.date!.month.toString().padLeft(2, '0')}';
        monthStats.putIfAbsent(monthKey, () => []);
        monthStats[monthKey]!.add(recipe.actualTime!);
      }
    }

    if (monthStats.isEmpty) {
      return _buildEmptyContent(isDark, '暂无日期统计数据');
    }

    final sortedMonths = monthStats.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: EdgeInsets.all(16.r),
      itemCount: sortedMonths.length,
      itemBuilder: (context, index) {
        final month = sortedMonths[index];
        final times = monthStats[month]!;
        final totalTime = times.reduce((a, b) => a + b);
        final avgTime = totalTime / times.length;
        final count = times.length;

        return _buildMonthStatItem(
          context,
          month: month,
          avgTime: avgTime,
          totalTime: totalTime,
          count: count,
          isDark: isDark,
        );
      },
    );
  }

  Widget _buildMonthStatItem(
    BuildContext context, {
    required String month,
    required double avgTime,
    required int totalTime,
    required int count,
    required bool isDark,
  }) {
    final themeProvider = context.watch<ThemeProvider>();
    final parts = month.split('-');
    final year = parts[0];
    final monthNum = parts[1];

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: ThemeProvider.primaryColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                Text(
                  monthNum,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: ThemeProvider.primaryColor,
                  ),
                ),
                Text(
                  year,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: ThemeProvider.primaryColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '平均耗时',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${avgTime.toStringAsFixed(1)}分钟',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      '$count道菜品',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '共${totalTime}分钟',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color:
                            isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent(bool isDark, String message) {
    return Center(
      child: Text(
        message,
        style: TextStyle(
          fontSize: 14.sp,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
      ),
    );
  }
}
