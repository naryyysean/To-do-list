import '../model/category_model.dart';
import '../utils/api_service.dart';

class CategoryController {
  
  // 1. FETCH ALL
  Future<List<Category>> fetchCategories() async {
    final data = await ApiService.get('categories');
    return data.map<Category>((json) => Category.fromJson(json)).toList();
  }

  // 2. CREATE (Used in your Create Task screen)
  Future<Category> createCategory(Map<String, dynamic> body) async {
    final data = await ApiService.post('create/categories', body);
    // Handles both wrapped {data: {...}} and flat responses
    final categoryData = data['data'] ?? data;
    return Category.fromJson(categoryData);
  }

  Future<bool> updateCategory(int id, Map<String, dynamic> body) async {
    try {
      // Matches your PHP update(Request $request, $id)
      final response = await ApiService.post('update/categories/$id', body);
      return response != null;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      // Matches your PHP destroy($id)
      final response = await ApiService.post('delete/categories/$id', {});
      return response != null;
    } catch (e) {
      return false;
    }
  }
}
