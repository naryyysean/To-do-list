import 'package:flutter/material.dart';

class ModernAppBar extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;

  const ModernAppBar({
    Key? key,
    required this.searchController,
    required this.onSearchChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180.0,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFFF8F9FE),
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: const EdgeInsets.fromLTRB(20, 70, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Daily Tasks', 
                style: TextStyle(color: Color(0xFF1D1D1F), fontWeight: FontWeight.w900, fontSize: 26)),
              const SizedBox(height: 20),
              TextField(
                controller: searchController,
                onChanged: (_) => onSearchChanged(),
                decoration: InputDecoration(
                  hintText: "Search your tasks...",
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15), 
                    borderSide: BorderSide.none
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}