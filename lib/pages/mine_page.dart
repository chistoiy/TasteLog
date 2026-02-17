import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/pages/tag_manage_page.dart';
import 'package:taste_log/pages/food_stock_page.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/pages/time_statistics_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/providers/food_stock_provider.dart';
import 'package:taste_log/services/storage_service.dart';

class MinePage extends StatefulWidget {
  const MinePage({super.key});

  @override
  State<MinePage> createState() => _MinePageState();
}

class _MinePageState extends State<MinePage> {
  String _cacheSize = '计算中...';

  @override
  void initState() {
    super.initState();
    _calculateCacheSize();
  }

  Future<void> _calculateCacheSize() async {
    final size = await StorageService.instance.getImageCacheSize();
    final sizeInMB = size / (1024 * 1024);
    setState(() {
      _cacheSize = '${sizeInMB.toStringAsFixed(2)} MB';
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: EdgeInsets.all(16.r),
        children: [
          _buildHeader(isDark, themeProvider),
          SizedBox(height: 24.h),
          _buildFeatureSection(isDark),
          SizedBox(height: 16.h),
          _buildDataSection(isDark),
          SizedBox(height: 16.h),
          _buildSettingsSection(isDark),
          SizedBox(height: 16.h),
          _buildAboutSection(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, ThemeProvider themeProvider) {
    return Consumer2<RecipeProvider, FoodStockProvider>(
      builder: (context, recipeProvider, foodStockProvider, child) {
        final completedRecipes = recipeProvider.recipes
            .where((r) =>
                r.status == RecipeStatus.completed && r.actualTime != null)
            .toList();
        final avgTime = completedRecipes.isNotEmpty
            ? (completedRecipes
                        .map((r) => r.actualTime!)
                        .reduce((a, b) => a + b) /
                    completedRecipes.length)
                .toStringAsFixed(1)
            : '--';

        final totalCookingCount = recipeProvider.recipes
            .fold<int>(0, (sum, recipe) => sum + recipe.cookingCount);

        return Container(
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
            children: [
              Text(
                '味记 · TasteLog',
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF333333),
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(
                    '做过',
                    recipeProvider.completedCount.toString(),
                    isDark,
                  ),
                  _buildStatDivider(isDark),
                  _buildStatItem(
                    '制作次数',
                    totalCookingCount.toString(),
                    isDark,
                  ),
                  _buildStatDivider(isDark),
                  _buildStatItem(
                    '计划',
                    recipeProvider.pendingCount.toString(),
                    isDark,
                  ),
                  _buildStatDivider(isDark),
                  _buildStatItem(
                    '食材',
                    foodStockProvider.foodItems.length.toString(),
                    isDark,
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismPressedDarkShadow
                      : themeProvider.neumorphismPressedLightShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 16.sp,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '平均耗时: $avgTime 分钟',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatDivider(bool isDark) {
    return Container(
      width: 1.w,
      height: 40.h,
      color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
    );
  }

  Widget _buildStatItem(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF333333),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureSection(bool isDark) {
    return _NeumorphicSection(
      title: '功能',
      isDark: isDark,
      children: [
        _NeumorphicListTile(
          icon: Icons.label_outline,
          title: '标签管理',
          subtitle: '管理菜品标签',
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TagManagePage()),
          ),
        ),
        _NeumorphicListTile(
          icon: Icons.kitchen,
          title: '食材库存',
          subtitle: '管理家中食材',
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FoodStockPage()),
          ),
        ),
        _NeumorphicListTile(
          icon: Icons.timer_outlined,
          title: '烹饪计时器',
          subtitle: '快速启动计时',
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TimerPage()),
          ),
        ),
        _NeumorphicListTile(
          icon: Icons.analytics_outlined,
          title: '耗时统计',
          subtitle: '查看菜品耗时分析',
          isDark: isDark,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TimeStatisticsPage()),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSection(bool isDark) {
    return _NeumorphicSection(
      title: '数据管理',
      isDark: isDark,
      children: [
        _NeumorphicListTile(
          icon: Icons.file_upload,
          title: '导出数据',
          subtitle: '导出菜谱数据到文件',
          isDark: isDark,
          onTap: _exportData,
        ),
        _NeumorphicListTile(
          icon: Icons.file_download,
          title: '导入数据',
          subtitle: '从文件导入菜谱数据',
          isDark: isDark,
          onTap: _importData,
        ),
        _NeumorphicListTile(
          icon: Icons.cleaning_services,
          title: '清除图片缓存',
          subtitle: '当前缓存: $_cacheSize',
          isDark: isDark,
          onTap: _clearCache,
        ),
        _NeumorphicListTile(
          icon: Icons.delete_forever,
          title: '清空所有数据',
          subtitle: '删除所有菜谱和图片',
          isDark: isDark,
          isDestructive: true,
          onTap: _confirmClearAllData,
        ),
      ],
    );
  }

  Widget _buildSettingsSection(bool isDark) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return _NeumorphicSection(
          title: '界面设置',
          isDark: isDark,
          children: [
            _NeumorphicListTile(
              icon: Icons.palette,
              title: '主题模式',
              subtitle: _getThemeModeText(themeProvider.themeMode),
              isDark: isDark,
              onTap: () => _showThemeDialog(themeProvider, isDark),
            ),
            _NeumorphicListTile(
              icon: Icons.text_fields,
              title: '字体大小',
              subtitle: _getFontSizeText(themeProvider.fontSize),
              isDark: isDark,
              onTap: () => _showFontSizeDialog(themeProvider, isDark),
            ),
            _NeumorphicSwitchTile(
              icon: Icons.timer_outlined,
              title: '计时器悬浮窗',
              subtitle: '计时中在App内显示悬浮计时器',
              isDark: isDark,
              value: themeProvider.showTimerFloat,
              onChanged: (value) => themeProvider.setShowTimerFloat(value),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAboutSection(bool isDark) {
    return _NeumorphicSection(
      title: '关于',
      isDark: isDark,
      children: [
        _NeumorphicListTile(
          icon: Icons.info_outline,
          title: '版本号',
          subtitle: '1.0.0',
          isDark: isDark,
        ),
        _NeumorphicListTile(
          icon: Icons.restaurant_menu,
          title: '关于味记',
          subtitle: '记录每一份烟火味，留存自己的烹饪时光',
          isDark: isDark,
        ),
      ],
    );
  }

  String _getFontSizeText(FontSize size) {
    switch (size) {
      case FontSize.small:
        return '小';
      case FontSize.medium:
        return '中';
      case FontSize.large:
        return '大';
    }
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }

  void _showFontSizeDialog(ThemeProvider themeProvider, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => _NeumorphicDialog(
        title: '选择字体大小',
        isDark: isDark,
        children: [
          _buildFontSizeOption(themeProvider, FontSize.small, '小', isDark),
          _buildFontSizeOption(themeProvider, FontSize.medium, '中', isDark),
          _buildFontSizeOption(themeProvider, FontSize.large, '大', isDark),
        ],
      ),
    );
  }

  Widget _buildFontSizeOption(
    ThemeProvider themeProvider,
    FontSize size,
    String label,
    bool isDark,
  ) {
    final isSelected = themeProvider.fontSize == size;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF333333),
        ),
      ),
      trailing: isSelected
          ? Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            )
          : null,
      onTap: () {
        themeProvider.setFontSize(size);
        Navigator.pop(context);
      },
    );
  }

  void _showThemeDialog(ThemeProvider themeProvider, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => _NeumorphicDialog(
        title: '选择主题模式',
        isDark: isDark,
        children: [
          _buildThemeOption(
            themeProvider,
            ThemeMode.system,
            '跟随系统',
            Icons.brightness_auto,
            isDark,
          ),
          _buildThemeOption(
            themeProvider,
            ThemeMode.light,
            '浅色模式',
            Icons.light_mode,
            isDark,
          ),
          _buildThemeOption(
            themeProvider,
            ThemeMode.dark,
            '深色模式',
            Icons.dark_mode,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    ThemeProvider themeProvider,
    ThemeMode mode,
    String label,
    IconData icon,
    bool isDark,
  ) {
    final isSelected = themeProvider.themeMode == mode;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? ThemeProvider.primaryColor.withOpacity(0.15)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isSelected
              ? ThemeProvider.primaryColor
              : (isDark ? Colors.white : const Color(0xFF333333)),
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF333333),
        ),
      ),
      trailing: isSelected
          ? Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            )
          : null,
      onTap: () {
        themeProvider.setThemeMode(mode);
        Navigator.pop(context);
      },
    );
  }

  Future<void> _exportData() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final zipBytes = await StorageService.instance.exportDataWithImages();

      if (!mounted) return;
      Navigator.pop(context);

      if (zipBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('导出失败：无法生成数据')),
        );
        return;
      }

