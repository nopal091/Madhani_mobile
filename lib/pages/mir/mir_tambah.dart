import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:madhani_mobile/config.dart';

class MirTambahPage extends StatefulWidget {
  const MirTambahPage({super.key});

  @override
  State<MirTambahPage> createState() => _MirTambahPageState();
}

class _MirTambahPageState extends State<MirTambahPage> {
  String? selectedUnit;
  String? selectedBahasa;
  String? selectedShift;

  final TextEditingController hourMeterController = TextEditingController();
  final TextEditingController tanggalController = TextEditingController();

  bool _isLoading = false;

  List<dynamic> units = [];
  final List<String> bahasas = ['Indonesia', 'English'];
  final List<String> shifts = ['Day', 'Night'];

  @override
  void initState() {
    super.initState();
    _fetchUnits();
  }

  // ✅ Fungsi untuk fetch data unit dari API
  Future<void> _fetchUnits() async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/unit');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          units = data['unit']; // pastikan key-nya sesuai response API
        });
      } else {
        throw Exception('Gagal memuat unit: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error memuat unit: $e')),
      );
    }
  }

  // ✅ Pilih tanggal (date picker)
  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // ✅ Fungsi untuk simpan data MIR ke API
  Future<void> _simpanData() async {
    if (selectedUnit == null ||
        selectedBahasa == null ||
        selectedShift == null ||
        tanggalController.text.isEmpty ||
        hourMeterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua field!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Ambil id_user dari SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final idUser = prefs.getInt('id_user');

      if (idUser == null) {
        throw Exception('ID user tidak ditemukan. Harap login ulang.');
      }

      final url = Uri.parse('${AppConfig.baseUrl}/mir');
      final body = {
        'id_user': idUser.toString(),
        'id_unit': selectedUnit!,
        'tanggal': tanggalController.text,
        'hour_meter': hourMeterController.text,
        'shift': selectedShift!,
        'bahasa': selectedBahasa!,
      };

      final response = await http.post(url, body: body);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data MIR berhasil disimpan!')),
        );
        Navigator.pop(context, true); // kembali ke halaman sebelumnya
      } else {
        throw Exception(data['message'] ?? 'Gagal menyimpan data');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          "Tambah Data MIR",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Background
          SizedBox.expand(
            child: Image.asset(
              'assets/background_tambahmir.png',
              fit: BoxFit.cover,
            ),
          ),

          // Form
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Unit",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  DropdownButtonFormField<String>(
                    decoration: _inputDecoration("Pilih Unit"),
                    value: selectedUnit,
                    items: units
                        .map(
                          (u) => DropdownMenuItem(
                            value: u['id']
                                .toString(), // 👈 ubah dari u['id_unit']
                            child: Text(
                              u['nama'],
                            ), // 👈 ubah dari u['nama_unit']
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => selectedUnit = val),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    "Hour Meter",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: hourMeterController,
                    decoration: _inputDecoration("Masukkan Hour Meter"),
                  ),
                  const SizedBox(height: 15),

                  const Text(
                    "Bahasa",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  DropdownButtonFormField<String>(
                    decoration: _inputDecoration("Pilih Bahasa"),
                    value: selectedBahasa,
                    items: bahasas
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedBahasa = val),
                  ),
                  const SizedBox(height: 15),

                  const Text(
                    "Tanggal",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: tanggalController,
                    readOnly: true,
                    onTap: _selectDate,
                    decoration: _inputDecoration(
                      "Pilih Tanggal",
                    ).copyWith(suffixIcon: const Icon(Icons.calendar_today)),
                  ),
                  const SizedBox(height: 15),

                  const Text(
                    "Shift",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  DropdownButtonFormField<String>(
                    decoration: _inputDecoration("Pilih Shift"),
                    value: selectedShift,
                    items: shifts
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedShift = val),
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _simpanData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Simpan",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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

  // 🎨 Input decoration style
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
