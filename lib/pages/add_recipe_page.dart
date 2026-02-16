import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/recipe.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/pages/timer_page.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/services/storage_service.dart';
import 'package:taste_log/widgets/image_picker_widget.dart';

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
  int? _deletedStepIndex;
  String? _deletedStepContent;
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
    final provider = Provider.of<RecipeProvider>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '标签（最多3个）',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 4.h,
          children: [
            ...provider.tags.map((tag) => _buildTagChip(tag.name)),
            _buildAddTagInput(),
          ],
        ),
      ],
    );
  }

  Widget _buildTagChip(String tagName) {
    final isSelected = _selectedTags.contains(tagName);

    return FilterChip(
      label: Text(tagName),
      selected: isSelected,
      onSelected: (selected) => _toggleTag(tagName),
    );
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (_selectedTags.contains(tagName)) {
        _selectedTags.remove(tagName);
      } else {
        if (_selectedTags.length < 3) {
          _selectedTags.add(tagName);
        }
      }
    });
  }

  Widget _buildAddTagInput() {
    return Container(
      height: 32.h,
      child: TextFormField(
        controller: _tagController,
        decoration: InputDecoration(
          hintText: '添加新标签',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
          isDense: true,
          suffixIcon: IconButton(
            icon: Icon(Icons.add),
            onPressed: _addNewTag,
            iconSize: 18.sp,
          ),
        ),
        onFieldSubmitted: (_) => _addNewTag(),
      ),
    );
  }

  void _addNewTag() {
    final tagName = _tagController.text.trim();
    if (tagName.isNotEmpty &&
        !_selectedTags.contains(tagName) &&
        _selectedTags.length < 3) {
      setState(() {
        _selectedTags.add(tagName);
        _tagController.clear();
      });
    }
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

    return Dismissible(
      key: Key('step_$index'),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        _deletedStepIndex = index;
        _deletedStepContent = _steps[index];
        setState(() {
          _steps.removeAt(index);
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
        child: Row(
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
      ),
    );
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
          );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