      final fileName =
          'tastelog_${DateTime.now().toString().replaceAll(':', '-').replaceAll(' ', '_').split('.').first}.zip';

      String? filePath = await FilePicker.platform.saveFile(
        dialogTitle: '导出数据（包含图片）',
        fileName: fileName,
        bytes: zipBytes,
      );

      if (mounted) {
        if (filePath != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('数据导出成功\n保存至: $filePath')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('导出已取消')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip', 'json'],
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final filePath = result.files.first.path;
      if (filePath == null) return;

      final file = File(filePath);
      final extension = filePath.toLowerCase().split('.').last;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      bool success = false;

      if (extension == 'zip') {
        final bytes = await file.readAsBytes();
        success = await StorageService.instance.importDataWithImages(bytes);
      } else if (extension == 'json') {
        final data =
            await StorageService.instance.readImportFileFromPath(filePath);
        if (data != null) {
          await StorageService.instance.importAllData(data);
          success = true;
        }
      }

      if (!mounted) return;
      Navigator.pop(context);

      if (success) {
        await context.read<RecipeProvider>().loadRecipes();
        await context.read<FoodStockProvider>().loadFoodItems();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('数据导入成功')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('导入失败：无法读取文件')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败: $e')),
        );
      }
    }
  }

  Future<void> _confirmClearAllData() async {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _NeumorphicDialog(
        title: '清空所有数据',
        isDark: isDark,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '确定要清空所有数据吗？此操作不可恢复，所有菜谱和图片都将被删除。',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('清空'),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await StorageService.instance.clearAllData();
      await context.read<RecipeProvider>().loadRecipes();
      await context.read<FoodStockProvider>().loadFoodItems();
      _calculateCacheSize();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('数据已清空')),
        );
      }
    }
  }

  Future<void> _clearCache() async {
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _NeumorphicDialog(
        title: '清除图片缓存',
        isDark: isDark,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '确定要清除图片缓存吗？当前缓存大小: $_cacheSize',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('清除'),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await StorageService.instance.clearImageCache();
      await context.read<RecipeProvider>().loadRecipes();
      _calculateCacheSize();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('缓存已清除')),
        );
      }
    }
  }
}

