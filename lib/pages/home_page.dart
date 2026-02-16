import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/pages/add_recipe_page.dart';
import 'package:taste_log/pages/recipe_detail_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/widgets/empty_state.dart';
import 'package:taste_log/widgets/recipe_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<String> _selectedTags = [];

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
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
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
                return SizedBox(
                  height: 40,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    itemCount: tags.length,
                    itemBuilder: (context, index) {
                      final tag = tags[index];
                      return _NeumorphicChip(
                        label: tag.name,
                        isSelected: _selectedTags.contains(tag.name),
                        onTap: () => toggleTag(tag.name),
                      );
                    },
                  ),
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
                    child: GridView.builder(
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
                          onLongPress: () => _showRecipeOptions(recipe),
                          child: Dismissible(
                            key: Key(recipe.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (direction) async {
                              return await _confirmDelete(recipe);
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            child: RecipeCard(
                              recipe: recipe,
                              onTap: () => _navigateToDetail(recipe.id),
                              onDelete: () => _confirmDelete(recipe),
                            ),
                          ),
                        );
                      },
                    ),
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
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: ThemeProvider.primaryColor,
          borderRadius: BorderRadius.circular(25.r),
          boxShadow: [
            BoxShadow(
              color: ThemeProvider.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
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
