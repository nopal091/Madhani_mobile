import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';
import '../../models/mir_model.dart';

class MirEditPage extends StatefulWidget {
  final MirModel mir;

  const MirEditPage({super.key, required this.mir});

  @override
  State<MirEditPage> createState() => _MirEditPageState();
}

class _MirEditPageState extends State<MirEditPage> {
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
    _initData();
  }

  void _initData() {
    selectedUnit = widget.mir.idUnit?.toString();
    selectedBahasa = widget.mir.bahasa;
    selectedShift = widget.mir.shift;
    tanggalController.text = widget.mir.tanggal ?? '';
    hourMeterController.text = widget.mir.hourMeter?.toString() ?? '';
  }

  Future<void> _fetchUnits() async {
    try {
      final response = await http.get(Uri.parse('${AppConfig.baseUrl}/unit'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          units = data['unit'];
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat unit: $e')),
      );
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          DateTime.tryParse(widget.mir.tanggal ?? '') ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _updateData() async {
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
      final prefs = await SharedPreferences.getInstance();
      final idUser = prefs.getInt('id_user');
      if (idUser == null) throw Exception('User tidak ditemukan.');

      final url = Uri.parse('${AppConfig.baseUrl}/mir/${widget.mir.id}');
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
          const SnackBar(content: Text('Data MIR berhasil diperbarui!')),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception(data['message'] ?? 'Gagal memperbarui data.');
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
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
          "Edit Data MIR",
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
          SizedBox.expand(
            child: Image.asset(
              'assets/background_tambahmir.png',
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDropdownField(
                    label: "Unit",
                    value: units.any((u) => u['id'].toString() == selectedUnit)
                        ? selectedUnit
                        : null,
                    items: units
                        .map((u) => DropdownMenuItem(
                              value: u['id'].toString(),
                              child: Text(u['nama']),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => selectedUnit = val),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Hour Meter", hourMeterController),
                  const SizedBox(height: 15),

                  _buildDropdownField(
                    label: "Bahasa",
                    value: bahasas.contains(selectedBahasa)
                        ? selectedBahasa
                        : null,
                    items: bahasas
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedBahasa = val),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    "Tanggal",
                    tanggalController,
                    readOnly: true,
                    onTap: _selectDate,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  const SizedBox(height: 15),

                  _buildDropdownField(
                    label: "Shift",
                    value:
                        shifts.contains(selectedShift) ? selectedShift : null,
                    items: shifts
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedShift = val),
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _updateData,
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
                              "Update",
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

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          decoration: _inputDecoration(label).copyWith(suffixIcon: suffixIcon),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black)),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          decoration: _inputDecoration("Pilih $label"),
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
