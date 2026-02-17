import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/models/tag_category.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/services/storage_service.dart';
import 'package:taste_log/widgets/image_picker_widget.dart';
import 'package:uuid/uuid.dart';

class AddRecipePage extends StatefulWidget {
  final Recipe? recipe;

  const AddRecipePage({super.key, this.recipe});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagController = TextEditingController();
  final _timeController = TextEditingController();

  RecipeStatus _status = RecipeStatus.completed;
  DateTime? _selectedDate;
  List<String> _images = [];
  int _coverIndex = 0;
  bool _isEditing = false;
  String? _difficulty;
  List<String> _selectedTags = [];
  List<String> _steps = [];
  Map<int, List<String>> _stepImages = {};
  int? _deletedStepIndex;
  String? _deletedStepContent;
  List<String>? _deletedStepImages;
  int? _cookingTime;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.recipe != null;

    if (_isEditing) {
      _nameController.text = widget.recipe!.name;
      _ingredientsController.text = widget.recipe!.ingredients ?? '';
      _notesController.text = widget.recipe!.notes ?? '';
      _status = widget.recipe!.status;
      _selectedDate = widget.recipe!.date;
      _images = List.from(widget.recipe!.images);
      _coverIndex = widget.recipe!.coverIndex;
      _difficulty = widget.recipe!.difficulty;
      _selectedTags = List.from(widget.recipe!.tags);
      _cookingTime = widget.recipe!.cookingTime;
      if (_cookingTime != null) {
        _timeController.text = _cookingTime.toString();
      }
      if (widget.recipe!.steps != null && widget.recipe!.steps!.isNotEmpty) {
        _steps = widget.recipe!.steps!
            .split('\n')
            .where((s) => s.trim().isNotEmpty)
            .toList();
      }
      for (final stepImage in widget.recipe!.stepImages) {
        _stepImages.putIfAbsent(stepImage.stepIndex, () => []).add(stepImage.imagePath);
      }
    }