class _NeumorphicSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;

  const _NeumorphicSection({
    required this.title,
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color:
                isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: isDark
                ? themeProvider.neumorphismDarkShadow
                : themeProvider.neumorphismLightShadow,
          ),
          child: Column(
            children: _insertDividers(children, isDark),
          ),
        ),
      ],
    );
  }

  List<Widget> _insertDividers(List<Widget> children, bool isDark) {
    final result = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      result.add(children[i]);
      if (i < children.length - 1) {
        result.add(Padding(
          padding: EdgeInsets.only(left: 60.w),
          child: Divider(
            height: 1,
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.05),
          ),
        ));
      }
    }
    return result;
  }
}

class _NeumorphicListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final bool isDestructive;
  final VoidCallback? onTap;

  const _NeumorphicListTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    this.isDestructive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final color = isDestructive
        ? Colors.red
        : isDark
            ? Colors.grey.shade300
            : Colors.grey.shade700;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark
              ? ThemeProvider.darkSurface
              : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDark
              ? themeProvider.neumorphismPressedDarkShadow
              : themeProvider.neumorphismPressedLightShadow,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF333333),
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          fontSize: 12.sp,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }
}

class _NeumorphicSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NeumorphicSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final color = isDark ? Colors.grey.shade300 : Colors.grey.shade700;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark
              ? ThemeProvider.darkSurface
              : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isDark
              ? themeProvider.neumorphismPressedDarkShadow
              : themeProvider.neumorphismPressedLightShadow,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF333333),
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          fontSize: 12.sp,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: ThemeProvider.primaryColor,
      ),
    );
  }
}

class _NeumorphicDialog extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;

  const _NeumorphicDialog({
    required this.title,
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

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
            ...children,
          ],
        ),
      ),
    );
  }
}
