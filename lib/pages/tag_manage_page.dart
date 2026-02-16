import 'package:flutter/material.dart';
import 'package:taste_log/providers/recipe_provider.dart';
import 'package:provider/provider.dart';

class TagManagePage extends StatefulWidget {
  const TagManagePage({super.key});

  @override
  State<TagManagePage> createState() => _TagManagePageState();
}

class _TagManagePageState extends State<TagManagePage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _newTagController = TextEditingController();
  final FocusNode _newTagFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.text = '搜索标签...';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tagController.dispose();
    _newTagController.dispose();
    _newTagFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadTags() async {
    // 标签数据从 RecipeProvider 中获取
    setState(() {});
  }

  void _addTag(String name) {
    if (name.trim().isEmpty) return;
    Navigator.pop(context);
  }

  void _deleteTag(String id) {
    Navigator.pop(context);
  }

  void _updateTagUsage(String id) {
    Navigator.pop(context);
  }

  void _showAddTagDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('添加标签'),
          content: TextField(
            controller: _newTagController,
            decoration: InputDecoration(
              labelText: '标签名称',
              hintText: '请输入标签名称',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                _addTag(_newTagController.text);
              },
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('标签管理'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _newTagController,
              focusNode: _newTagFocusNode,
              decoration: InputDecoration(
                hintText: '添加新标签',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildTagList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTagDialog,
        child: const Icon(Icons.add),
        backgroundColor: theme.colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildTagList() {
    final provider = Provider.of<RecipeProvider>(context);
    final tags = provider.tags;
    if (tags.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.label_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('还没有标签'),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: tags.length,
      itemBuilder: (context, index) {
        final tag = tags[index];
        return ListTile(
          title: Text(tag.name),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
                onPressed: () => _deleteTag(''),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditDialog(tag.name),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditDialog(String tag) {
    _newTagController.text = tag;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('编辑标签'),
          content: TextField(
            controller: _newTagController,
            decoration: InputDecoration(
              labelText: '标签名称',
              hintText: '请输入标签名称',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }
}
