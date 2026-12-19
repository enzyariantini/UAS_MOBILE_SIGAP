
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/theme/app_theme.dart';
import '../models/report_model.dart';
import '../providers/report_provider.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  static const List<String> _conditionOptions = [
    'Tidak ada kerusakan terlihat',
    'Kerusakan ringan',
    'Kerusakan berat',
    'Membutuhkan bantuan segera',
  ];

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _reporterNameController =
      TextEditingController();
  final TextEditingController _locationController =
      TextEditingController();
  final TextEditingController _dateTimeController =
      TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();

  DateTime? _selectedDateTime;
  String? _selectedCondition;

  double? _latitude;
  double? _longitude;
  Uint8List? _photoBytes;

  bool _hasSubmitted = false;
  bool _isGettingLocation = false;
  bool _isPickingImage = false;

  @override
  void dispose() {
    _reporterNameController.dispose();
    _locationController.dispose();
    _dateTimeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day/$month/$year, $hour:$minute';
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(now) ? now : initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _selectedDateTime = combined;
      _dateTimeController.text = _formatDateTime(combined);
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage(
          'Layanan lokasi belum aktif. Aktifkan GPS perangkat terlebih dahulu.',
        );
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Izin lokasi belum diberikan.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan perangkat atau browser.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      _showMessage('Lokasi GPS berhasil diperoleh.');
    } catch (e) {
      _showMessage('Gagal mengambil lokasi GPS: $e');
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1200,
      );

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() => _photoBytes = bytes);
      _showMessage('Foto berhasil ditambahkan.');
    } catch (e) {
      _showMessage('Gagal mengambil foto: $e');
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _removePhoto() {
    setState(() => _photoBytes = null);
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong.';
    }
    return null;
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: alignLabelWithHint,
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppTheme.lightGrey,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      labelStyle: const TextStyle(
        fontSize: 13,
        color: AppTheme.mediumGrey,
      ),
      hintStyle: const TextStyle(
        fontSize: 12,
        color: AppTheme.mediumGrey,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppTheme.primaryRed,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppTheme.error,
          width: 1.5,
        ),
      ),
    );
  }

  void _submitReport() {
    setState(() => _hasSubmitted = true);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final report = ReportModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      reporterName: _reporterNameController.text.trim(),
      location: _locationController.text.trim(),
      dateTime: _dateTimeController.text.trim(),
      condition: _selectedCondition!,
      description: _descriptionController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      photoBytes: _photoBytes,
    );

    context.read<ReportProvider>().addReport(report);

    _showMessage(
      'Laporan gempa berhasil ditambahkan ke riwayat.',
    );

    _formKey.currentState!.reset();

    _reporterNameController.clear();
    _locationController.clear();
    _dateTimeController.clear();
    _descriptionController.clear();

    setState(() {
      _selectedDateTime = null;
      _selectedCondition = null;
      _latitude = null;
      _longitude = null;
      _photoBytes = null;
      _hasSubmitted = false;
    });
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryRed,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.darkGrey,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Laporkan Kondisi Gempa',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Bantu sampaikan informasi kondisi di sekitar Anda agar dapat menjadi perhatian dan tindak lanjut.',
            style: TextStyle(
              fontSize: 12,
              height: 1.55,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return _buildSection(
      title: 'Lokasi GPS',
      subtitle: 'Koordinat posisi perangkat Anda',
      icon: Icons.my_location_outlined,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: _latitude != null && _longitude != null
                ? const Color(0xFFEAF6EF)
                : AppTheme.lightGrey,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _latitude != null && _longitude != null
                  ? const Color(0xFFB9DEC7)
                  : AppTheme.borderGrey,
            ),
          ),
          child: _latitude != null && _longitude != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: AppTheme.success,
                          size: 18,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Lokasi berhasil diperoleh',
                          style: TextStyle(
                            color: AppTheme.success,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Latitude: $_latitude',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Longitude: $_longitude',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                  ],
                )
              : const Row(
                  children: [
                    Icon(
                      Icons.location_searching,
                      color: AppTheme.mediumGrey,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Koordinat GPS belum diambil.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            onPressed: _isGettingLocation
                ? null
                : _getCurrentLocation,
            icon: _isGettingLocation
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, size: 18),
            label: Text(
              _isGettingLocation
                  ? 'Mengambil Lokasi...'
                  : 'Ambil Lokasi Saya',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.navy,
              side: const BorderSide(color: AppTheme.borderGrey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoSection() {
    return _buildSection(
      title: 'Foto Kejadian',
      subtitle: 'Dokumentasi kondisi di lokasi',
      icon: Icons.camera_alt_outlined,
      children: [
        if (_photoBytes != null)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _photoBytes!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: IconButton(
                  onPressed: _removePhoto,
                  tooltip: 'Hapus foto',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryRed,
                  ),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ],
          )
        else
          Container(
            width: double.infinity,
            height: 135,
            decoration: BoxDecoration(
              color: AppTheme.lightGrey,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderGrey),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 35,
                  color: AppTheme.mediumGrey,
                ),
                SizedBox(height: 9),
                Text(
                  'Belum ada foto yang dipilih',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 13),
        if (_isPickingImage)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Kamera'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                    side: const BorderSide(color: AppTheme.borderGrey),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Galeri'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                    side: const BorderSide(color: AppTheme.borderGrey),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildConditionSection() {
    return _buildSection(
      title: 'Kondisi Kejadian',
      subtitle: 'Pilih kondisi yang paling sesuai',
      icon: Icons.fact_check_outlined,
      children: [
        FormField<String>(
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Pilih salah satu kondisi kejadian.';
            }
            return null;
          },
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ..._conditionOptions.map((option) {
                  final isSelected = _selectedCondition == option;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: InkWell(
                      onTap: () {
                        setState(() => _selectedCondition = option);
                        field.didChange(option);
                      },
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryRed.withValues(alpha: 0.06)
                              : AppTheme.lightGrey,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryRed
                                : AppTheme.borderGrey,
                            width: isSelected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? AppTheme.primaryRed
                                  : AppTheme.mediumGrey,
                              size: 20,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: AppTheme.darkGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 5, top: 3),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        _buildFieldLabel('Deskripsi Kondisi atau Dampak Gempa'),
        TextFormField(
          controller: _descriptionController,
          minLines: 4,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => _validateRequired(
            value,
            'Deskripsi kondisi atau dampak gempa',
          ),
          decoration: _inputDecoration(
            label: 'Deskripsi',
            hint: 'Jelaskan getaran, kondisi bangunan, atau dampak lain yang terlihat.',
            icon: Icons.description_outlined,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        title: const Text(
          'Buat Laporan Gempa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.navy,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                autovalidateMode: _hasSubmitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 17),

                    _buildSection(
                      title: 'Data Kejadian',
                      subtitle: 'Informasi dasar pelapor dan kejadian',
                      icon: Icons.assignment_outlined,
                      children: [
                        _buildFieldLabel('Nama Pelapor'),
                        TextFormField(
                          controller: _reporterNameController,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) =>
                              _validateRequired(value, 'Nama pelapor'),
                          decoration: _inputDecoration(
                            label: 'Nama Pelapor',
                            hint: 'Masukkan nama lengkap Anda',
                            icon: Icons.person_outline,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildFieldLabel('Lokasi Kejadian'),
                        TextFormField(
                          controller: _locationController,
                          keyboardType: TextInputType.streetAddress,
                          textCapitalization:
                              TextCapitalization.sentences,
                          validator: (value) =>
                              _validateRequired(value, 'Lokasi kejadian'),
                          decoration: _inputDecoration(
                            label: 'Lokasi Kejadian',
                            hint: 'Masukkan alamat atau nama lokasi',
                            icon: Icons.location_on_outlined,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildFieldLabel('Tanggal dan Waktu Kejadian'),
                        TextFormField(
                          controller: _dateTimeController,
                          readOnly: true,
                          onTap: _pickDateTime,
                          validator: (value) => _validateRequired(
                            value,
                            'Tanggal dan waktu kejadian',
                          ),
                          decoration: _inputDecoration(
                            label: 'Tanggal dan Waktu',
                            hint: 'Pilih tanggal dan waktu kejadian',
                            icon: Icons.calendar_today_outlined,
                            suffixIcon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppTheme.mediumGrey,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),
                    _buildLocationSection(),
                    const SizedBox(height: 14),
                    _buildPhotoSection(),
                    const SizedBox(height: 14),
                    _buildConditionSection(),
                    const SizedBox(height: 20),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _submitReport,
                        icon: const Icon(Icons.send_outlined, size: 19),
                        label: const Text(
                          'Kirim Laporan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: AppTheme.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: AppTheme.mediumGrey,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Pastikan informasi yang dikirim sesuai kondisi sebenarnya.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.mediumGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
