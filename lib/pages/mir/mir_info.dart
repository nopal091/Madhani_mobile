import 'package:flutter/material.dart';
import '../../models/mir_model.dart';
import 'mir_edit.dart';
import '../../services/api_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';
import 'mir_detailmir.dart';

class MirInfoPage extends StatelessWidget {
  final MirModel mir;

  const MirInfoPage({super.key, required this.mir});

  Future<void> _deleteMir(BuildContext context) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Apakah Anda yakin ingin menghapus data MIR ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (!confirm) return;

    try {
      final url = Uri.parse("${AppConfig.baseUrl}/mir/${mir.id}");
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Data MIR berhasil dihapus."),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(
            context,
            true,
          ); // kembali ke halaman sebelumnya dan refresh
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? "Gagal menghapus data."),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal menghapus data (${response.statusCode})."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Terjadi kesalahan: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gabungkan semua info unit
    String unitInfo = '';
    if (mir.namaType != null && mir.namaUnit != null && mir.modelUnit != null) {
      unitInfo = '[${mir.namaType}] ${mir.namaUnit} - ${mir.modelUnit}';
    } else if (mir.namaUnit != null && mir.modelUnit != null) {
      unitInfo = '${mir.namaUnit} - ${mir.modelUnit}';
    } else if (mir.namaUnit != null) {
      unitInfo = mir.namaUnit!;
    } else {
      unitInfo = '-';
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Informasi Data MIR",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color.fromARGB(255, 47, 47, 47),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background gambar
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 🔵 Tombol print di luar container
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () {
                      // TODO: Tambahkan aksi generate PDF
                    },
                    child: const Icon(Icons.print, color: Colors.white),
                  ),

                  const SizedBox(height: 20),

                  // 🧾 Container putih info MIR
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Table(
                      columnWidths: const {
                        0: FixedColumnWidth(150),
                        1: FixedColumnWidth(10),
                        2: FlexColumnWidth(),
                      },
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      children: [
                        _buildTableRow('Nama Mekanik', mir.namaUser ?? '-'),
                        _buildTableRow('Unit', unitInfo),
                        _buildTableRow('Tanggal', mir.tanggal ?? '-'),
                        _buildTableRow(
                          'Hour Meter',
                          mir.hourMeter?.toString() ?? '-',
                        ),
                        _buildTableRow('Shift', mir.shift ?? '-'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 🎨 Barisan tombol aksi bawah
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        Icons.edit,
                        Colors.green,
                        "Edit",
                        () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MirEditPage(mir: mir),
                            ),
                          );

                          if (result == true) {
                            Navigator.pop(context, true);
                          }
                        },
                      ),
                      _buildActionButton(
                        Icons.description,
                        Colors.lightBlue,
                        "Detail MIR",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MirDetailMirPage(
                                mirId: mir.id!, // <-- kirim ID MIR dari model
                              ),
                            ),
                          );
                        },
                      ),

                      _buildActionButton(
                        Icons.build,
                        Colors.orange,
                        "Kerusakan",
                        () {
                          // TODO: aksi tools
                        },
                      ),
                      _buildActionButton(
                        Icons.delete,
                        Colors.red,
                        "Hapus",
                        () => _deleteMir(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            ':',
            style: TextStyle(fontSize: 20, color: Colors.black87),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    Color color,
    String label,
    VoidCallback onPressed,
  ) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
