import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart'; // Ensure this is in your pubspec.yaml
import 'package:to_do/app/controller/category_controller.dart';
import 'package:to_do/app/model/category_model.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final CategoryController _controller = CategoryController();
  final TextEditingController _titleController = TextEditingController();
  
  List<Category> _categories = [];
  bool _isLoading = true;
  Color _selectedColor = const Color(0xFF4776E6);

  final List<Color> _colorPalette = [
    const Color(0xFF4776E6), const Color(0xFF8E54E9),
    const Color(0xFFF2994A), const Color(0xFF27AE60),
    const Color(0xFFEB5757), const Color(0xFF2D9CDB),
  ];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await _controller.fetchCategories();
      setState(() {
        _categories = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // --- Skeleton Loader Widget ---
  Widget _buildCategorySkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: 8, // Show 8 placeholder items
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 70,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  void _triggerNotify(String msg, bool isError) {
    showTopSnackBar(
      Overlay.of(context),
      isError ? CustomSnackBar.error(message: msg) : CustomSnackBar.success(message: msg),
    );
  }

  Future<void> _handleDelete(int id) async {
    final success = await _controller.deleteCategory(id);
    if (success) {
      _triggerNotify("Category deleted", false);
      _fetchCategories();
    }
  }

  void _showFormSheet({Category? category}) {
    if (category != null) {
      _titleController.text = category.title;
      _selectedColor = _parseColor(category.color ?? "#4776E6");
    } else {
      _titleController.clear();
      _selectedColor = _colorPalette[0];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20, left: 20, right: 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              Text(
                category == null ? "New Category" : "Edit Category",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: "Category Name",
                  filled: true,
                  fillColor: Colors.grey[100],
                  prefixIcon: const Icon(Icons.folder_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              const Text("Select Color", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 10),
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorPalette.length,
                  itemBuilder: (context, index) {
                    final color = _colorPalette[index];
                    bool isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setSheetState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        width: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(
                            color: isSelected ? Colors.black87 : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (_titleController.text.isEmpty) return;
                    
                    final body = {
                      'title': _titleController.text,
                      'color': '#${_selectedColor.value.toRadixString(16).substring(2).toUpperCase()}',
                    };

                    bool success;
                    if (category == null) {
                      final res = await _controller.createCategory(body);
                      success = res.id != null;
                    } else {
                      success = await _controller.updateCategory(category.id, body);
                    }

                    if (success) {
                      Navigator.pop(context);
                      _fetchCategories();
                      _triggerNotify("Category saved!", false);
                    }
                  },
                  child: Text(category == null ? "Create Category" : "Update Category", 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Manage Categories", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4776E6),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add New", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showFormSheet(),
      ),
      body: _isLoading 
        ? _buildCategorySkeleton()
        : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final catColor = _parseColor(cat.color ?? "#4776E6");
              return Dismissible(
                key: Key(cat.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (direction) => _handleDelete(cat.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    leading: Container(
                      width: 12, height: 40,
                      decoration: BoxDecoration(color: catColor, borderRadius: BorderRadius.circular(5)),
                    ),
                    title: Text(cat.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Text(cat.color ?? "#4776E6", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    trailing: IconButton(
                      icon: Icon(Icons.edit_note_rounded, color: Colors.grey[400]),
                      onPressed: () => _showFormSheet(category: cat),
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xff')));
    } catch (e) {
      return Colors.blue;
    }
  }
}