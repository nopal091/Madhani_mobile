import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../models/mir_model.dart';
import '../../config.dart';
import 'mir_jawaban.dart';

class MirPertanyaanPage extends StatefulWidget {
  final MirKategori kategori;
  final int mirId;

  const MirPertanyaanPage({
    super.key,
    required this.kategori,
    required this.mirId,
  });

  @override
  State<MirPertanyaanPage> createState() => _MirPertanyaanPageState();
}

class _MirPertanyaanPageState extends State<MirPertanyaanPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> pertanyaanList = [];
  List<Map<String, dynamic>> filteredList = [];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchPertanyaan();
  }

  Future<void> fetchPertanyaan() async {
    try {
      final String baseUrl = AppConfig.baseUrl;
      final url = Uri.parse(
        '$baseUrl/mir/detail/pertanyaan/${widget.mirId}/${widget.kategori.id}',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true && data['pertanyaan'] != null) {
          setState(() {
            pertanyaanList = List<Map<String, dynamic>>.from(
              data['pertanyaan'],
            );
            filteredList = pertanyaanList;
            isLoading = false;
          });
          
          // Debug: print struktur data pertanyaan
          debugPrint('📥 Data pertanyaan berhasil di-load:');
          debugPrint(' - Jumlah pertanyaan: ${pertanyaanList.length}');
          if (pertanyaanList.isNotEmpty) {
            debugPrint(' - Struktur pertanyaan pertama: ${pertanyaanList[0]}');
            debugPrint(' - Keys pertanyaan pertama: ${pertanyaanList[0].keys}');
          }
        } else {
          setState(() {
            isLoading = false;
            pertanyaanList = [];
            filteredList = [];
          });
        }
      } else {
        debugPrint('Gagal load data: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetchPertanyaan: $e');
      setState(() => isLoading = false);
    }
  }

  void filterSearch(String query) {
    setState(() {
      filteredList = pertanyaanList
          .where(
            (p) => (p['pertanyaan'] ?? '').toString().toLowerCase().contains(
              query.toLowerCase(),
            ),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final namaKategori = widget.kategori.namaKategori.isNotEmpty
        ? widget.kategori.namaKategori
        : 'Pertanyaan MIR';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          namaKategori,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/Background_detailmir.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      // 🔍 Search bar
                      TextField(
                        controller: searchController,
                        onChanged: filterSearch,
                        decoration: InputDecoration(
                          hintText: 'Cari pertanyaan...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 📋 Daftar pertanyaan
                      Expanded(
                        child: filteredList.isEmpty
                            ? const Center(
                                child: Text(
                                  'Tidak ada pertanyaan ditemukan',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: filteredList.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final item = filteredList[index];
                                  final teks = item['pertanyaan'] ?? '-';
                                  final jawaban = item['jawaban'] ?? '';

                                  // 🔘 Tentukan warna & teks tombol
                                  Color btnColor;
                                  String btnLabel;
                                  if (jawaban.toLowerCase() == 'ok') {
                                    btnColor = Colors.green;
                                    btnLabel = 'OK';
                                  } else if (jawaban.toLowerCase() ==
                                      'not ok') {
                                    btnColor = Colors.red;
                                    btnLabel = 'Not OK';
                                  } else {
                                    btnColor = Colors.blueAccent;
                                    btnLabel = 'Jawaban';
                                  }

                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              teks,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: btnColor,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                    vertical: 10,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),
                                            onPressed: () {
                                              // Debug sebelum navigasi
                                              debugPrint('🚀 Navigasi ke Jawaban:');
                                              debugPrint(' - Item data: $item');
                                              debugPrint(' - Item keys: ${item.keys}');
                                              debugPrint(' - ID yang tersedia: ${item['id'] ?? item['id_pertanyaan'] ?? item['id_detail']}');
                                              
                                              // Navigasi ke halaman jawaban dengan mengirim data pertanyaan
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      MirJawabanPage(
                                                    kategori: widget.kategori,
                                                    mirId: widget.mirId,
                                                    pertanyaan: teks,
                                                    pertanyaanList: pertanyaanList, // 🆕 KIRIM SEMUA DATA PERTANYAAN
                                                    currentIndex: index, // 🆕 KIRIM INDEX YANG DIPILIH
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              btnLabel,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}