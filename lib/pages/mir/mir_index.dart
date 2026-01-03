import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/mir_model.dart';
import '../../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'mir_tambah.dart';
import 'mir_info.dart';

class MirIndexPage extends StatefulWidget {
  const MirIndexPage({super.key});

  @override
  State<MirIndexPage> createState() => _MirIndexPageState();
}

class _MirIndexPageState extends State<MirIndexPage> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = true;

  List<MirModel> _mirList = [];
  List<MirModel> _filteredMirList = [];

  Future<void> _fetchMirData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? idUser = prefs.getInt('id_user');
      final int? levelUser = prefs.getInt('level_user');

      if (idUser == null || levelUser == null) {
        throw Exception("Data user tidak ditemukan, silakan login ulang");
      }

      // 🔹 gunakan fetchData (GET) bukan fetchWithBody (POST)
      final response = await ApiService.fetchData(
        "mir?id_user=$idUser&level_user=$levelUser",
      );

      print("📦 API Response: $response");

      if (response["success"] == true && response["mir"] != null) {
        final List<dynamic> list = response["mir"];

        setState(() {
          _mirList = list.map((e) => MirModel.fromJson(e)).toList();
          _filteredMirList = _mirList;
          _isLoading = false;
        });
      } else {
        print("⚠️ Tidak ada data MIR ditemukan");
        setState(() {
          _mirList = [];
          _filteredMirList = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Error saat fetch data MIR: $e");
      setState(() {
        _mirList = [];
        _filteredMirList = [];
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal memuat data MIR: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _filterData(String query) {
    setState(() {
      _filteredMirList = _mirList.where((mir) {
        final tanggal = mir.tanggal?.toLowerCase() ?? '';
        final unit = mir.namaUnit?.toLowerCase() ?? '';
        final user = mir.namaUser?.toLowerCase() ?? '';
        final shift = mir.shift?.toLowerCase() ?? '';
        return tanggal.contains(query.toLowerCase()) ||
            unit.contains(query.toLowerCase()) ||
            user.contains(query.toLowerCase()) ||
            shift.contains(query.toLowerCase());
      }).toList();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        final dateStr = DateFormat('yyyy-MM-dd').format(picked);
        _filteredMirList = _mirList
            .where((mir) => mir.tanggal == dateStr)
            .toList();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchMirData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Data MIR",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color.fromARGB(255, 47, 47, 47),
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background_datamir.png',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: const Color.fromARGB(255, 153, 152, 152).withOpacity(0.3),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  /// 🔍 Search & Calendar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _filterData,
                            decoration: const InputDecoration(
                              hintText: "Cari Data MIR...",
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () => _selectDate(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 50,
                          width: 55,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.calendar_month,
                            color: Colors.blueAccent,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  /// 📋 List MIR
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _filteredMirList.isEmpty
                        ? const Center(
                            child: Text(
                              "Tidak ada data MIR",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchMirData,
                            child: ListView.builder(
                              itemCount: _filteredMirList.length,
                              itemBuilder: (context, index) {
                                final mir = _filteredMirList[index];
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    leading: CircleAvatar(
                                      radius: 26,
                                      backgroundColor: Colors.blueAccent
                                          .withOpacity(0.9),
                                      child: const Icon(
                                        Icons.assignment_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                    title: Text(
                                      mir.namaUnit != null &&
                                              mir.namaUnit!.isNotEmpty
                                          ? mir.namaUnit!
                                          : 'Unit Tidak Diketahui',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Tanggal: ${mir.tanggal ?? '-'}",
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Colors.black54,
                                            ),
                                          ),
                                          if (mir.status != null &&
                                              mir.status!.isNotEmpty)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: mir.status == 'Selesai'
                                                    ? Colors.green.withOpacity(
                                                        0.15,
                                                      )
                                                    : Colors.orange.withOpacity(
                                                        0.15,
                                                      ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                mir.status!,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: mir.status == 'Selesai'
                                                      ? Colors.green.shade700
                                                      : Colors.orange.shade700,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),

                                    /// 🔘 Tombol "Lihat Data"
                                    trailing: ElevatedButton.icon(
                                      onPressed: () async {
                                        // ✅ ubah ke async agar bisa menunggu hasil dari Navigator
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => MirInfoPage(
                                              mir: mir,
                                            ), // kirim objek MirModel ke halaman detail
                                          ),
                                        );

                                        // ✅ Jika halaman detail menghapus data, refresh ulang daftar
                                        if (result == true) {
                                          await _fetchMirData(); // panggil ulang data agar langsung update
                                        }
                                      },
                                      label: const Text(
                                        "Lihat Data",
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blueAccent,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        elevation: 2,
                                      ),
                                    ),

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    tileColor: Colors.white,
                                    onTap: () {
                                      // Opsional: bisa kosong karena sudah ada tombol "Lihat Data"
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      /// ➕ Tombol tambah
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MirTambahPage()),
          );
        },
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.add),
      ),
    );
  }
}
