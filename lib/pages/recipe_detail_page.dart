import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/pages/add_recipe_page.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:gal/gal.dart';

class RecipeDetailPage extends StatefulWidget {
  final String recipeId;

  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  Recipe? _recipe;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRecipe();
  }

  void _loadRecipe() {
    _recipe = context.read<RecipeProvider>().getRecipeById(widget.recipeId);
  }

  @override
  Widget build(BuildContext context) {
    if (_recipe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('菜品详情')),
        body: const Center(child: Text('菜品不存在')),
      );
    }

    final recipe = _recipe!;
    final isCompleted = recipe.status == RecipeStatus.completed;
    final statusColor = isCompleted ? Colors.green : Colors.grey;
    final statusText = isCompleted ? '已完成' : '待完成';
    final dateLabel = isCompleted ? '制作日期' : '计划日期';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.h,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImageGallery(recipe),
            ),
            actions: [
              Container(
                margin: EdgeInsets.only(right: 16.w),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle(recipe),
                  SizedBox(height: 8.h),
                  if (recipe.tags.isNotEmpty) _buildTags(recipe),
                  SizedBox(height: 8.h),
                  if (recipe.difficulty != null) _buildDifficulty(recipe),
                  SizedBox(height: 8.h),
                  if (recipe.cookingTime != null) _buildCookingTime(recipe, isCompleted),
                  SizedBox(height: 8.h),
                  if (recipe.date != null) _buildDate(recipe, dateLabel),
                  SizedBox(height: 16.h),
                  _buildCopyAllButton(recipe),
                  SizedBox(height: 24.h),
                  if (recipe.ingredients != null &&
                      recipe.ingredients!.isNotEmpty)
                    _buildSection('食材清单', recipe.ingredients!),
                  if (recipe.steps != null && recipe.steps!.isNotEmpty)
                    _buildStepsSection(recipe.steps!),
                  if (recipe.notes != null && recipe.notes!.isNotEmpty)
                    _buildSection('备注/心得', recipe.notes!),
                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(recipe),
    );
  }

  Widget _buildImageGallery(Recipe recipe) {
    if (recipe.images.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: Icon(Icons.restaurant, size: 80.sp, color: Colors.grey.shade400),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        PageView.builder(
          onPageChanged: (index) => setState(() => _currentImageIndex = index),
          itemCount: recipe.images.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => _showFullImage(recipe.images, index),
              onLongPress: () => _showImageOptions(recipe.images[index]),
              child: Image.file(
                File(recipe.images[index]),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image),
                ),
              ),
            );
          },
        ),
        if (recipe.images.length > 1)
          Positioned(
            bottom: 16.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                recipe.images.length,
                (index) => Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTitle(Recipe recipe) {
    return Text(
      recipe.name,
      style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTags(Recipe recipe) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 4.h,
      children: recipe.tags.map((tag) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            tag,
            style: TextStyle(
              fontSize: 12.sp,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDifficulty(Recipe recipe) {
    Color difficultyColor;
    switch (recipe.difficulty) {
      case '简单':
        difficultyColor = Colors.green;
        break;
      case '中等':
        difficultyColor = Colors.orange;
        break;
      case '困难':
        difficultyColor = Colors.red;
        break;
      default:
        difficultyColor = Colors.grey;
    }

    return Row(
      children: [
        Icon(Icons.local_fire_department, size: 16.sp, color: difficultyColor),
        SizedBox(width: 4.w),
        Text(
          '难度: ${recipe.difficulty}',
          style: TextStyle(fontSize: 14.sp, color: difficultyColor),
        ),
      ],
    );
  }

  Widget _buildCookingTime(Recipe recipe, bool isCompleted) {
    final timeLabel = isCompleted ? '实际耗时' : '预估耗时';
    final timeValue = recipe.cookingTime;
    if (timeValue == null) return const SizedBox.shrink();

    return Row(
      children: [
        Icon(Icons.timer_outlined, size: 16.sp, color: ThemeProvider.primaryColor),
        SizedBox(width: 4.w),
        Text(
          '$timeLabel: $timeValue 分钟',
          style: TextStyle(fontSize: 14.sp, color: ThemeProvider.primaryColor),
        ),
      ],
    );
  }

  Widget _buildDate(Recipe recipe, String label) {
    final dateStr =
        '${recipe.date!.year}-${recipe.date!.month.toString().padLeft(2, '0')}-${recipe.date!.day.toString().padLeft(2, '0')}';
    return Row(
      children: [
        Icon(Icons.calendar_today, size: 16.sp, color: Colors.grey),
        SizedBox(width: 8.w),
        Text(
          '$label: $dateStr',
          style: TextStyle(fontSize: 14.sp, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildCopyAllButton(Recipe recipe) {
    return OutlinedButton.icon(
      onPressed: () => _copyAllContent(recipe),
      icon: const Icon(Icons.copy),
      label: const Text('复制全部内容'),
    );
  }

  void _copyAllContent(Recipe recipe) {
    final buffer = StringBuffer();
    buffer.writeln('【${recipe.name}】');
    buffer.writeln();
    
    if (recipe.tags.isNotEmpty) {
      buffer.writeln('标签：${recipe.tags.join('、')}');
    }
    
    if (recipe.difficulty != null) {
      buffer.writeln('难度：${recipe.difficulty}');
    }
    
    if (recipe.cookingTime != null) {
      final isCompleted = recipe.status == RecipeStatus.completed;
      final timeLabel = isCompleted ? '实际耗时' : '预估耗时';
      buffer.writeln('$timeLabel：${recipe.cookingTime}分钟');
    }
    
    if (recipe.date != null) {
      final dateStr = '${recipe.date!.year}-${recipe.date!.month.toString().padLeft(2, '0')}-${recipe.date!.day.toString().padLeft(2, '0')}';
      buffer.writeln('日期：$dateStr');
    }
    
    buffer.writeln();
    
    if (recipe.ingredients != null && recipe.ingredients!.isNotEmpty) {
      buffer.writeln('【食材清单】');
      buffer.writeln(recipe.ingredients);
      buffer.writeln();
    }
    
    if (recipe.steps != null && recipe.steps!.isNotEmpty) {
      buffer.writeln('【做法步骤】');
      buffer.writeln(recipe.steps);
      buffer.writeln();
    }
    
    if (recipe.notes != null && recipe.notes!.isNotEmpty) {
      buffer.writeln('【备注/心得】');
      buffer.writeln(recipe.notes);
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制全部内容到剪贴板')),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: content));
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
                },
                child: Icon(Icons.copy, size: 18.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          SelectableText(
            content,
            style: TextStyle(fontSize: 14.sp, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsSection(String content) {
    final steps = content.split('\n').where((s) => s.trim().isNotEmpty).toList();
    
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '做法步骤',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: content));
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
                },
                child: Icon(Icons.copy, size: 18.sp, color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildStepTextWithTimer(step),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: 12.h),
          _buildQuickTimerButtons(),
        ],
      ),
    );
  }

  Widget _buildStepTextWithTimer(String step) {
    final timerPattern = RegExp(r'(\d+)\s*(分钟|秒)');
    final matches = timerPattern.allMatches(step);
    
    if (matches.isEmpty) {
      return SelectableText(
        step,
        style: TextStyle(fontSize: 14.sp, height: 1.6),
      );
    }
    
    final spans = <TextSpan>[];
    int lastEnd = 0;
    
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: step.substring(lastEnd, match.start),
          style: TextStyle(fontSize: 14.sp, height: 1.6),
        ));
      }
      
      final timeText = match.group(0)!;
      final timeValue = int.parse(match.group(1)!);
      final timeUnit = match.group(2)!;
      final minutes = timeUnit == '分钟' ? timeValue : (timeValue / 60).round();
      
      spans.add(TextSpan(
        text: timeText,
        style: TextStyle(
          fontSize: 14.sp,
          height: 1.6,
          color: const Color(0xFFFF8C42),
          fontWeight: FontWeight.w500,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () => _openTimerWithPreset(minutes),
      ));
      
      lastEnd = match.end;
    }
    
    if (lastEnd < step.length) {
      spans.add(TextSpan(
        text: step.substring(lastEnd),
        style: TextStyle(fontSize: 14.sp, height: 1.6),
      ));
    }
    
    return SelectableText.rich(
      TextSpan(children: spans),
    );
  }

  Widget _buildQuickTimerButtons() {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [5, 10, 15, 20, 30].map((minutes) {
        return ActionChip(
          avatar: const Icon(Icons.timer, size: 16),
          label: Text('$minutes分钟'),
          onPressed: () => _openTimerWithPreset(minutes),
        );
      }).toList(),
    );
  }

  void _openTimerWithPreset(int minutes) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TimerPage(presetMinutes: minutes),
      ),
    );
  }

  void _showImageOptions(String imagePath) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: const Text('保存图片到相册'),
              onTap: () {
                Navigator.pop(context);
                _saveImageToGallery(imagePath);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveImageToGallery(String imagePath) async {
    try {
      await Gal.putImage(imagePath, album: '味记');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('图片已保存到相册')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  Widget _buildBottomBar(Recipe recipe) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TimerPage()),
                ),
                icon: const Icon(Icons.timer),
                label: const Text('计时'),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _navigateToEdit(recipe),
                icon: const Icon(Icons.edit),
                label: const Text('编辑'),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(recipe),
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text('删除', style: TextStyle(color: Colors.red)),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _toggleStatus(recipe),
                icon: Icon(
                  recipe.status == RecipeStatus.completed
                      ? Icons.schedule
                      : Icons.check_circle,
                ),
                label: Text(
                  recipe.status == RecipeStatus.completed ? '待完成' : '已完成',
                  style: TextStyle(fontSize: 11.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullImage(List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FullImagePage(images: images, initialIndex: initialIndex),
      ),
    );
  }

  Future<void> _navigateToEdit(Recipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddRecipePage(recipe: recipe)),
    );
    setState(() => _loadRecipe());
  }

  Future<void> _confirmDelete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除菜品'),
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

    if (confirmed == true && mounted) {
      await context.read<RecipeProvider>().deleteRecipe(recipe.id);
      Navigator.pop(context);
    }
  }

  Future<void> _toggleStatus(Recipe recipe) async {
    await context.read<RecipeProvider>().toggleRecipeStatus(recipe.id);
    setState(() => _loadRecipe());
  }
}

class FullImagePage extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullImagePage({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullImagePage> createState() => _FullImagePageState();
}

class _FullImagePageState extends State<FullImagePage> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1}/${widget.images.length}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_alt),
            onPressed: () => _saveCurrentImage(),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: widget.images.length,
        itemBuilder: (context, index) {
          return Center(
            child: InteractiveViewer(
              child: Image.file(
                File(widget.images[index]),
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveCurrentImage() async {
    try {
      await Gal.putImage(widget.images[_currentIndex], album: '味记');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('图片已保存到相册')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }
}
