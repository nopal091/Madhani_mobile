import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TestApiPage extends StatefulWidget {
  const TestApiPage({super.key});

  @override
  State<TestApiPage> createState() => _TestApiPageState();
}

class _TestApiPageState extends State<TestApiPage> {
  String result = "Memuat...";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final data = await ApiService.getData('test');
      setState(() {
        result = data['message'];
      });
    } catch (e) {
      setState(() {
        result = "Gagal mengambil data: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tes API Laravel')),
      body: Center(
        child: Text(result, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
