import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:to_do/app/controller/category_controller.dart';
import 'package:to_do/app/controller/task_controller.dart';
import 'package:to_do/app/model/category_model.dart' as cat_model;
import 'package:to_do/app/model/task_model.dart' as task_model;
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';

class CreateTask extends StatefulWidget {
  final task_model.Task? task;

  const CreateTask({super.key, this.task});

  @override
  State<CreateTask> createState() => _CreateTaskState();
}

class _CreateTaskState extends State<CreateTask> {
  final TaskController _taskController = TaskController();
  final CategoryController _categoryController = CategoryController();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _newCatController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  cat_model.Category? _selectedCategory;
  List<cat_model.Category> _categories = [];

  bool _loadingCategories = true;
  bool _isSubmitting = false;

  Color _pickedColor = const Color(0xFF4776E6);
  final List<Color> _availableColors = [
    const Color(0xFF4776E6), const Color(0xFF8E54E9),
    const Color(0xFFF2994A), const Color(0xFF27AE60),
    const Color(0xFFEB5757), const Color(0xFF2D9CDB),
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? "";
      _startDate = DateTime.tryParse(widget.task!.startDate.toString());
      _endDate = DateTime.tryParse(widget.task!.endDate.toString());
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final List<cat_model.Category> loaded = await _categoryController.fetchCategories();
      setState(() {
        _categories = loaded;
        if (widget.task != null) {
          _selectedCategory = _categories.firstWhere(
            (c) => c.id == widget.task!.categoryId,
            orElse: () => _categories.isNotEmpty ? _categories[0] : _categories[0],
          );
        } else if (_categories.isNotEmpty) {
          _selectedCategory = _categories[0];
        }
        _loadingCategories = false;
      });
    } catch (e) {
      setState(() => _loadingCategories = false);
    }
  }

  // --- Logic Methods ---

  Future<void> _submitTask() async {
    if (_titleController.text.trim().isEmpty) {
      _triggerNotification("Title is required", true);
      return;
    }
    if (_startDate == null || _endDate == null) {
      _triggerNotification("Please select start and end dates", true);
      return;
    }
    if (_selectedCategory == null) {
      _triggerNotification("Please select a category", true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final body = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'start_date': DateFormat('yyyy-MM-dd').format(_startDate!),
        'end_date': DateFormat('yyyy-MM-dd').format(_endDate!),
        'category': _selectedCategory!.id,
        'status': widget.task?.status ?? '0',
      };

      bool isSuccess = false;
      if (widget.task != null) {
        isSuccess = await _taskController.updateTask(widget.task!.id, body);
      } else {
        final newTask = await _taskController.createTask(body);
        isSuccess = newTask.id != null; 
      }

      if (isSuccess && mounted) {
        _triggerNotification(widget.task != null ? "Task updated!" : "Task created!", false);
        Navigator.pop(context, true);
      }
    } catch (e) {
      _triggerNotification("Error: $e", true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _triggerNotification(String message, bool isError) {
    showTopSnackBar(
      Overlay.of(context),
      isError 
        ? CustomSnackBar.error(message: message)
        : CustomSnackBar.success(message: message),
    );
  }

  Future<void> _selectDate(bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context, 
      initialDate: isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now()), 
      firstDate: isStart ? DateTime.now().subtract(const Duration(days: 365)) : (_startDate ?? DateTime.now()), 
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF4776E6))),
          child: child!,
        );
      }
    );
    
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null; // Reset end date if it's now before the new start date
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  // --- UI Build Methods ---

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel("CATEGORY GROUP"),
                    _buildCategoryRow(),
                    const SizedBox(height: 25),
                    _sectionLabel("TASK TITLE"),
                    _buildModernInput(controller: _titleController, hint: "What needs to be done?", icon: Icons.edit_note_rounded),
                    const SizedBox(height: 25),
                    _sectionLabel("TIMELINE"),
                    Row(
                      children: [
                        Expanded(child: _buildDateTile("Start", _startDate, () => _selectDate(true))),
                        const SizedBox(width: 15),
                        Expanded(child: _buildDateTile("End", _endDate, () => _selectDate(false))),
                      ],
                    ),
                    const SizedBox(height: 25),
                    _sectionLabel("DESCRIPTION"),
                    _buildModernInput(controller: _descriptionController, hint: "Add notes...", icon: Icons.notes_rounded, maxLines: 3),
                    const SizedBox(height: 40),
                    _buildGradientButton(
                      text: widget.task != null ? "Update Task" : "Create Task", 
                      onPressed: _submitTask, 
                      isLoading: _isSubmitting
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Helpers ---

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100, pinned: true, elevation: 0, backgroundColor: const Color(0xFFF8FAFC),
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20), onPressed: () => Navigator.pop(context)),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 15),
        title: Text(
          widget.task != null ? 'Edit Task' : 'New Task', 
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18)
        ),
      ),
    );
  }

  Widget _buildCategoryRow() {
    if (_loadingCategories) return _buildCategorySkeleton();

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildAddCategoryButton(),
          ..._categories.map((cat) {
            bool isSelected = _selectedCategory?.id == cat.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(cat.title),
                selected: isSelected,
                onSelected: (s) => setState(() => _selectedCategory = cat),
                selectedColor: const Color(0xFF4776E6),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.blueGrey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.shade200),
                ),
                showCheckmark: false,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategorySkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (context, index) => Container(
            width: 90,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
    );
  }

  Widget _buildAddCategoryButton() {
    return GestureDetector(
      onTap: _showAddCategorySheet,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.add, color: Colors.blueAccent),
      ),
    );
  }

  void _showAddCategorySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 20, left: 24, right: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              const Text("New Category", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              _buildModernInput(controller: _newCatController, hint: "E.g. Personal, Work", icon: Icons.grid_view_rounded),
              const SizedBox(height: 25),
              _sectionLabel("THEME COLOR"),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _availableColors.length,
                  itemBuilder: (context, index) {
                    final color = _availableColors[index];
                    bool isSelected = _pickedColor == color;
                    return GestureDetector(
                      onTap: () => setSheetState(() => _pickedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isSelected ? color : Colors.transparent, width: 2)),
                        child: CircleAvatar(backgroundColor: color, radius: 18, child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),
              _buildGradientButton(
                text: "Create Category",
                onPressed: () async {
                  if (_newCatController.text.isEmpty) return;
                  final hexColor = '#${_pickedColor.value.toRadixString(16).substring(2)}';
                  final newCat = await _categoryController.createCategory({
                    'title': _newCatController.text.trim(),
                    'color': hexColor,
                  });
                  setState(() {
                    _categories.add(newCat);
                    _selectedCategory = newCat;
                  });
                  _newCatController.clear();
                  if (mounted) {
                    Navigator.pop(context);
                    _triggerNotification("Category added!", false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4), 
    child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueGrey.withOpacity(0.5), letterSpacing: 1.2))
  );

  Widget _buildModernInput({required TextEditingController controller, required String hint, required IconData icon, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.black.withOpacity(0.05))),
      child: TextField(
        controller: controller, maxLines: maxLines,
        decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFF4776E6), size: 20), hintText: hint, border: InputBorder.none, contentPadding: const EdgeInsets.all(16)),
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.black.withOpacity(0.05))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 5),
          Text(date != null ? DateFormat('MMM dd').format(date) : "Pick Date", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ]),
      ),
    );
  }

  Widget _buildGradientButton({required String text, required VoidCallback onPressed, bool isLoading = false}) {
    return Container(
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16), 
        gradient: const LinearGradient(colors: [Color(0xFF4776E6), Color(0xFF8E54E9)]), 
        boxShadow: [BoxShadow(color: const Color(0xFF4776E6).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: isLoading 
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
          : Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}