import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/cooking_record.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/pages/add_recipe_page.dart';
import 'package:taste_log/pages/recipe_detail_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/widgets/empty_state.dart';
import 'package:taste_log/widgets/recipe_card.dart';
import 'package:uuid/uuid.dart';

enum ViewMode { grid, list }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<String> _selectedTags = [];
  ViewMode _viewMode = ViewMode.grid;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RecipeProvider>(context, listen: false).loadRecipes();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    Provider.of<RecipeProvider>(context, listen: false).setSearchQuery(query);
  }

  void toggleTag(String tag) {
    Provider.of<RecipeProvider>(context, listen: false).toggleSelectedTag(tag);
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  Widget _buildMoreTagsButton(List<dynamic> allTags) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: () => _showAllTagsDialog(allTags),
      child: Container(
        margin: EdgeInsets.only(left: 8.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isDark
              ? themeProvider.neumorphismDarkShadow
              : themeProvider.neumorphismLightShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '更多',
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.expand_more,
              size: 16.sp,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ],
        ),
      ),
    );
  }

  void _showAllTagsDialog(List<dynamic> allTags) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final themeProvider = context.watch<ThemeProvider>();
        final isDark = themeProvider.isDarkMode;

        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: BoxDecoration(
            color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.r),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '全部标签 (${allTags.length})',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                    if (_selectedTags.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedTags.clear();
                          });
                          Provider.of<RecipeProvider>(context, listen: false)
                              .clearTagFilter();
                          Navigator.pop(context);
                        },
                        child: const Text('清除筛选'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(16.r),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8.h,
                    crossAxisSpacing: 8.w,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: allTags.length,
                  itemBuilder: (context, index) {
                    final tag = allTags[index];
                    final isSelected = _selectedTags.contains(tag.name);

                    return GestureDetector(
                      onTap: () {
                        toggleTag(tag.name);
                        Navigator.pop(context);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ThemeProvider.primaryColor.withOpacity(0.2)
                              : (isDark
                                  ? ThemeProvider.darkSurface
                                  : ThemeProvider.lightSurface),
                          borderRadius: BorderRadius.circular(12.r),
                          border: isSelected
                              ? Border.all(color: ThemeProvider.primaryColor)
                              : null,
                          boxShadow: !isSelected
                              ? (isDark
                                  ? themeProvider.neumorphismDarkShadow
                                  : themeProvider.neumorphismLightShadow)
                              : null,
                        ),
                        child: Text(
                          tag.name,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: isSelected
                                ? ThemeProvider.primaryColor
                                : (isDark ? Colors.white : const Color(0xFF333333)),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSelectedTagsBar(bool isDark) {
    return Container(
      height: 36.h,
      margin: EdgeInsets.only(top: 8.h),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: _selectedTags.length,
        itemBuilder: (context, index) {
          final tagName = _selectedTags[index];
          return Container(
            margin: EdgeInsets.only(right: 8.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: ThemeProvider.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: ThemeProvider.primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tagName,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ThemeProvider.primaryColor,
                  ),
                ),
                SizedBox(width: 4.w),
                GestureDetector(
                  onTap: () => toggleTag(tagName),
                  child: Icon(
                    Icons.close,
                    size: 14.sp,
                    color: ThemeProvider.primaryColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSortDialog(bool isDark, ThemeProvider themeProvider) {
    final recipeProvider = Provider.of<RecipeProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismDarkShadow
                      : themeProvider.neumorphismLightShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '排序方式',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _buildSortOption(
                      context,
                      SortType.cookingCount,
                      '制作次数',
                      Icons.restaurant_menu,
                      recipeProvider,
                      isDark,
                      themeProvider,
                    ),
                    _buildSortOption(
                      context,
                      SortType.createdAt,
                      '添加时间',
                      Icons.add_circle_outline,
                      recipeProvider,
                      isDark,
                      themeProvider,
                    ),
                    _buildSortOption(
                      context,
                      SortType.updatedAt,
                      '最后修改时间',
                      Icons.edit,
                      recipeProvider,
                      isDark,
                      themeProvider,
                    ),
                    _buildSortOption(
                      context,
                      SortType.lastCookedAt,
                      '最近一次制作时间',
                      Icons.history,
                      recipeProvider,
                      isDark,
                      themeProvider,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      '排序顺序',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildOrderButton(
                            context,
                            SortOrder.asc,
                            '升序',
                            Icons.arrow_upward,
                            recipeProvider,
                            isDark,
                            themeProvider,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildOrderButton(
                            context,
                            SortOrder.desc,
                            '降序',
                            Icons.arrow_downward,
                            recipeProvider,
                            isDark,
                            themeProvider,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    SortType sortType,
    String label,
    IconData icon,
    RecipeProvider recipeProvider,
    bool isDark,
    ThemeProvider themeProvider,
  ) {
    final isSelected = recipeProvider.sortType == sortType;
    final selectedColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: isSelected
            ? selectedColor
            : (isDark ? Colors.white : const Color(0xFF333333)),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? selectedColor
              : (isDark ? Colors.white : const Color(0xFF333333)),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check, color: selectedColor) : null,
      onTap: () {
        recipeProvider.setSort(sortType, recipeProvider.sortOrder);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildOrderButton(
    BuildContext context,
    SortOrder order,
    String label,
    IconData icon,
    RecipeProvider recipeProvider,
    bool isDark,
    ThemeProvider themeProvider,
  ) {
    final isSelected = recipeProvider.sortOrder == order;
    return GestureDetector(
      onTap: () {
        recipeProvider.setSort(recipeProvider.sortType, order);
        Navigator.pop(context);
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isSelected
              ? (isDark
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(2, 2),
                        blurRadius: 4,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.05),
                        offset: const Offset(-2, -2),
                        blurRadius: 4,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        offset: const Offset(2, 2),
                        blurRadius: 4,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.9),
                        offset: const Offset(-2, -2),
                        blurRadius: 4,
                      ),
                    ])
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: isSelected
                  ? (isDark ? Colors.grey.shade300 : Colors.grey.shade700)
                  : (isDark ? Colors.white : const Color(0xFF333333)),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: isSelected
                    ? (isDark ? Colors.grey.shade300 : Colors.grey.shade700)
                    : (isDark ? Colors.white : const Color(0xFF333333)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('味记'),
          actions: [
            IconButton(
              icon: Icon(Icons.sort),
              onPressed: () => _showSortDialog(isDark, themeProvider),
            ),
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: _buildViewModeToggle(isDark, themeProvider),
            ),
          ],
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
                tabs: const [
                  Tab(text: '全部'),
                  Tab(text: '已完成'),
                  Tab(text: '待完成'),
                ],
                indicatorSize: TabBarIndicatorSize.label,
                indicator: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: isDark
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            offset: const Offset(2, 2),
                            blurRadius: 4,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.05),
                            offset: const Offset(-2, -2),
                            blurRadius: 4,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            offset: const Offset(2, 2),
                            blurRadius: 4,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.9),
                            offset: const Offset(-2, -2),
                            blurRadius: 4,
                          ),
                        ],
                ),
                labelColor:
                    isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                unselectedLabelColor:
                    isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                labelStyle: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
                dividerColor: Colors.transparent,
                onTap: (index) {
                  Provider.of<RecipeProvider>(context, listen: false).setFilter(
                    RecipeFilter.values[index],
                  );
                },
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.r),
              child: _NeumorphicTextField(
                controller: _searchController,
                hintText: '搜索菜谱...',
                prefixIcon: Icons.search,
              ),
            ),
            Consumer<RecipeProvider>(
              builder: (context, provider, child) {
                final tags = provider.tags;
                if (tags.isEmpty) return const SizedBox.shrink();

                final displayTags = tags.length > 10 ? tags.sublist(0, 10) : tags;
                final hasMore = tags.length > 10;

                return Column(
                  children: [
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        controller: _scrollController,
                        itemCount: displayTags.length + (hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (hasMore && index == displayTags.length) {
                            return _buildMoreTagsButton(tags);
                          }
                          final tag = displayTags[index];
                          return _NeumorphicChip(
                            label: tag.name,
                            isSelected: _selectedTags.contains(tag.name),
                            onTap: () => toggleTag(tag.name),
                          );
                        },
                      ),
                    ),
                    if (_selectedTags.isNotEmpty)
                      _buildSelectedTagsBar(isDark),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<RecipeProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final recipes = provider.recipes;
                  if (recipes.isEmpty) {
                    return _buildEmptyState(provider.currentFilter);
                  }

                  return RefreshIndicator(
                    onRefresh: () => provider.loadRecipes(),
                    child: _viewMode == ViewMode.grid
                        ? _buildGridView(recipes, isDark)
                        : _buildListView(recipes, isDark),
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: _NeumorphicFAB(
          onPressed: _navigateToAdd,
          icon: Icons.add,
          label: '记录新味',
        ),
      ),
    );
  }

  Widget _buildViewModeToggle(bool isDark, ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: isDark
            ? themeProvider.neumorphismPressedDarkShadow
            : themeProvider.neumorphismPressedLightShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleItem(
            icon: Icons.grid_view,
            isSelected: _viewMode == ViewMode.grid,
            onTap: () => setState(() => _viewMode = ViewMode.grid),
            isDark: isDark,
          ),
          _buildToggleItem(
            icon: Icons.view_list,
            isSelected: _viewMode == ViewMode.list,
            onTap: () => setState(() => _viewMode = ViewMode.list),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: isSelected ? ThemeProvider.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Icon(
          icon,
          size: 20.sp,
          color: isSelected
              ? Colors.white
              : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
        ),
      ),
    );
  }

  Widget _buildGridView(List<Recipe> recipes, bool isDark) {
    return GridView.builder(
      padding: EdgeInsets.all(16.r),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.h,
        crossAxisSpacing: 16.w,
        childAspectRatio: 0.75,
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return GestureDetector(
          onTap: () => _navigateToDetail(recipe.id),
          onLongPress: () => _showRecipeOptions(recipe),
          child: Dismissible(
            key: Key(recipe.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (direction) async {
              _addCookingRecord(recipe);
              return false;
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.replay, color: Colors.white),
                  SizedBox(height: 4.h),
                  Text(
                    '再次制作',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            child: RecipeCard(
              recipe: recipe,
              onTap: () => _navigateToDetail(recipe.id),
              onDelete: () => _confirmDelete(recipe),
              onCookingCountTap: () => _navigateToCookingRecords(recipe),
            ),
          ),
        );
      },
    );
  }

  Widget _buildListView(List<Recipe> recipes, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();

    return ListView.builder(
      padding: EdgeInsets.all(16.r),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return GestureDetector(
          onTap: () => _navigateToDetail(recipe.id),
          onLongPress: () => _showDeleteDialog(recipe),
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
            ),
            child: Row(
              children: [
                _buildListCoverImage(recipe, isDark),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              recipe.name,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF333333),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: recipe.status == RecipeStatus.completed
                                  ? Colors.green
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              recipe.status == RecipeStatus.completed
                                  ? '已完成'
                                  : '待完成',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      if (recipe.tags.isNotEmpty)
                        Wrap(
                          spacing: 4.w,
                          children: recipe.tags.take(3).map((tag) {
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
                                          color:
                                              Colors.black.withOpacity(0.3),
                                          offset: const Offset(1, 1),
                                          blurRadius: 3,
                                        ),
                                        BoxShadow(
                                          color:
                                              Colors.white.withOpacity(0.05),
                                          offset: const Offset(-1, -1),
                                          blurRadius: 3,
                                        ),
                                      ]
                                    : [
                                        BoxShadow(
                                          color:
                                              Colors.black.withOpacity(0.1),
                                          offset: const Offset(1, 1),
                                          blurRadius: 3,
                                        ),
                                        BoxShadow(
                                          color:
                                              Colors.white.withOpacity(0.8),
                                          offset: const Offset(-1, -1),
                                          blurRadius: 3,
                                        ),
                                      ],
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          if (recipe.cookingTime != null) ...[
                            Icon(
                              Icons.timer_outlined,
                              size: 14.sp,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '${recipe.cookingTime}分钟',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                            SizedBox(width: 12.w),
                          ],
                          if (recipe.date != null) ...[
                            Icon(
                              Icons.calendar_today,
                              size: 14.sp,
                              color:
                                  isDark ? Colors.grey.shade400 : Colors.grey,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              _formatDate(recipe.date!),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey,
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (recipe.cookingCount > 0)
                            GestureDetector(
                              onTap: () => _navigateToCookingRecords(recipe),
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListCoverImage(Recipe recipe, bool isDark) {
    return Container(
      width: 80.w,
      height: 80.w,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3D3D3D) : const Color(0xFFD8D8D8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: recipe.coverImage != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.file(
                File(recipe.coverImage!),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildPlaceholder(isDark),
              ),
            )
          : _buildPlaceholder(isDark),
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Center(
      child: Icon(
        Icons.restaurant,
        size: 32.sp,
        color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }

  void _addCookingRecord(Recipe recipe) async {
    final record = CookingRecord(
      id: const Uuid().v4(),
      cookedAt: DateTime.now(),
      actualTime: recipe.actualTime,
    );

    final updatedRecords = [...recipe.cookingRecords, record];
    final updatedRecipe = recipe.copyWith(
      cookingRecords: updatedRecords,
      status: RecipeStatus.completed,
    );

    await context.read<RecipeProvider>().updateRecipe(updatedRecipe);

    if (mounted) {
      final isFirstCooking = recipe.cookingRecords.isEmpty;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFirstCooking
              ? '已记录「${recipe.name}」第一次制作'
              : '已记录「${recipe.name}」再次制作'),
          duration: const Duration(seconds: 1),
          action: SnackBarAction(
            label: '编辑',
            onPressed: () => _showCookingRecordDialog(updatedRecipe, record),
          ),
        ),
      );
    }
  }

  void _showCookingRecordDialog(Recipe recipe, CookingRecord record) {
    final dateController = TextEditingController(
      text:
          '${record.cookedAt.year}-${record.cookedAt.month.toString().padLeft(2, '0')}-${record.cookedAt.day.toString().padLeft(2, '0')}',
    );
    final timeController = TextEditingController(
      text: record.actualTime?.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: record.notes ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final themeProvider = context.watch<ThemeProvider>();
            final isDark = themeProvider.isDarkMode;

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismDarkShadow
                      : themeProvider.neumorphismLightShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '编辑制作记录',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _buildDialogField(
                      label: '制作日期',
                      controller: dateController,
                      icon: Icons.calendar_today,
                      isDark: isDark,
                      readOnly: true,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: record.cookedAt,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          dateController.text =
                              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          setDialogState(() {
                            record = record.copyWith(cookedAt: date);
                          });
                        }
                      },
                    ),
                    SizedBox(height: 16.h),
                    _buildDialogField(
                      label: '耗时（分钟）',
                      controller: timeController,
                      icon: Icons.timer_outlined,
                      isDark: isDark,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16.h),
                    _buildDialogField(
                      label: '备注',
                      controller: notesController,
                      icon: Icons.notes,
                      isDark: isDark,
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('取消'),
                        ),
                        SizedBox(width: 16.w),
                        ElevatedButton(
                          onPressed: () async {
                            final index = recipe.cookingRecords
                                .indexWhere((r) => r.id == record.id);
                            if (index != -1) {
                              final updatedRecord = record.copyWith(
                                cookedAt: DateTime.parse(dateController.text),
                                actualTime: timeController.text.isNotEmpty
                                    ? int.tryParse(timeController.text)
                                    : null,
                                notes: notesController.text.isNotEmpty
                                    ? notesController.text
                                    : null,
                              );
                              recipe.cookingRecords[index] = updatedRecord;
                              await context
                                  .read<RecipeProvider>()
                                  .updateRecipe(recipe);
                            }
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? ThemeProvider.darkSurface
                                : ThemeProvider.lightSurface,
                            foregroundColor: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: const Text('保存'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDialogField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool readOnly = false,
    TextInputType? keyboardType,
    VoidCallback? onTap,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20.sp, color: ThemeProvider.primaryColor),
        SizedBox(width: 12.w),
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: keyboardType,
            onTap: onTap,
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade300,
                ),
              ),
            ),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF333333),
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(Recipe recipe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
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
                    _confirmDelete(recipe);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRecipeOptions(Recipe recipe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _NeumorphicActionSheet(
        children: [
          _ActionSheetItem(
            icon: Icons.edit,
            title: '编辑',
            onTap: () {
              Navigator.pop(context);
              _navigateToEdit(recipe);
            },
          ),
          _ActionSheetItem(
            icon: Icons.history,
            title: '制作记录 (${recipe.cookingCount}次)',
            onTap: () {
              Navigator.pop(context);
              _showCookingRecordsPage(recipe);
            },
          ),
          _ActionSheetItem(
            icon: recipe.status == RecipeStatus.completed
                ? Icons.schedule
                : Icons.check_circle,
            title: recipe.status == RecipeStatus.completed ? '改为待完成' : '改为已完成',
            onTap: () {
              Navigator.pop(context);
              _toggleRecipeStatus(recipe);
            },
          ),
          _ActionSheetItem(
            icon: Icons.delete,
            title: '删除',
            isDestructive: true,
            onTap: () {
              Navigator.pop(context);
              _confirmDelete(recipe);
            },
          ),
        ],
      ),
    );
  }

  void _showCookingRecordsPage(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CookingRecordsPage(recipe: recipe),
      ),
    );
  }

  void _navigateToEdit(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecipePage(recipe: recipe),
      ),
    );
  }

  void _toggleRecipeStatus(Recipe recipe) async {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    await provider.toggleRecipeStatus(recipe.id);
  }

  Widget _buildEmptyState(RecipeFilter filter) {
    String title;
    String subtitle;

    switch (filter) {
      case RecipeFilter.completed:
        title = '还没有记录做过的菜';
        subtitle = '快去添加吧～';
        break;
      case RecipeFilter.pending:
        title = '还没有计划要做的菜';
        subtitle = '快去添加吧～';
        break;
      case RecipeFilter.all:
        title = '还没有任何菜谱';
        subtitle = '点击下方按钮开始记录';
        break;
    }

    return EmptyState(
      icon: Icons.restaurant_menu,
      title: title,
      subtitle: subtitle,
    );
  }

  void _navigateToAdd() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddRecipePage()),
    );
  }

  void _navigateToDetail(String id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RecipeDetailPage(recipeId: id)),
    );
  }

  void _navigateToCookingRecords(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CookingRecordsPage(recipe: recipe),
      ),
    );
  }

  Future<bool?> _confirmDelete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _NeumorphicDialog(
        title: '删除菜品',
        content: Text('确定要删除"${recipe.name}"吗？删除后不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Provider.of<RecipeProvider>(context, listen: false)
          .deleteRecipe(recipe.id);
    }
    return confirmed;
  }
}

