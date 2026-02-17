import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/pages/add_recipe_page.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class RecipeDetailPage extends StatefulWidget {
  final String recipeId;

  const RecipeDetailPage({super.key, required this.recipeId});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  Recipe? _recipe;
  int _currentImageIndex = 0;
  final GlobalKey _exportKey = GlobalKey();
  bool _isExporting = false;
  bool _showNotes = true;
  bool _showCookingTime = true;
  bool _isHighQuality = true;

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
                  if (recipe.cookingTime != null)
                    _buildCookingTime(recipe, isCompleted),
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
        Icon(Icons.timer_outlined,
            size: 16.sp, color: ThemeProvider.primaryColor),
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
      final dateStr =
          '${recipe.date!.year}-${recipe.date!.month.toString().padLeft(2, '0')}-${recipe.date!.day.toString().padLeft(2, '0')}';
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
    final steps =
        content.split('\n').where((s) => s.trim().isNotEmpty).toList();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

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
            final stepImages = _recipe!.stepImages
                .where((si) => si.stepIndex == index)
                .toList();

            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismDarkShadow
                      : themeProvider.neumorphismLightShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24.w,
                          height: 24.w,
                          decoration: BoxDecoration(
                            color: ThemeProvider.primaryColor,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildStepTextWithTimer(step),
                        ),
                      ],
                    ),
                    if (stepImages.isNotEmpty) ...[
                      SizedBox(height: 10.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: stepImages.map((si) {
                          return GestureDetector(
                            onTap: () => _showFullImage(
                              stepImages.map((s) => s.imagePath).toList(),
                              stepImages.indexOf(si),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.file(
                                File(si.imagePath),
                                width: 80.w,
                                height: 80.w,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 80.w,
                                  height: 80.w,
                                  color: Colors.grey.shade300,
                                  child: Icon(Icons.broken_image,
                                      size: 24.sp, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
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
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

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
                onPressed: () => _showShareOptions(recipe),
                icon: const Icon(Icons.share),
                label: const Text('分享'),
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

  Future<void> _exportAsImage(Recipe recipe) async {
    final buffer = StringBuffer();
    buffer.writeln('【${recipe.name}】');
    buffer.writeln();

    if (recipe.tags.isNotEmpty) {
      buffer.writeln('标签: ${recipe.tags.join('、')}');
      buffer.writeln();
    }

    if (recipe.ingredients != null && recipe.ingredients!.isNotEmpty) {
      buffer.writeln('【食材清单】');
      buffer.writeln(recipe.ingredients);
      buffer.writeln();
    }

    if (recipe.steps != null && recipe.steps!.isNotEmpty) {
      buffer.writeln('【做法步骤】');
      final steps =
          recipe.steps!.split('\n').where((s) => s.trim().isNotEmpty).toList();
      for (int i = 0; i < steps.length; i++) {
        buffer.writeln('${i + 1}. ${steps[i]}');
      }
      buffer.writeln();
    }

    if (recipe.notes != null && recipe.notes!.isNotEmpty) {
      buffer.writeln('【备注/心得】');
      buffer.writeln(recipe.notes);
    }

    buffer.writeln();
    buffer.writeln('—— 味记 · TasteLog');

    await Share.share(buffer.toString(), subject: recipe.name);
  }

  void _showShareOptions(Recipe recipe) {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color:
              isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              '分享方式',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),
            _buildShareOption(
              icon: Icons.copy,
              title: '复制全部内容',
              subtitle: '复制菜品信息为文本',
              onTap: () {
                Navigator.pop(context);
                _copyAllContent(recipe);
              },
              isDark: isDark,
            ),
            SizedBox(height: 12.h),
            _buildShareOption(
              icon: Icons.image_outlined,
              title: '导出为图片',
              subtitle: '生成精美图片保存或分享',
              onTap: () {
                Navigator.pop(context);
                _showExportDialog(recipe);
              },
              isDark: isDark,
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color:
              isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(2, 2),
                    blurRadius: 6,
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.05),
                    offset: const Offset(-2, -2),
                    blurRadius: 6,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    offset: const Offset(2, 2),
                    blurRadius: 8,
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.9),
                    offset: const Offset(-2, -2),
                    blurRadius: 8,
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: ThemeProvider.primaryColor, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDialog(Recipe recipe) {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: isDark
                    ? ThemeProvider.darkSurface
                    : ThemeProvider.lightSurface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    '导出为图片',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  _buildExportOption(
                    '包含备注/心得',
                    _showNotes,
                    (value) => setModalState(() => _showNotes = value),
                    isDark,
                  ),
                  _buildExportOption(
                    '包含菜品耗时',
                    _showCookingTime,
                    (value) => setModalState(() => _showCookingTime = value),
                    isDark,
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Text('分辨率：', style: TextStyle(fontSize: 14.sp)),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Row(
                          children: [
                            _buildQualityOption(
                                '标清', false, isDark, setModalState),
                            SizedBox(width: 12.w),
                            _buildQualityOption(
                                '高清', true, isDark, setModalState),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: _isExporting
                          ? null
                          : () {
                              Navigator.pop(context);
                              _exportRecipeToImage(recipe);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ThemeProvider.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: _isExporting
                          ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text('确认导出', style: TextStyle(fontSize: 16.sp)),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExportOption(
    String title,
    bool value,
    Function(bool) onChanged,
    bool isDark,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: TextStyle(fontSize: 14.sp)),
          ),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: Container(
              width: 48.w,
              height: 28.h,
              decoration: BoxDecoration(
                color:
                    value ? ThemeProvider.primaryColor : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 24.w,
                  height: 24.w,
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityOption(
    String label,
    bool isHigh,
    bool isDark,
    StateSetter setModalState,
  ) {
    final isSelected = _isHighQuality == isHigh;
    return Expanded(
      child: GestureDetector(
        onTap: () => setModalState(() => _isHighQuality = isHigh),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected
                ? ThemeProvider.primaryColor.withOpacity(0.1)
                : Colors.transparent,
            border: Border.all(
              color: isSelected
                  ? ThemeProvider.primaryColor
                  : Colors.grey.shade300,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: isSelected ? ThemeProvider.primaryColor : null,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportRecipeToImage(Recipe recipe) async {
    setState(() => _isExporting = true);

    try {
      final hasEnoughSpace = await _checkStorageSpace();
      if (!hasEnoughSpace) {
        setState(() => _isExporting = false);
        return;
      }

      final hasPermission = await _checkStoragePermission();
      if (!hasPermission) {
        setState(() => _isExporting = false);
        return;
      }

      final themeProvider = context.read<ThemeProvider>();
      final isDark = themeProvider.isDarkMode;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            padding: EdgeInsets.all(24.r),
            decoration: BoxDecoration(
              color: isDark ? ThemeProvider.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                SizedBox(height: 16.h),
                Text('正在生成图片...', style: TextStyle(fontSize: 14.sp)),
              ],
            ),
          ),
        ),
      );

      final pixelRatio = _isHighQuality ? 3.0 : 1.5;
      final imageWidth = _isHighQuality ? 1080.0 : 720.0;

      final content = _buildExportImageContent(recipe, isDark, imageWidth);

      final pngBytes = await _widgetToPngBytes(content, imageWidth, pixelRatio);

      final now = DateTime.now();
      final fileName =
          '${recipe.name}_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';

      final appDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${appDir.path}/tasteLog/export_image');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      final localFile = File('${exportDir.path}/$fileName.jpg');
      await localFile.writeAsBytes(pngBytes);

      await Gal.putImage(localFile.path, album: '味记·TasteLog');

      Navigator.pop(context);

      _showExportSuccessDialog(localFile.path, recipe.name);
    } catch (e) {
      Navigator.pop(context);
      _showExportErrorDialog(e.toString());
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<bool> _checkStorageSpace() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final stat = await appDir.stat();

      return true;
    } catch (e) {
      return true;
    }
  }

  Future<bool> _checkStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await Future.value(
        Permission.photos.request(),
      );

      if (androidInfo.isGranted) {
        return true;
      }

      if (androidInfo.isPermanentlyDenied) {
        _showPermissionDeniedDialog();
        return false;
      }

      final result = await Permission.photos.request();
      if (result.isGranted) {
        return true;
      }

      _showPermissionDeniedDialog();
      return false;
    }
    return true;
  }

  void _showPermissionDeniedDialog() {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? ThemeProvider.darkSurface : Colors.white,
        title: const Text('权限被拒绝'),
        content: const Text('存储权限被拒绝，无法保存图片。请在设置中开启权限。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('去设置'),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> _widgetToPngBytes(
      Widget widget, double width, double pixelRatio) async {
    final repaintKey = GlobalKey();

    final overlay = OverlayEntry(
      builder: (context) => Positioned(
        left: -10000,
        top: -10000,
        child: SizedBox(
          width: width,
          child: Material(
            color: Colors.transparent,
            child: RepaintBoundary(
              key: repaintKey,
              child: widget,
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlay);

    await Future.delayed(const Duration(milliseconds: 200));

    try {
      final renderObject = repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (renderObject == null) {
        overlay.remove();
        throw Exception('无法找到渲染对象');
      }

      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      overlay.remove();

      if (byteData == null) {
        throw Exception('无法生成图片数据');
      }

      return byteData.buffer.asUint8List();
    } catch (e) {
      overlay.remove();
      rethrow;
    }
  }

  Widget _buildExportImageContent(Recipe recipe, bool isDark, double width) {
    final bgColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
    final cardColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF333333);
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final primaryColor = ThemeProvider.primaryColor;

    return Container(
      width: width,
      color: bgColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(2, 2),
                        blurRadius: 6,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.05),
                        offset: const Offset(-2, -2),
                        blurRadius: 6,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        offset: const Offset(2, 2),
                        blurRadius: 8,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.9),
                        offset: const Offset(-2, -2),
                        blurRadius: 8,
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (recipe.coverImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(recipe.coverImage!),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                if (recipe.coverImage != null) const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        recipe.name,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: recipe.status == RecipeStatus.completed
                            ? Colors.green
                            : Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        recipe.status == RecipeStatus.completed ? '已完成' : '待完成',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                if (recipe.tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: recipe.tags.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(fontSize: 11, color: primaryColor),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    if (recipe.difficulty != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.signal_cellular_alt,
                              size: 14, color: subTextColor),
                          const SizedBox(width: 4),
                          Text('难度：${recipe.difficulty!}',
                              style:
                                  TextStyle(fontSize: 12, color: subTextColor)),
                        ],
                      ),
                    if (_showCookingTime && recipe.cookingTime != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timer_outlined,
                              size: 14, color: subTextColor),
                          const SizedBox(width: 4),
                          Text('耗时：${recipe.cookingTime}分钟',
                              style:
                                  TextStyle(fontSize: 12, color: subTextColor)),
                        ],
                      ),
                    if (recipe.date != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 14, color: subTextColor),
                          const SizedBox(width: 4),
                          Text(_formatExportDate(recipe.date!),
                              style:
                                  TextStyle(fontSize: 12, color: subTextColor)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (recipe.ingredients != null && recipe.ingredients!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildExportSectionCard(
              '食材清单',
              recipe.ingredients!,
              cardColor,
              subTextColor,
              isDark,
            ),
          ],
          if (recipe.steps != null && recipe.steps!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildExportStepsCard(
              recipe,
              cardColor,
              textColor,
              subTextColor,
              isDark,
              width,
            ),
          ],
          if (_showNotes &&
              recipe.notes != null &&
              recipe.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildExportSectionCard(
              '备注/心得',
              recipe.notes!,
              cardColor,
              subTextColor,
              isDark,
            ),
          ],
          const SizedBox(height: 20),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.restaurant_menu, size: 14, color: primaryColor),
                const SizedBox(width: 6),
                Text(
                  '味记 · TasteLog',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportSectionCard(
    String title,
    String content,
    Color cardColor,
    Color subTextColor,
    bool isDark,
  ) {
    final dividerColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(1, 1),
                  blurRadius: 4,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  offset: const Offset(1, 1),
                  blurRadius: 4,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: ThemeProvider.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: dividerColor),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(fontSize: 13, height: 1.6, color: subTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildExportStepsCard(
    Recipe recipe,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    bool isDark,
    double width,
  ) {
    final steps =
        recipe.steps!.split('\n').where((s) => s.trim().isNotEmpty).toList();
    final dividerColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  offset: const Offset(1, 1),
                  blurRadius: 4,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  offset: const Offset(1, 1),
                  blurRadius: 4,
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '做法步骤',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: ThemeProvider.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: dividerColor),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final stepImages =
                recipe.stepImages.where((si) => si.stepIndex == index).toList();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: ThemeProvider.primaryColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          step,
                          style: TextStyle(
                              fontSize: 13, height: 1.5, color: subTextColor),
                        ),
                      ),
                    ],
                  ),
                  if (stepImages.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: stepImages.map((si) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(si.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey.shade300,
                              child: Icon(Icons.broken_image,
                                  size: 20, color: Colors.grey.shade500),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatExportDate(DateTime date) {
    return '${date.year}年${date.month}月${date.day}日';
  }

  void _showExportSuccessDialog(String filePath, String recipeName) {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? ThemeProvider.darkSurface : Colors.white,
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 24.sp),
            SizedBox(width: 8.w),
            const Text('导出成功'),
          ],
        ),
        content: Text('图片已保存至相册「味记·TasteLog」文件夹'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Share.shareXFiles([XFile(filePath)], text: recipeName);
            },
            child: const Text('分享'),
          ),
        ],
      ),
    );
  }

  void _showExportErrorDialog(String error) {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? ThemeProvider.darkSurface : Colors.white,
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 24.sp),
            SizedBox(width: 8.w),
            const Text('导出失败'),
          ],
        ),
        content: Text('导出失败：$error'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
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
