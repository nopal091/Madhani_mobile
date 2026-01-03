import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/mir_model.dart';
import 'package:http/http.dart' as http;
import '../../config.dart';
import 'dart:convert';
import 'mir_detailmir.dart'; // Import halaman tujuan

class MirJawabanPage extends StatefulWidget {
  final MirKategori kategori;
  final int mirId;
  final String pertanyaan;
  final List<Map<String, dynamic>>? pertanyaanList;
  final int? currentIndex;

  const MirJawabanPage({
    super.key,
    required this.kategori,
    required this.mirId,
    required this.pertanyaan,
    this.pertanyaanList,
    this.currentIndex = 0,
  });

  @override
  State<MirJawabanPage> createState() => _MirJawabanPageState();
}

class _MirJawabanPageState extends State<MirJawabanPage> {
  String? kondisi;
  String? rating;
  final TextEditingController keteranganController = TextEditingController();
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _uploading = false;
  int _currentIndex = 0;
  
  List<Map<String, dynamic>>? _pertanyaanList;

  @override
  void initState() {
    super.initState();
    _initializePertanyaan();
  }

  void _initializePertanyaan() {
    _pertanyaanList = widget.pertanyaanList ?? widget.kategori.pertanyaan;
    _currentIndex = widget.currentIndex ?? 0;
    
    debugPrint('📋 Inisialisasi pertanyaan:');
    debugPrint(' - Total pertanyaan: ${_pertanyaanList?.length}');
    debugPrint(' - currentIndex: $_currentIndex');
  }

  int? _getPertanyaanId() {
    if (_pertanyaanList == null || _currentIndex >= _pertanyaanList!.length) {
      return null;
    }

    final pertanyaan = _pertanyaanList![_currentIndex];
    
    final dynamic idValue = pertanyaan['id'] ?? 
                           pertanyaan['id_pertanyaan'] ?? 
                           pertanyaan['id_detail'] ??
                           pertanyaan['pertanyaan_id'] ??
                           pertanyaan['id_pertanyaan_mir'];
    
    if (idValue != null) {
      if (idValue is int) return idValue;
      if (idValue is String) return int.tryParse(idValue);
    }
    
    return _currentIndex + 1;
  }

  String _getPertanyaanText() {
    if (_pertanyaanList == null || _currentIndex >= _pertanyaanList!.length) {
      return widget.pertanyaan;
    }

    final pertanyaan = _pertanyaanList![_currentIndex];
    return pertanyaan['pertanyaan']?.toString() ?? 
           pertanyaan['text']?.toString() ?? 
           pertanyaan['question']?.toString() ?? 
           widget.pertanyaan;
  }

  bool get _isLastQuestion {
    return _pertanyaanList == null || _currentIndex >= _pertanyaanList!.length - 1;
  }

Future<void> _submitJawaban(int idPertanyaan) async {
  if (kondisi == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pilih kondisi terlebih dahulu')),
    );
    return;
  }

  debugPrint("➡️ Kirim jawaban untuk pertanyaan ID: $idPertanyaan, Index: $_currentIndex");

  setState(() => _uploading = true);