class CookingRecordsPage extends StatefulWidget {
  final Recipe recipe;

  const CookingRecordsPage({super.key, required this.recipe});

  @override
  State<CookingRecordsPage> createState() => _CookingRecordsPageState();
}

class _CookingRecordsPageState extends State<CookingRecordsPage> {
  late List<CookingRecord> _records;

  @override
  void initState() {
    super.initState();
    _records = widget.recipe.cookingRecords.reversed.toList();
  }

  void _refreshRecords() {
    setState(() {
      _records = widget.recipe.cookingRecords.reversed.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.recipe.name} - 制作记录'),
      ),
      body: _records.isEmpty
          ? Center(
              child: Text(
                '暂无制作记录',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(16.r),
              itemCount: _records.length,
              itemBuilder: (context, index) {
                final record = _records[index];
                return Dismissible(
                  key: Key(record.id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (direction) async {
                    return await _confirmDelete(context, record);
                  },
                  onDismissed: (direction) {},
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: GestureDetector(
                    onTap: () => _editRecord(context, record),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: isDark
                            ? ThemeProvider.darkSurface
                            : ThemeProvider.lightSurface,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: isDark
                            ? themeProvider.neumorphismDarkShadow
                            : themeProvider.neumorphismLightShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ThemeProvider.darkSurface
                                  : ThemeProvider.lightSurface,
                              shape: BoxShape.circle,
                              boxShadow: isDark
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(2, 2),
                                        blurRadius: 4,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.05),
                                        offset: const Offset(-2, -2),
                                        blurRadius: 4,
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        offset: const Offset(2, 2),
                                        blurRadius: 4,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.9),
                                        offset: const Offset(-2, -2),
                                        blurRadius: 4,
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: Text(
                                '${_records.length - index}',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${record.cookedAt.year}-${record.cookedAt.month.toString().padLeft(2, '0')}-${record.cookedAt.day.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF333333),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  children: [
                                    if (record.actualTime != null) ...[
                                      Icon(
                                        Icons.timer_outlined,
                                        size: 14.sp,
                                        color: isDark
                                            ? Colors.grey.shade400
                                            : Colors.grey.shade600,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        '${record.actualTime}分钟',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                    if (record.notes != null &&
                                        record.notes!.isNotEmpty) ...[
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: Text(
                                          record.notes!,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: isDark
                                                ? Colors.grey.shade400
                                                : Colors.grey.shade600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, CookingRecord record) async {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: isDark
                ? ThemeProvider.darkSurface
                : ThemeProvider.lightSurface,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: isDark
                ? themeProvider.neumorphismDarkShadow
                : themeProvider.neumorphismLightShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 48.sp,
                color: Colors.red,
              ),
              SizedBox(height: 16.h),
              Text(
                '删除制作记录',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '确定要删除这条制作记录吗？',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('取消'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      widget.recipe.cookingRecords.removeWhere((r) => r.id == record.id);
                      await context.read<RecipeProvider>().updateRecipe(widget.recipe);
                      if (context.mounted) {
                        Navigator.pop(context, true);
                        _refreshRecords();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('制作记录已删除'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('删除'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return confirmed;
  }

  void _editRecord(BuildContext context, CookingRecord record) {
    final dateController = TextEditingController(
      text:
          '${record.cookedAt.year}-${record.cookedAt.month.toString().padLeft(2, '0')}-${record.cookedAt.day.toString().padLeft(2, '0')}',
    );
    final timeController = TextEditingController(
      text: record.actualTime?.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: record.notes ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final themeProvider = context.watch<ThemeProvider>();
            final isDark = themeProvider.isDarkMode;

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismDarkShadow
                      : themeProvider.neumorphismLightShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '编辑制作记录',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 20.sp,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextField(
                            controller: dateController,
                            readOnly: true,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: record.cookedAt,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                dateController.text =
                                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                              }
                            },
                            decoration: InputDecoration(
                              labelText: '制作日期',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined,
                            size: 20.sp,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextField(
                            controller: timeController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: '耗时（分钟）',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Icon(Icons.notes,
                            size: 20.sp,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextField(
                            controller: notesController,
                            decoration: InputDecoration(
                              labelText: '备注',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('取消'),
                        ),
                        SizedBox(width: 16.w),
                        ElevatedButton(
                          onPressed: () async {
                            final index = widget.recipe.cookingRecords
                                .indexWhere((r) => r.id == record.id);
                            if (index != -1) {
                              final updatedRecord = record.copyWith(
                                cookedAt: DateTime.parse(dateController.text),
                                actualTime: timeController.text.isNotEmpty
                                    ? int.tryParse(timeController.text)
                                    : null,
                                notes: notesController.text.isNotEmpty
                                    ? notesController.text
                                    : null,
                              );
                              widget.recipe.cookingRecords[index] = updatedRecord;
                              await context
                                  .read<RecipeProvider>()
                                  .updateRecipe(widget.recipe);
                            }
                            if (context.mounted) {
                              Navigator.pop(context);
                              _refreshRecords();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? ThemeProvider.darkSurface
                                : ThemeProvider.lightSurface,
                            foregroundColor: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: const Text('保存'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _NeumorphicTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;

  const _NeumorphicTextField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: isDark
            ? themeProvider.neumorphismPressedDarkShadow
            : themeProvider.neumorphismPressedLightShadow,
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(
            prefixIcon,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          hintStyle: TextStyle(
            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
          ),
        ),
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF333333),
        ),
      ),
    );
  }
}

class _NeumorphicChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NeumorphicChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? ThemeProvider.primaryColor
              : isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ThemeProvider.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? Colors.white
                : isDark
                    ? Colors.white
                    : const Color(0xFF333333),
          ),
        ),
      ),
    );
  }
}

class _NeumorphicFAB extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  const _NeumorphicFAB({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: ThemeProvider.primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ThemeProvider.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24.sp),
      ),
    );
  }
}

class _NeumorphicActionSheet extends StatelessWidget {
  final List<Widget> children;

  const _NeumorphicActionSheet({required this.children});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

class _ActionSheetItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ActionSheetItem({
    required this.icon,
    required this.title,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final color = isDestructive
        ? Colors.red
        : isDark
            ? Colors.white
            : const Color(0xFF333333);

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      onTap: onTap,
    );
  }
}

class _NeumorphicDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;

  const _NeumorphicDialog({
    required this.title,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color:
              isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isDark
              ? themeProvider.neumorphismDarkShadow
              : themeProvider.neumorphismLightShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 16),
            content,
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actions,
            ),
          ],
        ),
      ),
    );
  }
}
