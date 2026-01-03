import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../models/mir_model.dart';
import '../../config.dart';
import 'mir_pertanyaan.dart';

class MirDetailMirPage extends StatefulWidget {
  final int mirId;

  const MirDetailMirPage({super.key, required this.mirId});

  @override
  State<MirDetailMirPage> createState() => _MirDetailMirPageState();
}

class _MirDetailMirPageState extends State<MirDetailMirPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  MirModel? _mir;
  List<MirKategori> _kategoriList = [];
  List<MirKategori> _filteredKategori = [];

  @override
  void initState() {
    super.initState();
    _fetchMirDetail();
  }

  Future<void> _fetchMirDetail() async {
    setState(() => _isLoading = true);

    try {
      final String baseUrl = AppConfig.baseUrl;
      final url = Uri.parse('$baseUrl/mir/detail/kategori/${widget.mirId}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _mir = MirModel.fromJson(data['mir']);
          _kategoriList = (data['kategori'] as List)
              .map((e) => MirKategori.fromJson(e))
              .toList();
          _filteredKategori = _kategoriList;
          _isLoading = false;
        });
      } else {
        throw Exception('Gagal load data: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Error fetch MIR detail: $e");
    }
  }

  void _filterKategori(String keyword) {
    setState(() {
      _filteredKategori = _kategoriList
          .where(
            (item) =>
                item.namaKategori.toLowerCase().contains(keyword.toLowerCase()),
          )
          .toList();
    });
  }

  // Method untuk mendapatkan teks progress yang benar
  String _getProgressText(MirKategori kategori) {
    try {
      final jumlahTerisi = kategori.jumlahPertanyaan ?? 0;
      final total = kategori.totalPertanyaan ?? 0;
      return "$jumlahTerisi of $total";
    } catch (e) {
      return "0 of 0";
    }
  }

  // Method untuk menentukan warna progress
  Color _getProgressColor(MirKategori kategori) {
    try {
      final jumlahTerisi = kategori.jumlahPertanyaan ?? 0;
      final total = kategori.totalPertanyaan ?? 0;
      
      if (total == 0) return Colors.grey;
      
      if (jumlahTerisi == total) {
        return Colors.green; // Sudah selesai semua
      } else if (jumlahTerisi > 0) {
        return Colors.orange; // Sedang berjalan
      } else {
        return Colors.red; // Belum mulai
      }
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🖼️ Background + overlay gelap
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/Background_detailmir.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            color: const Color.fromARGB(
              255,
              217,
              216,
              216,
            ).withOpacity(0.45), // overlay biar gelap
          ),

          // 📋 Konten utama
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔝 Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Color.fromARGB(255, 0, 0, 0),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Detail MIR",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 0, 0, 0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  /// 🔍 Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _filterKategori,
                      decoration: const InputDecoration(
                        icon: Icon(Icons.search, color: Colors.grey),
                        hintText: "Cari Jenis Data MIR",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  /// 📋 List kategori
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _filteredKategori.isEmpty
                            ? const Center(
                                child: Text(
                                  "Tidak ada kategori ditemukan",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _filteredKategori.length,
                                itemBuilder: (context, index) {
                                  final item = _filteredKategori[index];
                                  final namaKategori = item.namaKategori;
                                  final progressText = _getProgressText(item);
                                  final progressColor = _getProgressColor(item);

                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        /// Nama kategori + progres
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                namaKategori,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                progressText,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: progressColor,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),

                                        /// Tombol detail
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blueAccent,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 8,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(
                                                20,
                                              ),
                                            ),
                                          ),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    MirPertanyaanPage(
                                                  kategori: item,
                                                  mirId: widget.mirId,
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            "Detail",
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}