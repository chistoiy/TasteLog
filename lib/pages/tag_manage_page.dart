import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:taste_log/models/tag.dart';
import 'package:taste_log/models/tag_category.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:taste_log/providers/theme_provider.dart';
import 'package:taste_log/services/storage_service.dart';
import 'package:uuid/uuid.dart';

class TagManagePage extends StatefulWidget {
  const TagManagePage({super.key});

  @override
  State<TagManagePage> createState() => _TagManagePageState();
}

class _TagManagePageState extends State<TagManagePage> {
  final TextEditingController _tagNameController = TextEditingController();
  final TextEditingController _categoryNameController = TextEditingController();
  String _selectedCategoryId = '';
  String? _editingTagId;
  String? _editingCategoryId;
  List<TagCategoryItem> _categories = [];
  Tag? _draggingTag;
  String? _filterCategoryId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() {
    final box = StorageService.instance.tagCategoryBox;
    _categories = box.values.toList();
    _categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    if (_categories.isNotEmpty && _selectedCategoryId.isEmpty) {
      _selectedCategoryId = _categories.first.id;
    }

    setState(() {});
  }

  Future<void> _addTag() async {
    final name = _tagNameController.text.trim();
    if (name.isEmpty || _selectedCategoryId.isEmpty) return;

    final provider = Provider.of<RecipeProvider>(context, listen: false);
    if (provider.tags.any((t) => t.name == name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标签已存在')),
      );
      return;
    }

    final categoryName = _categories
        .firstWhere((c) => c.id == _selectedCategoryId,
            orElse: () => TagCategoryItem(id: '', name: '其他'))
        .name;

    final tag = Tag(
      id: const Uuid().v4(),
      name: name,
      category: categoryName,
    );

    final tagBox = StorageService.instance.tagBox;
    await tagBox.put(tag.id, tag);

    await provider.loadRecipes();
    _tagNameController.clear();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('标签添加成功'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _updateTag(Tag tag) async {
    final name = _tagNameController.text.trim();
    if (name.isEmpty) return;

    final provider = Provider.of<RecipeProvider>(context, listen: false);
    if (provider.tags.any((t) => t.name == name && t.id != tag.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标签名称已存在')),
      );
      return;
    }

    final categoryName = _categories
        .firstWhere((c) => c.id == _selectedCategoryId,
            orElse: () => TagCategoryItem(id: '', name: tag.category))
        .name;

    final updatedTag = tag.copyWith(
      name: name,
      category: categoryName,
    );

    final tagBox = StorageService.instance.tagBox;
    await tagBox.put(updatedTag.id, updatedTag);

    await provider.loadRecipes();
    _tagNameController.clear();
    _editingTagId = null;
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('标签更新成功'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _deleteTag(Tag tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除标签'),
        content: Text('确定要删除标签"${tag.name}"吗？'),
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
      final tagBox = StorageService.instance.tagBox;
      await tagBox.delete(tag.id);

      final provider = Provider.of<RecipeProvider>(context, listen: false);
      await provider.loadRecipes();

      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('标签已删除'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _startEdit(Tag tag) {
    _tagNameController.text = tag.name;
    final category = _categories.firstWhere(
      (c) => c.name == tag.category,
      orElse: () =>
          _categories.isNotEmpty ? _categories.first : TagCategoryItem(id: '', name: ''),
    );
    _selectedCategoryId = category.id;
    _editingTagId = tag.id;
    setState(() {});
  }

  void _cancelEdit() {
    _tagNameController.clear();
    _editingTagId = null;
    setState(() {});
  }

  Future<void> _moveTagToCategory(Tag tag, String newCategory) async {
    if (tag.category == newCategory) return;

    final updatedTag = tag.copyWith(category: newCategory);
    final tagBox = StorageService.instance.tagBox;
    await tagBox.put(updatedTag.id, updatedTag);

    final provider = Provider.of<RecipeProvider>(context, listen: false);
    await provider.loadRecipes();

    setState(() {
      _draggingTag = null;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已将"${tag.name}"移动到"$newCategory"'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showCategoryManageDialog() async {
    _categoryNameController.clear();
    _editingCategoryId = null;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final themeProvider = context.watch<ThemeProvider>();
          final isDark = themeProvider.isDarkMode;

          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              width: 320.w,
              constraints: BoxConstraints(maxHeight: 500.h),
              padding: EdgeInsets.all(20.r),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '管理标签分类',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF333333),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _categoryNameController,
                          decoration: InputDecoration(
                            hintText: '输入分类名称',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      IconButton(
                        onPressed: () async {
                          final name = _categoryNameController.text.trim();
                          if (name.isEmpty) return;

                          if (_editingCategoryId != null) {
                            final index = _categories
                                .indexWhere((c) => c.id == _editingCategoryId);
                            if (index != -1) {
                              final updated = _categories[index].copyWith(
                                name: name,
                              );
                              await StorageService.instance.tagCategoryBox
                                  .put(updated.id, updated);
                              _categories[index] = updated;
                            }
                          } else {
                            final category = TagCategoryItem(
                              id: const Uuid().v4(),
                              name: name,
                              sortOrder: _categories.length,
                            );
                            await StorageService.instance.tagCategoryBox
                                .put(category.id, category);
                            _categories.add(category);
                          }

                          _categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
                          _categoryNameController.clear();
                          _editingCategoryId = null;
                          setDialogState(() {});
                        },
                        icon: Icon(
                          _editingCategoryId != null ? Icons.check : Icons.add,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Flexible(
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      itemCount: _categories.length,
                      onReorder: (oldIndex, newIndex) async {
                        if (newIndex > oldIndex) newIndex--;
                        final item = _categories.removeAt(oldIndex);
                        _categories.insert(newIndex, item);

                        for (int i = 0; i < _categories.length; i++) {
                          final updated = _categories[i].copyWith(sortOrder: i);
                          await StorageService.instance.tagCategoryBox
                              .put(updated.id, updated);
                          _categories[i] = updated;
                        }

                        setDialogState(() {});
                      },
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final isEditing = _editingCategoryId == category.id;

                        return ListTile(
                          key: ValueKey(category.id),
                          dense: true,
                          leading: ReorderableDragStartListener(
                            index: index,
                            child: Icon(
                              Icons.drag_handle,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                          title: Text(
                            category.name,
                            style: TextStyle(
                              color: isEditing
                                  ? ThemeProvider.primaryColor
                                  : (isDark
                                      ? Colors.white
                                      : const Color(0xFF333333)),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 20.sp,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                                onPressed: () {
                                  _categoryNameController.text = category.name;
                                  _editingCategoryId = category.id;
                                  setDialogState(() {});
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20.sp,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('删除分类'),
                                      content: Text(
                                          '确定要删除分类"${category.name}"吗？\n该分类下的标签将移至"其他"分类。'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('取消'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          style: TextButton.styleFrom(
                                              foregroundColor: Colors.red),
                                          child: const Text('删除'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true) {
                                    final otherCategory = _categories.firstWhere(
                                      (c) => c.name == '其他',
                                      orElse: () => TagCategoryItem(
                                          id: '', name: '其他'),
                                    );

                                    final tagBox =
                                        StorageService.instance.tagBox;
                                    for (final tag in tagBox.values) {
                                      if (tag.category == category.name) {
                                        final updated = tag.copyWith(
                                            category: otherCategory.name);
                                        await tagBox.put(updated.id, updated);
                                      }
                                    }

                                    await StorageService.instance.tagCategoryBox
                                        .delete(category.id);
                                    _categories.removeWhere((c) => c.id == category.id);

                                    for (int i = 0; i < _categories.length; i++) {
                                      final updated = _categories[i].copyWith(sortOrder: i);
                                      await StorageService.instance.tagCategoryBox
                                          .put(updated.id, updated);
                                      _categories[i] = updated;
                                    }

                                    setDialogState(() {});
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('完成'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final provider = context.watch<RecipeProvider>();
    final tags = provider.tags;

    return Scaffold(
      appBar: AppBar(
        title: const Text('标签管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            onPressed: _showCategoryManageDialog,
            tooltip: '管理分类',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilterZone(isDark, themeProvider),
          _buildInputSection(isDark, themeProvider),
          SizedBox(height: 16.h),
          Expanded(
            child: tags.isEmpty
                ? _buildEmptyState(isDark)
                : _buildTagList(tags, isDark, themeProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterZone(bool isDark, ThemeProvider themeProvider) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDark
            ? ThemeProvider.darkBackground
            : ThemeProvider.lightBackground,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '筛选分类：',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _filterCategoryId = null;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 8.w),
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: _filterCategoryId == null
                                ? ThemeProvider.primaryColor.withOpacity(0.2)
                                : (isDark
                                    ? ThemeProvider.darkSurface
                                    : ThemeProvider.lightSurface),
                            borderRadius: BorderRadius.circular(16.r),
                            border: _filterCategoryId == null
                                ? Border.all(color: ThemeProvider.primaryColor)
                                : null,
                            boxShadow: _filterCategoryId != null
                                ? (isDark
                                    ? themeProvider.neumorphismDarkShadow
                                    : themeProvider.neumorphismLightShadow)
                                : null,
                          ),
                          child: Text(
                            '全部',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: _filterCategoryId == null
                                  ? ThemeProvider.primaryColor
                                  : (isDark ? Colors.white : const Color(0xFF333333)),
                              fontWeight: _filterCategoryId == null ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                      ..._categories.map((category) {
                        final isSelected = _filterCategoryId == category.id;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _filterCategoryId = category.id;
                            });
                          },
                          child: DragTarget<Tag>(
                            onWillAcceptWithDetails: (details) {
                              return details.data.category != category.name;
                            },
                            onAcceptWithDetails: (details) async {
                              await _moveTagToCategory(details.data, category.name);
                            },
                            builder: (context, candidateData, rejectedData) {
                              final isHovering = candidateData.isNotEmpty;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: EdgeInsets.only(right: 8.w),
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: isHovering
                                      ? ThemeProvider.primaryColor.withOpacity(0.3)
                                      : (isSelected
                                          ? ThemeProvider.primaryColor.withOpacity(0.2)
                                          : (isDark
                                              ? ThemeProvider.darkSurface
                                              : ThemeProvider.lightSurface)),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: isHovering || isSelected
                                      ? Border.all(color: ThemeProvider.primaryColor)
                                      : null,
                                  boxShadow: !isHovering && !isSelected
                                      ? (isDark
                                          ? themeProvider.neumorphismDarkShadow
                                          : themeProvider.neumorphismLightShadow)
                                      : null,
                                ),
                                child: Text(
                                  category.name,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: isHovering || isSelected
                                        ? ThemeProvider.primaryColor
                                        : (isDark ? Colors.white : const Color(0xFF333333)),
                                    fontWeight: isHovering || isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '长按标签可拖动到其他分类',
            style: TextStyle(
              fontSize: 11.sp,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection(bool isDark, ThemeProvider themeProvider) {
    return Container(
      margin: EdgeInsets.all(16.r),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editingTagId == null ? '添加新标签' : '编辑标签',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF333333),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagNameController,
                  decoration: InputDecoration(
                    hintText: '输入标签名称',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                '分类：',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((category) {
                      final isSelected = _selectedCategoryId == category.id;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategoryId = category.id;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 8.w),
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ThemeProvider.primaryColor.withOpacity(0.2)
                                : (isDark
                                    ? ThemeProvider.darkBackground
                                    : ThemeProvider.lightBackground),
                            borderRadius: BorderRadius.circular(16.r),
                            border: isSelected
                                ? Border.all(color: ThemeProvider.primaryColor)
                                : null,
                          ),
                          child: Text(
                            category.name,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: isSelected
                                  ? ThemeProvider.primaryColor
                                  : (isDark ? Colors.white : const Color(0xFF333333)),
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_editingTagId != null) ...[
                TextButton(
                  onPressed: _cancelEdit,
                  child: const Text('取消'),
                ),
                SizedBox(width: 8.w),
              ],
              ElevatedButton(
                onPressed: () {
                  final provider =
                      Provider.of<RecipeProvider>(context, listen: false);
                  if (_editingTagId != null) {
                    final tag = provider.tags.firstWhere(
                      (t) => t.id == _editingTagId,
                    );
                    _updateTag(tag);
                  } else {
                    _addTag();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? ThemeProvider.darkSurface
                      : ThemeProvider.lightSurface,
                  foregroundColor: isDark ? Colors.white : const Color(0xFF333333),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(_editingTagId == null ? '添加' : '保存'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.label_outline,
            size: 64.sp,
            color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            '还没有标签',
            style: TextStyle(
              fontSize: 16.sp,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagList(
    List<Tag> tags,
    bool isDark,
    ThemeProvider themeProvider,
  ) {
    if (tags.isEmpty) {
      return _buildEmptyState(isDark);
    }

    final groupedTags = <String, List<Tag>>{};
    for (final tag in tags) {
      groupedTags.putIfAbsent(tag.category, () => []).add(tag);
    }

    List<String> categoriesToShow;
    if (_filterCategoryId != null) {
      final filterCategory = _categories.firstWhere(
        (c) => c.id == _filterCategoryId,
        orElse: () => TagCategoryItem(id: '', name: ''),
      );
      categoriesToShow = [filterCategory.name];
    } else {
      categoriesToShow = _categories.map((c) => c.name).toList();
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.r),
      itemCount: categoriesToShow.length,
      itemBuilder: (context, index) {
        final categoryName = categoriesToShow[index];
        final categoryTags = groupedTags[categoryName] ?? [];

        if (categoryTags.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                categoryName,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
            ...categoryTags.map((tag) {
              final isEditing = _editingTagId == tag.id;

              return Dismissible(
                key: Key(tag.id),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) async {
                  final tagBox = StorageService.instance.tagBox;
                  await tagBox.delete(tag.id);

                  final provider = Provider.of<RecipeProvider>(context, listen: false);
                  await provider.loadRecipes();

                  setState(() {});

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('标签已删除'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: EdgeInsets.only(bottom: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: LongPressDraggable<Tag>(
                  data: tag,
                  onDragStarted: () {
                    setState(() {
                      _draggingTag = tag;
                    });
                  },
                  onDragEnd: (details) {
                    setState(() {
                      _draggingTag = null;
                    });
                  },
                  feedback: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: ThemeProvider.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: ThemeProvider.primaryColor),
                      ),
                      child: Text(
                        tag.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: ThemeProvider.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: _buildTagItem(tag, isEditing, isDark, themeProvider),
                  ),
                  child: _buildTagItem(tag, isEditing, isDark, themeProvider),
                ),
              );
            }),
            SizedBox(height: 8.h),
          ],
        );
      },
    );
  }

  Widget _buildTagItem(Tag tag, bool isEditing, bool isDark, ThemeProvider themeProvider) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      decoration: BoxDecoration(
        color: isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: isDark
            ? themeProvider.neumorphismDarkShadow
            : themeProvider.neumorphismLightShadow,
      ),
      child: ListTile(
        leading: Icon(
          Icons.drag_handle,
          color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
        ),
        title: Text(
          tag.name,
          style: TextStyle(
            color: isEditing
                ? ThemeProvider.primaryColor
                : (isDark ? Colors.white : const Color(0xFF333333)),
            fontWeight: isEditing ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '${tag.usageCount}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                size: 20.sp,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
              onPressed: () => _startEdit(tag),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 20.sp,
                color: Colors.red,
              ),
              onPressed: () => _deleteTag(tag),
            ),
          ],
        ),
      ),
    );
  }
}
