
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../earthquake/models/earthquake_model.dart';
import '../../earthquake/providers/earthquake_provider.dart';

class AdminEarthquakeFormScreen extends StatefulWidget {
  final EarthquakeModel? earthquake;

  const AdminEarthquakeFormScreen({
    super.key,
    this.earthquake,
  });

  @override
  State<AdminEarthquakeFormScreen> createState() =>
      _AdminEarthquakeFormScreenState();
}

class _AdminEarthquakeFormScreenState
    extends State<AdminEarthquakeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _locationController;
  late final TextEditingController _regionController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _magnitudeController;
  late final TextEditingController _depthController;
  late final TextEditingController _dateTimeController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _impactController;
  late final TextEditingController _sourceController;

  bool _hasSubmitted = false;

  bool get _isEditMode => widget.earthquake != null;

  @override
  void initState() {
    super.initState();

    final item = widget.earthquake;

    _locationController =
        TextEditingController(text: item?.location ?? '');
    _regionController =
        TextEditingController(text: item?.region ?? '');

    _latitudeController = TextEditingController(
      text: item?.latitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: item?.longitude?.toString() ?? '',
    );

    _magnitudeController = TextEditingController(
      text: item != null ? item.magnitude.toString() : '',
    );
    _depthController = TextEditingController(
      text: item != null ? item.depth.toString() : '',
    );
    _dateTimeController =
        TextEditingController(text: item?.dateTime ?? '');
    _descriptionController =
        TextEditingController(text: item?.description ?? '');
    _impactController =
        TextEditingController(text: item?.impact ?? '');
    _sourceController =
        TextEditingController(text: item?.source ?? 'Data Simulasi');
  }

  @override
  void dispose() {
    _locationController.dispose();
    _regionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _magnitudeController.dispose();
    _depthController.dispose();
    _dateTimeController.dispose();
    _descriptionController.dispose();
    _impactController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label tidak boleh kosong.';
    }
    return null;
  }

  String? _validateMagnitude(String? value) {
    final trimmed = value?.trim().replaceAll(',', '.') ?? '';

    if (trimmed.isEmpty) {
      return 'Magnitudo tidak boleh kosong.';
    }

    final parsed = double.tryParse(trimmed);

    if (parsed == null || parsed <= 0 || parsed > 10) {
      return 'Masukkan magnitudo valid (0.1 - 10.0).';
    }

    return null;
  }

  String? _validateDepth(String? value) {
    final trimmed = value?.trim().replaceAll(',', '.') ?? '';

    if (trimmed.isEmpty) {
      return 'Kedalaman tidak boleh kosong.';
    }

    final parsed = double.tryParse(trimmed);

    if (parsed == null || parsed <= 0) {
      return 'Masukkan kedalaman valid dalam km (> 0).';
    }

    return null;
  }

  String? _validateLatitude(String? value) {
    final latitudeText = value?.trim().replaceAll(',', '.') ?? '';
    final longitudeText = _longitudeController.text
        .trim()
        .replaceAll(',', '.');

    if (latitudeText.isEmpty && longitudeText.isEmpty) {
      return null;
    }

    if (latitudeText.isEmpty) {
      return 'Latitude harus diisi.';
    }

    final latitude = double.tryParse(latitudeText);

    if (latitude == null || latitude < -90 || latitude > 90) {
      return 'Latitude harus antara -90 dan 90.';
    }

    return null;
  }

  String? _validateLongitude(String? value) {
    final latitudeText =
        _latitudeController.text.trim().replaceAll(',', '.');
    final longitudeText = value?.trim().replaceAll(',', '.') ?? '';

    if (latitudeText.isEmpty && longitudeText.isEmpty) {
      return null;
    }

    if (longitudeText.isEmpty) {
      return 'Longitude harus diisi.';
    }

    final longitude = double.tryParse(longitudeText);

    if (longitude == null || longitude < -180 || longitude > 180) {
      return 'Longitude harus antara -180 dan 180.';
    }

    return null;
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );

    if (pickedTime == null || !mounted) return;

    final day = pickedDate.day.toString().padLeft(2, '0');
    final month = pickedDate.month.toString().padLeft(2, '0');
    final year = pickedDate.year.toString();
    final hour = pickedTime.hour.toString().padLeft(2, '0');
    final minute = pickedTime.minute.toString().padLeft(2, '0');

    setState(() {
      _dateTimeController.text = '$day/$month/$year, $hour:$minute';
    });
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
      prefixIcon: alignLabelWithHint
          ? Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Icon(icon),
            )
          : Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppTheme.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppTheme.accentRed,
          width: 2,
        ),
      ),
    );
  }

  void _save() {
    setState(() {
      _hasSubmitted = true;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final magnitude = double.parse(
      _magnitudeController.text.trim().replaceAll(',', '.'),
    );

    final depth = double.parse(
      _depthController.text.trim().replaceAll(',', '.'),
    );

    final latitudeText =
        _latitudeController.text.trim().replaceAll(',', '.');
    final longitudeText =
        _longitudeController.text.trim().replaceAll(',', '.');

    final double? latitude =
        latitudeText.isEmpty ? null : double.parse(latitudeText);

    final double? longitude =
        longitudeText.isEmpty ? null : double.parse(longitudeText);

    final provider = context.read<EarthquakeProvider>();

    if (_isEditMode) {
      final updated = EarthquakeModel(
        id: widget.earthquake!.id,
        location: _locationController.text.trim(),
        region: _regionController.text.trim(),
        magnitude: magnitude,
        depth: depth,
        dateTime: _dateTimeController.text.trim(),
        description: _descriptionController.text.trim(),
        impact: _impactController.text.trim(),
        source: _sourceController.text.trim(),
        latitude: latitude,
        longitude: longitude,
      );

      final isUpdated = provider.updateEarthquake(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUpdated
                ? 'Informasi gempa berhasil diperbarui (simulasi).'
                : 'Data gempa tidak ditemukan untuk diperbarui.',
          ),
        ),
      );
    } else {
      final created = EarthquakeModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        location: _locationController.text.trim(),
        region: _regionController.text.trim(),
        magnitude: magnitude,
        depth: depth,
        dateTime: _dateTimeController.text.trim(),
        description: _descriptionController.text.trim(),
        impact: _impactController.text.trim(),
        source: _sourceController.text.trim(),
        latitude: latitude,
        longitude: longitude,
      );

      provider.addEarthquake(created);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informasi gempa berhasil ditambahkan (simulasi).',
          ),
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: Text(
          _isEditMode
              ? 'Edit Informasi Gempa'
              : 'Tambah Informasi Gempa',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                autovalidateMode: _hasSubmitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Data Lokasi & Parameter Gempa',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _locationController,
                            textCapitalization:
                                TextCapitalization.words,
                            validator: (v) =>
                                _validateRequired(v, 'Lokasi gempa'),
                            decoration: _inputDecoration(
                              label: 'Lokasi Gempa',
                              hint:
                                  'Contoh: 2 km Barat Laut Kecamatan Tejakula',
                              icon: Icons.location_on_outlined,
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _regionController,
                            textCapitalization:
                                TextCapitalization.words,
                            validator: (v) =>
                                _validateRequired(v, 'Wilayah'),
                            decoration: _inputDecoration(
                              label: 'Wilayah',
                              hint:
                                  'Contoh: Kabupaten Buleleng, Bali',
                              icon: Icons.map_outlined,
                            ),
                          ),

                          const SizedBox(height: 14),

                          const Text(
                            'Koordinat Titik Gempa (Opsional)',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.darkGrey,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _latitudeController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                                  validator: _validateLatitude,
                                  decoration: _inputDecoration(
                                    label: 'Latitude',
                                    hint: '-8.1150',
                                    icon: Icons.south_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _longitudeController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                                  validator: _validateLongitude,
                                  decoration: _inputDecoration(
                                    label: 'Longitude',
                                    hint: '115.3200',
                                    icon: Icons.east_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Isi kedua koordinat agar titik gempa dapat '
                            'ditampilkan pada peta. Koordinat dapat '
                            'diperoleh dari Google Maps.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _magnitudeController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  validator: _validateMagnitude,
                                  decoration: _inputDecoration(
                                    label: 'Magnitudo',
                                    hint: '4.5',
                                    icon: Icons.speed_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _depthController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  validator: _validateDepth,
                                  decoration: _inputDecoration(
                                    label: 'Kedalaman (km)',
                                    hint: '10',
                                    icon: Icons
                                        .vertical_align_bottom_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _dateTimeController,
                            validator: (v) =>
                                _validateRequired(v, 'Tanggal dan waktu'),
                            decoration: _inputDecoration(
                              label: 'Tanggal dan Waktu',
                              hint: 'Pilih atau tulis tanggal dan waktu',
                              icon: Icons.calendar_today_outlined,
                              suffixIcon: IconButton(
                                tooltip: 'Pilih tanggal dan waktu',
                                icon: const Icon(
                                  Icons.access_time,
                                  color: AppTheme.accentRed,
                                ),
                                onPressed: _pickDateTime,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Keterangan Tambahan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _descriptionController,
                            minLines: 3,
                            maxLines: 5,
                            textCapitalization:
                                TextCapitalization.sentences,
                            validator: (v) =>
                                _validateRequired(v, 'Deskripsi'),
                            decoration: _inputDecoration(
                              label: 'Deskripsi',
                              hint:
                                  'Jelaskan informasi gempa (simulasi)',
                              icon: Icons.description_outlined,
                              alignLabelWithHint: true,
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _impactController,
                            minLines: 3,
                            maxLines: 5,
                            textCapitalization:
                                TextCapitalization.sentences,
                            validator: (v) =>
                                _validateRequired(v, 'Dampak'),
                            decoration: _inputDecoration(
                              label: 'Dampak',
                              hint:
                                  'Jelaskan dampak yang tercatat (simulasi)',
                              icon: Icons.warning_amber_outlined,
                              alignLabelWithHint: true,
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _sourceController,
                            textCapitalization:
                                TextCapitalization.words,
                            validator: (v) =>
                                _validateRequired(v, 'Sumber informasi'),
                            decoration: _inputDecoration(
                              label: 'Sumber Informasi',
                              hint: 'Contoh: Data Simulasi',
                              icon: Icons.source_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200),
          ),
        ),
        child: SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isEditMode
                          ? 'Simpan Perubahan'
                          : 'Simpan Data',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: AppTheme.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