  try {
    final uri = Uri.parse(
      '${AppConfig.baseUrl}/mir/detail/simpan/${widget.mirId}',
    );
    final request = http.MultipartRequest('POST', uri);

    final pertanyaanKey = "new_$idPertanyaan";
    request.fields["jawaban[$pertanyaanKey]"] = kondisi!;

    if (kondisi == "not ok") {
      // Untuk kondisi NOT OK
      if (keteranganController.text.isNotEmpty) {
        request.fields["keterangan[$pertanyaanKey]"] = keteranganController.text;
      } else {
        request.fields["keterangan[$pertanyaanKey]"] = ""; // Boleh kosong
      }
      
      // Rating wajib untuk NOT OK
      if (rating != null) {
        request.fields["rating[$pertanyaanKey]"] = rating!;
      } else {
        request.fields["rating[$pertanyaanKey]"] = "A"; // Default value
      }
      
      if (_image != null) {
        final file = await http.MultipartFile.fromPath(
          "foto[$pertanyaanKey]",
          _image!.path,
        );
        request.files.add(file);
      } else {
        // Jika tidak ada foto, kirim string kosong
        request.fields["foto[$pertanyaanKey]"] = "";
      }
    } else {
      // Untuk kondisi OK - KIRIM DEFAULT VALUE, BUKAN STRING KOSONG
      request.fields["keterangan[$pertanyaanKey]"] = ""; // Boleh kosong
      request.fields["rating[$pertanyaanKey]"] = "A"; // ⚠️ JANGAN KOSONG, beri default value
      request.fields["foto[$pertanyaanKey]"] = ""; // String kosong untuk foto
    }

    request.headers['Accept'] = 'application/json';
    
    debugPrint("📤 Data dikirim:");
    debugPrint(" - jawaban[$pertanyaanKey]: $kondisi");
    debugPrint(" - keterangan[$pertanyaanKey]: ${request.fields["keterangan[$pertanyaanKey]"]}");
    debugPrint(" - rating[$pertanyaanKey]: ${request.fields["rating[$pertanyaanKey]"]}");
    debugPrint(" - foto[$pertanyaanKey]: ${request.fields["foto[$pertanyaanKey]"] ?? 'tidak ada'}");

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    debugPrint("📩 Response ${response.statusCode}: $responseBody");

    if (response.statusCode == 200) {
      final data = json.decode(responseBody);
      if (data['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil disimpan!')),
        );
        
        // Setelah berhasil simpan, lanjut ke pertanyaan berikutnya atau redirect
        _goToNextQuestion();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${data['message']}'))
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error Server (${response.statusCode})'),
        ),
      );
    }
  } catch (e) {
    debugPrint("❌ Upload error: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Terjadi kesalahan: $e'))
    );
  } finally {
    setState(() => _uploading = false);
  }
}

  void _goToNextQuestion() {
    // Jika ini bukan pertanyaan terakhir, lanjut ke pertanyaan berikutnya
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _resetForm();
      });
    } else {
      // Jika ini pertanyaan terakhir, redirect ke halaman MirDetailMirPage
      _navigateToDetailPage();
    }
  }

  void _navigateToDetailPage() {
    // Navigasi ke halaman MirDetailMirPage dengan menghapus semua halaman sebelumnya
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => MirDetailMirPage(mirId: widget.mirId),
      ),
      (route) => false, // Hapus semua halaman sebelumnya dari stack
    );
    
    // Tampilkan snackbar konfirmasi
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua pertanyaan telah selesai dijawab!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _resetForm() {
    kondisi = null;
    rating = null;
    keteranganController.clear();
    _image = null;
  }

  void _skipToNextQuestion() {
    // Skip tanpa menyimpan, langsung ke pertanyaan berikutnya
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _resetForm();
      });
    } else {
      // Jika skip di pertanyaan terakhir, redirect ke detail page
      _navigateToDetailPage();
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (picked != null) {
        setState(() {
          _image = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint("Error pick camera: $e");
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
      );
      if (picked != null) {
        setState(() {
          _image = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint("Error pick gallery: $e");
    }
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _pickFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Batal'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingButton(String label, Color color, {double radius = 15}) {
    final bool isSelected = rating == label;
    return GestureDetector(
      onTap: () => setState(() => rating = label),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: isSelected ? color : color.withOpacity(0.20),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final namaKategori = widget.kategori.namaKategori.isNotEmpty
        ? widget.kategori.namaKategori
        : 'Jawaban MIR';

    final pertanyaanId = _getPertanyaanId();
    final pertanyaanText = _getPertanyaanText();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            namaKategori,
            style: const TextStyle(
              color: Color.fromARGB(255, 0, 0, 0),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        actions: [
          // Tombol Skip untuk melewati pertanyaan
          if (_pertanyaanList != null && _pertanyaanList!.length > 1)
            TextButton(
              onPressed: _uploading ? null : _skipToNextQuestion,
              child: Text(
                'Skip',
                style: TextStyle(
                  color: Colors.blue[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background_datamir.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Color.fromARGB(66, 227, 225, 225),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Bagian konten yang bisa di-scroll
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          "Daftar Pekerjaan",
                          style: const TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Progress indicator
                      if (_pertanyaanList != null)
                        Column(
                          children: [
                            LinearProgressIndicator(
                              value: (_currentIndex + 1) / _pertanyaanList!.length,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Pertanyaan ${_currentIndex + 1} dari ${_pertanyaanList!.length}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),
                      
                      // Pertanyaan
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            pertanyaanText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color.fromARGB(255, 0, 0, 0),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Kondisi*",
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Radio<String>(
                            value: "ok",
                            groupValue: kondisi,
                            activeColor: Colors.green,
                            onChanged: (v) => setState(() => kondisi = v),
                          ),
                          const Text(
                            "OK",
                            style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                          ),
                          const SizedBox(width: 20),
                          Radio<String>(
                            value: "not ok",
                            groupValue: kondisi,
                            activeColor: Colors.red,
                            onChanged: (v) => setState(() => kondisi = v),
                          ),
                          const Text(
                            "Not OK",
                            style: TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                          ),
                        ],
                      ),

                      // Field tambahan untuk kondisi "not ok"
                      if (kondisi == "not ok") ...[
                        const SizedBox(height: 16),
                        const Text(
                          "Keterangan",
                          style: TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: keteranganController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: "Masukkan keterangan...",
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          "Rating",
                          style: TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildRatingButton("A", Colors.green),
                            const SizedBox(width: 8),
                            _buildRatingButton("B", Colors.orange),
                            const SizedBox(width: 8),
                            _buildRatingButton("C", Colors.red),
                            const SizedBox(width: 8),
                            _buildRatingButton("X", const Color.fromARGB(255, 0, 0, 0)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          "Foto",
                          style: TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: _showPickOptions,
                          child: Container(
                            height: 160,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                              image: _image != null
                                  ? DecorationImage(
                                      image: FileImage(_image!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: _image == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        size: 40,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tap untuk mengambil foto',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ),

              // Tombol aksi - SELALU DI BAWAH LAYAR
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Tombol Previous
                    if (_currentIndex > 0)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _uploading
                                ? null
                                : () {
                                    setState(() {
                                      _currentIndex--;
                                      _resetForm();
                                    });
                                  },
                            child: const Text(
                              "Previous",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Tombol Next/Selesai
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: _uploading
                            ? null
                            : () {
                                if (pertanyaanId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Tidak dapat memproses pertanyaan.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                _submitJawaban(pertanyaanId);
                              },
                        child: _uploading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isLastQuestion ? "Selesai" : "Next",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}