    if (_steps.isEmpty) {
      _steps.add('');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ingredientsController.dispose();
    _notesController.dispose();
    _tagController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑菜品' : '添加菜品'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: _toggleStatus,
              child: Text(
                _status == RecipeStatus.completed ? '改为待完成' : '改为已完成',
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.r),
          children: [
            _buildNameField(),
            SizedBox(height: 16.h),
            _buildStatusSelector(),
            SizedBox(height: 16.h),
            _buildDatePicker(),
            SizedBox(height: 16.h),
            _buildCookingTimeField(isDark),
            SizedBox(height: 16.h),
            _buildDifficultySelector(),
            SizedBox(height: 16.h),
            _buildTagsSection(context),
            SizedBox(height: 24.h),
            _buildImageSection(),
            SizedBox(height: 24.h),
            _buildIngredientsField(),
            SizedBox(height: 16.h),
            _buildStepsSection(),
            SizedBox(height: 16.h),
            _buildNotesField(),
            SizedBox(height: 24.h),
            _buildActionButtons(),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: '菜品名称',
        hintText: '请输入菜品名称',
        prefixIcon: Icon(Icons.restaurant),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入菜品名称';
        }
        return null;
      },
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '状态',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: _buildStatusChip(
                RecipeStatus.completed,
                '已完成',
                Icons.check_circle,
                const Color(0xFF4CAF50),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatusChip(
                RecipeStatus.pending,
                '待完成',
                Icons.schedule,
                Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(
    RecipeStatus status,
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = _status == status;
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: () => setState(() => _status = status),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
        ),
        child: Column(
          children: [
            Icon(icon,
                color:
                    isSelected ? color : (isDark ? Colors.grey : Colors.grey),
                size: 24.sp),
            SizedBox(height: 6.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: isSelected
                    ? color
                    : (isDark ? Colors.white : const Color(0xFF333333)),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final dateLabel = _status == RecipeStatus.completed ? '制作日期' : '计划日期';

    final dateText = _selectedDate != null
        ? '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}'
        : '选择日期（可选）';

    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color:
              isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isDark
              ? themeProvider.neumorphismPressedDarkShadow
              : themeProvider.neumorphismPressedLightShadow,
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today,
                size: 20.sp,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
            SizedBox(width: 12.w),
            Text(
              '$dateLabel: $dateText',
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? Colors.white : const Color(0xFF333333),
              ),
            ),
            const Spacer(),
            if (_selectedDate != null)
              GestureDetector(
                onTap: () => setState(() => _selectedDate = null),
                child: Icon(Icons.close,
                    size: 18.sp,
                    color: isDark ? Colors.grey.shade400 : Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCookingTimeField(bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    final label = _status == RecipeStatus.completed ? '实际耗时' : '预估耗时';
    final isRequired = _status == RecipeStatus.completed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(fontSize: 14.sp, color: Colors.red),
              ),
            Text(
              '（分钟）',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: isDark
                      ? themeProvider.neumorphismPressedDarkShadow
                      : themeProvider.neumorphismPressedLightShadow,
                ),
                child: TextFormField(
                  controller: _timeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    hintText: '1-300分钟',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    hintStyle: TextStyle(
                      color:
                          isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                    ),
                  ),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF333333),
                  ),
                  validator: isRequired
                      ? (value) {
                          if (value == null || value.isEmpty) {
                            return '请输入实际耗时';
                          }
                          final time = int.tryParse(value);
                          if (time == null || time < 1 || time > 300) {
                            return '请输入1-300分钟';
                          }
                          return null;
                        }
                      : null,
                  onChanged: (value) {
                    _cookingTime = int.tryParse(value);
                  },
                ),
              ),
            ),
            if (_status == RecipeStatus.completed) ...[
              SizedBox(width: 12.w),
              Container(
                decoration: BoxDecoration(
                  color: ThemeProvider.primaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: ThemeProvider.primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _calculateTimeFromSteps,
                    borderRadius: BorderRadius.circular(16.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.timer, color: Colors.white, size: 18.sp),
                          SizedBox(width: 6.w),
                          Text(
                            '自动统计',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  void _calculateTimeFromSteps() {
    int totalTime = 0;
    final timePattern = RegExp(r'(\d+)\s*(分钟|秒)');

    for (final step in _steps) {
      final matches = timePattern.allMatches(step);
      for (final match in matches) {
        final timeValue = int.parse(match.group(1)!);
        final timeUnit = match.group(2)!;
        if (timeUnit == '分钟') {
          totalTime += timeValue;
        } else {
          totalTime += (timeValue / 60).round();
        }
      }
    }

    if (totalTime > 0) {
      setState(() {
        _cookingTime = totalTime > 300 ? 300 : totalTime;
        _timeController.text = _cookingTime.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已自动统计步骤计时，共 $_cookingTime 分钟')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('未检测到步骤中的计时信息')),
      );
    }
  }

  Widget _buildDifficultySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '难度',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildDifficultyChip('简单', const Color(0xFF4CAF50)),
            SizedBox(width: 8.w),
            _buildDifficultyChip('中等', Colors.orange),
            SizedBox(width: 8.w),
            _buildDifficultyChip('困难', Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _buildDifficultyChip(String difficulty, Color color) {
    final isSelected = _difficulty == difficulty;
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return GestureDetector(
      onTap: () => setState(() => _difficulty = isSelected ? null : difficulty),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : isDark
                  ? ThemeProvider.darkSurface
                  : ThemeProvider.lightSurface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : isDark
                  ? themeProvider.neumorphismDarkShadow
                  : themeProvider.neumorphismLightShadow,
        ),
        child: Text(
          difficulty,
          style: TextStyle(
            fontSize: 12.sp,
            color: isSelected ? color : (isDark ? Colors.grey : Colors.grey),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTagsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '标签',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
            ),
            TextButton.icon(
              onPressed: _showTagSelector,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('选择标签'),
            ),
          ],
        ),
        if (_selectedTags.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _selectedTags.map((tagName) {
              return _buildSelectedTagChip(tagName);
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectedTagChip(String tagName) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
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
              fontSize: 13.sp,
              color: ThemeProvider.primaryColor,
            ),
          ),
          SizedBox(width: 4.w),
          GestureDetector(
            onTap: () => _toggleTag(tagName),
            child: Container(
              padding: EdgeInsets.all(2.r),
              decoration: BoxDecoration(
                color: ThemeProvider.primaryColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 14.sp,
                color: ThemeProvider.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTagSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TagSelectorSheet(
        selectedTags: _selectedTags,
        onTagsChanged: (tags) {
          setState(() {
            _selectedTags = tags;
          });
        },
      ),
    );
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (_selectedTags.contains(tagName)) {
        _selectedTags.remove(tagName);
      } else {
        _selectedTags.add(tagName);
      }
    });
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '菜品图片',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
            ),
            SizedBox(width: 8.w),
            Text(
              '(${_images.length}/9)',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        ImagePickerWidget(
          images: _images,
          coverIndex: _coverIndex,
          onImagesChanged: (images) => setState(() => _images = images),
          onCoverChanged: (index) => setState(() => _coverIndex = index),
        ),
      ],
    );
  }

  Widget _buildIngredientsField() {
    return TextFormField(
      controller: _ingredientsController,
      decoration: const InputDecoration(
        labelText: '食材清单',
        hintText: '请输入食材（主料、辅料、调料等，可换行区分）',
        prefixIcon: Icon(Icons.shopping_basket),
        alignLabelWithHint: true,
      ),
      maxLines: 4,
    );
  }

  Widget _buildStepsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '做法步骤',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              '(${_steps.length}/20)',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        ...List.generate(_steps.length, (index) => _buildStepItem(index)),
        if (_steps.length < 20)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: OutlinedButton.icon(
              onPressed: _addStep,
              icon: const Icon(Icons.add),
              label: const Text('添加步骤'),
            ),
          ),
      ],
    );
  }

  Widget _buildStepItem(int index) {
    final controller = TextEditingController(text: _steps[index]);
    controller.selection =
        TextSelection.collapsed(offset: controller.text.length);
    final stepImages = _stepImages[index] ?? [];

    return Dismissible(
      key: Key('step_$index'),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        _deletedStepIndex = index;
        _deletedStepContent = _steps[index];
        _deletedStepImages = _stepImages[index];
        setState(() {
          _steps.removeAt(index);
          _stepImages.remove(index);
          final newStepImages = <int, List<String>>{};
          for (final entry in _stepImages.entries) {
            final newIndex = entry.key > index ? entry.key - 1 : entry.key;
            newStepImages[newIndex] = entry.value;
          }
          _stepImages = newStepImages;
          if (_steps.isEmpty) {
            _steps.add('');
          }
        });
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('已删除步骤'),
            action: SnackBarAction(
              label: '撤回',
              onPressed: () {
                if (_deletedStepIndex != null && _deletedStepContent != null) {
                  setState(() {
                    _steps.insert(_deletedStepIndex!, _deletedStepContent!);
                    if (_deletedStepImages != null && _deletedStepImages!.isNotEmpty) {
                      _stepImages[_deletedStepIndex!] = _deletedStepImages!;
                    }
                  });
                }
              },
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    color: ThemeProvider.primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: ThemeProvider.primaryColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildStepTextField(controller, index),
                ),
              ],
            ),
            if (stepImages.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: 40.w, top: 8.h),
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: stepImages.asMap().entries.map((entry) {
                    final imgIndex = entry.key;
                    final imgPath = entry.value;
                    return _buildStepImageThumbnail(index, imgIndex, imgPath);
                  }).toList(),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(left: 40.w, top: 8.h),
              child: TextButton.icon(
                onPressed: () => _addStepImage(index),
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: Text(
                  stepImages.isEmpty ? '添加步骤图片' : '继续添加',
                  style: TextStyle(fontSize: 12.sp),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepImageThumbnail(int stepIndex, int imgIndex, String imgPath) {
    return Stack(
      children: [
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7.r),
            child: Image.file(
              File(imgPath),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey.shade200,
                child: Icon(Icons.broken_image, color: Colors.grey.shade400),
              ),
            ),
          ),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _stepImages[stepIndex]?.removeAt(imgIndex);
                if (_stepImages[stepIndex]?.isEmpty ?? false) {
                  _stepImages.remove(stepIndex);
                }
              });
            },
            child: Container(
              width: 18.w,
              height: 18.w,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Icon(Icons.close, size: 12.sp, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addStepImage(int stepIndex) async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      for (final file in pickedFiles) {
        final savedPath = await StorageService.instance.saveImage(File(file.path));
        setState(() {
          _stepImages.putIfAbsent(stepIndex, () => []).add(savedPath);
        });
      }
    }
  }

