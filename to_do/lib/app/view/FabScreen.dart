import 'package:flutter/material.dart';

class FabScreen extends StatelessWidget {
  const FabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 250, 248, 248),
      appBar: AppBar(
        title: const Text('FAB Screen',style: TextStyle(fontWeight: FontWeight.bold),),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: const Center(
        child: Text('FAB Page'),
      ),
    );
  }
}