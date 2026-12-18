import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/evacuation_location_model.dart';
import '../providers/evacuation_provider.dart';

class AdminEvacuationFormScreen extends StatefulWidget {
  final EvacuationLocationModel? location;

  const AdminEvacuationFormScreen({
    super.key,
    this.location,
  });

  @override
  State<AdminEvacuationFormScreen> createState() =>
      _AdminEvacuationFormScreenState();
}

class _AdminEvacuationFormScreenState
    extends State<AdminEvacuationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _facilitiesController;
  late final TextEditingController _capacityController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;

  bool get _isEditing => widget.location != null;

  @override
  void initState() {
    super.initState();

    final location = widget.location;

    _nameController = TextEditingController(text: location?.name ?? '');
    _addressController = TextEditingController(text: location?.address ?? '');
    _descriptionController =
        TextEditingController(text: location?.description ?? '');
    _facilitiesController =
        TextEditingController(text: location?.facilities ?? '');
    _capacityController = TextEditingController(
      text: location?.capacity.toString() ?? '',
    );
    _latitudeController = TextEditingController(
      text: location?.latitude.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: location?.longitude.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _facilitiesController.dispose();
    _capacityController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }
    return null;
  }

  String? _capacityValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kapasitas wajib diisi';
    }

    final capacity = int.tryParse(value.trim());
    if (capacity == null || capacity <= 0) {
      return 'Masukkan kapasitas berupa angka lebih dari 0';
    }

    return null;
  }

  String? _latitudeValidator(String? value) {
    final latitude = double.tryParse(value?.trim() ?? '');

    if (latitude == null || latitude < -90 || latitude > 90) {
      return 'Latitude harus antara -90 sampai 90';
    }

    return null;
  }

  String? _longitudeValidator(String? value) {
    final longitude = double.tryParse(value?.trim() ?? '');

    if (longitude == null || longitude < -180 || longitude > 180) {
      return 'Longitude harus antara -180 sampai 180';
    }

    return null;
  }

  void _saveLocation() {
    if (!_formKey.currentState!.validate()) return;

    final existingLocation = widget.location;

    final location = EvacuationLocationModel(
      id: existingLocation?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      description: _descriptionController.text.trim(),
      facilities: _facilitiesController.text.trim(),
      capacity: int.parse(_capacityController.text.trim()),
      latitude: double.parse(_latitudeController.text.trim()),
      longitude: double.parse(_longitudeController.text.trim()),
    );

    final provider = context.read<EvacuationProvider>();

    if (_isEditing) {
      provider.updateLocation(location);
    } else {
      provider.addLocation(location);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Data lokasi berhasil diperbarui (simulasi).'
              : 'Lokasi berhasil ditambahkan (simulasi).',
        ),
      ),
    );

    Navigator.pop(context);
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ?? _requiredValidator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          alignLabelWithHint: maxLines > 1,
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
              color: AppTheme.primaryRed,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Lokasi Evakuasi' : 'Tambah Lokasi Evakuasi',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFFCDD2),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.primaryRed,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Gunakan data lokasi yang sudah diverifikasi oleh pihak berwenang. Data yang dimasukkan pada tahap ini hanya tersimpan dalam memori aplikasi.',
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppTheme.darkGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      label: 'Nama Lokasi Evakuasi',
                      controller: _nameController,
                      icon: Icons.location_city,
                      hint: 'Contoh: Nama tempat evakuasi',
                    ),
                    _buildTextField(
                      label: 'Alamat Lengkap',
                      controller: _addressController,
                      icon: Icons.location_on_outlined,
                      maxLines: 2,
                    ),
                    _buildTextField(
                      label: 'Deskripsi Lokasi',
                      controller: _descriptionController,
                      icon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    _buildTextField(
                      label: 'Fasilitas',
                      controller: _facilitiesController,
                      icon: Icons.medical_services_outlined,
                      hint: 'Contoh: Toilet, air bersih, P3K',
                      maxLines: 2,
                    ),
                    _buildTextField(
                      label: 'Kapasitas Pengungsi',
                      controller: _capacityController,
                      icon: Icons.groups_outlined,
                      hint: 'Masukkan jumlah orang',
                      keyboardType: TextInputType.number,
                      validator: _capacityValidator,
                    ),
                    const Divider(height: 28),
                    const Text(
                      'Koordinat Lokasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: 'Latitude',
                      controller: _latitudeController,
                      icon: Icons.map_outlined,
                      hint: 'Contoh: -8.123456',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      validator: _latitudeValidator,
                    ),
                    _buildTextField(
                      label: 'Longitude',
                      controller: _longitudeController,
                      icon: Icons.explore_outlined,
                      hint: 'Contoh: 115.123456',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      validator: _longitudeValidator,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _saveLocation,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(
                          _isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN LOKASI',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: AppTheme.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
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