  Widget _buildStepTextField(TextEditingController controller, int index) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: '步骤${index + 1}：请输入具体做法（如"煮水5分钟"）',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        isDense: true,
      ),
      maxLines: 2,
      onChanged: (value) {
        _steps[index] = value;
      },
    );
  }

  void _addStep() {
    if (_steps.length < 20) {
      setState(() {
        _steps.add('');
      });
    }
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      decoration: const InputDecoration(
        labelText: '备注/心得',
        hintText: '备注：口味、难度、下次改进点等',
        prefixIcon: Icon(Icons.note),
        alignLabelWithHint: true,
      ),
      maxLines: 3,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _confirmCancel,
            child: const Text('取消'),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? '保存' : '添加'),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _toggleStatus() {
    setState(() {
      _status = _status == RecipeStatus.completed
          ? RecipeStatus.pending
          : RecipeStatus.completed;
    });
  }

  Future<void> _confirmCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('放弃编辑'),
        content: const Text('是否放弃当前编辑？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('继续编辑'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('放弃'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final ingredients = _ingredientsController.text.trim();
    final notes = _notesController.text.trim();
    final stepsText = _steps.where((s) => s.trim().isNotEmpty).join('\n');

    final actualTime = _status == RecipeStatus.completed ? _cookingTime : null;
    final estimatedTime = _status == RecipeStatus.pending ? _cookingTime : null;

    final stepImagesList = <StepImage>[];
    for (final entry in _stepImages.entries) {
      for (final imagePath in entry.value) {
        stepImagesList.add(StepImage(
          stepIndex: entry.key,
          imagePath: imagePath,
        ));
      }
    }

    if (_isEditing) {
      final updatedRecipe = widget.recipe!.copyWith(
        name: name,
        status: _status,
        date: _selectedDate,
        images: _images,
        ingredients: ingredients.isEmpty ? null : ingredients,
        steps: stepsText.isEmpty ? null : stepsText,
        notes: notes.isEmpty ? null : notes,
        coverIndex: _coverIndex,
        tags: _selectedTags,
        difficulty: (_difficulty?.isEmpty ?? true) ? null : _difficulty,
        actualTime: actualTime,
        estimatedTime: estimatedTime,
        stepImages: stepImagesList,
      );
      await context.read<RecipeProvider>().updateRecipe(updatedRecipe);
    } else {
      await context.read<RecipeProvider>().addRecipe(
            name: name,
            status: _status,
            date: _selectedDate,
            images: _images,
            ingredients: ingredients.isEmpty ? null : ingredients,
            steps: stepsText.isEmpty ? null : stepsText,
            notes: notes.isEmpty ? null : notes,
            coverIndex: _coverIndex,
            tags: _selectedTags,
            difficulty: (_difficulty?.isEmpty ?? true) ? null : _difficulty,
            actualTime: actualTime,
            estimatedTime: estimatedTime,
            stepImages: stepImagesList,
          );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}

class _TagSelectorSheet extends StatefulWidget {
  final List<String> selectedTags;
  final Function(List<String>) onTagsChanged;

  const _TagSelectorSheet({
    required this.selectedTags,
    required this.onTagsChanged,
  });

  @override
  State<_TagSelectorSheet> createState() => _TagSelectorSheetState();
}

class _TagSelectorSheetState extends State<_TagSelectorSheet> {
  late List<String> _localSelectedTags;
  final TextEditingController _newTagController = TextEditingController();
  String? _expandedCategory;
  String _selectedCategoryForNewTag = '其他';

  @override
  void initState() {
    super.initState();
    _localSelectedTags = List.from(widget.selectedTags);
    _initDefaultCategory();
  }

  void _initDefaultCategory() {
    final categoryBox = StorageService.instance.tagCategoryBox;
    final categories = categoryBox.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (categories.isNotEmpty) {
      _selectedCategoryForNewTag = categories.first.name;
    }
  }

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (_localSelectedTags.contains(tagName)) {
        _localSelectedTags.remove(tagName);
      } else {
        _localSelectedTags.add(tagName);
      }
    });
    widget.onTagsChanged(List.from(_localSelectedTags));
  }

  Future<void> _addNewTag() async {
    final name = _newTagController.text.trim();
    if (name.isEmpty) return;

    if (_localSelectedTags.contains(name)) {
      _newTagController.clear();
      return;
    }

    final provider = Provider.of<RecipeProvider>(context, listen: false);
    final existingTag = provider.tags.where((t) => t.name == name).firstOrNull;

    if (existingTag != null) {
      _toggleTag(name);
    } else {
      final tagBox = StorageService.instance.tagBox;
      final newTag = Tag(
        id: const Uuid().v4(),
        name: name,
        category: _selectedCategoryForNewTag,
      );
      await tagBox.put(newTag.id, newTag);
      await provider.loadRecipes();
      _toggleTag(name);
    }

    _newTagController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final provider = context.watch<RecipeProvider>();
    final tags = provider.tags;

    final categoryBox = StorageService.instance.tagCategoryBox;
    final categories = categoryBox.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final groupedTags = <String, List<dynamic>>{};
    for (final tag in tags) {
      groupedTags.putIfAbsent(tag.category, () => []).add(tag);
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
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
                  '选择标签',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF333333),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('完成'),
                ),
              ],
            ),
          ),
          if (_localSelectedTags.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              height: 50.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _localSelectedTags.length,
                itemBuilder: (context, index) {
                  final tagName = _localSelectedTags[index];
                  return Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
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
                            fontSize: 13.sp,
                            color: ThemeProvider.primaryColor,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        GestureDetector(
                          onTap: () => _toggleTag(tagName),
                          child: Icon(
                            Icons.close,
                            size: 16.sp,
                            color: ThemeProvider.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(height: 24.h),
          ],
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newTagController,
                        decoration: InputDecoration(
                          hintText: '添加新标签',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _addNewTag(),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    IconButton(
                      onPressed: _addNewTag,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Text(
                      '分类：',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _buildCategoryChips(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final categoryTags = groupedTags[category.name] ?? [];
                final isExpanded = _expandedCategory == category.name;

                return Column(
                  children: [
                    ListTile(
                      dense: true,
                      title: Text(
                        category.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF333333),
                        ),
                      ),
                      trailing: Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                      onTap: () {
                        setState(() {
                          _expandedCategory = isExpanded ? null : category.name;
                        });
                      },
                    ),
                    if (isExpanded && categoryTags.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 8.h),
                        child: Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: categoryTags.map((tag) {
                            final isSelected = _localSelectedTags.contains(tag.name);
                            return FilterChip(
                              label: Text(tag.name),
                              selected: isSelected,
                              onSelected: (_) => _toggleTag(tag.name),
                              selectedColor: ThemeProvider.primaryColor.withOpacity(0.2),
                              checkmarkColor: ThemeProvider.primaryColor,
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategoryChips(bool isDark) {
    final categoryBox = StorageService.instance.tagCategoryBox;
    final categories = categoryBox.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return categories.map((category) {
      final isSelected = _selectedCategoryForNewTag == category.name;
      return Padding(
        padding: EdgeInsets.only(right: 8.w),
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategoryForNewTag = category.name;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? ThemeProvider.primaryColor.withOpacity(0.15)
                  : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
              borderRadius: BorderRadius.circular(16.r),
              border: isSelected
                  ? Border.all(color: ThemeProvider.primaryColor.withOpacity(0.5))
                  : null,
            ),
            child: Text(
              category.name,
              style: TextStyle(
                fontSize: 12.sp,
                color: isSelected
                    ? ThemeProvider.primaryColor
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}
