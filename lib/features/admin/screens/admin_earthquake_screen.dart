
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../earthquake/models/earthquake_model.dart';
import '../../earthquake/providers/earthquake_provider.dart';

class AdminEarthquakeScreen extends StatelessWidget {
  final bool showAppBar;

  const AdminEarthquakeScreen({
    super.key,
    this.showAppBar = true,
  });

  void _addEarthquake(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminEarthquakeFormScreen(),
      ),
    );
  }

  void _editEarthquake(
    BuildContext context,
    EarthquakeModel earthquake,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEarthquakeFormScreen(
          earthquake: earthquake,
        ),
      ),
    );
  }

  Future<void> _deleteEarthquake(
    BuildContext context,
    EarthquakeModel earthquake,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data Gempa'),
          content: Text(
            'Apakah Anda yakin ingin menghapus data gempa '
            'di ${earthquake.location}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    context.read<EarthquakeProvider>().deleteEarthquake(earthquake.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data gempa berhasil dihapus.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget _buildMetaChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppTheme.mediumGrey,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.darkGrey,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.public_off_outlined,
            size: 48,
            color: AppTheme.mediumGrey,
          ),
          SizedBox(height: 12),
          Text(
            'Belum Ada Data Gempa',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.navy,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tambahkan data gempa untuk ditampilkan '
            'pada daftar pengelolaan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.mediumGrey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarthquakeCard(
    BuildContext context,
    EarthquakeModel earthquake,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.waves_rounded,
                  color: AppTheme.primaryRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      earthquake.location,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      earthquake.region,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  earthquake.formattedMagnitude,
                  style: const TextStyle(
                    color: AppTheme.primaryRed,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetaChip(
                icon: Icons.calendar_today_outlined,
                label: earthquake.dateTime,
              ),
              _buildMetaChip(
                icon: Icons.layers_outlined,
                label: earthquake.formattedDepth,
              ),
              _buildMetaChip(
                icon: Icons.source_outlined,
                label: earthquake.source,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppTheme.borderGrey),
          Row(
            children: [
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => _editEarthquake(
                  context,
                  earthquake,
                ),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.navy,
                  side: const BorderSide(color: AppTheme.borderGrey),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _deleteEarthquake(
                  context,
                  earthquake,
                ),
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                  side: BorderSide(
                    color: AppTheme.primaryRed.withValues(alpha: 0.35),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: showAppBar
          ? AppBar(
              title: const Text('Kelola Data Gempa'),
              backgroundColor: AppTheme.white,
              foregroundColor: AppTheme.navy,
              elevation: 0,
              actions: [
                IconButton(
                  tooltip: 'Keluar',
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            )
          : null,
      body: Consumer<EarthquakeProvider>(
        builder: (context, provider, child) {
          final earthquakes = provider.earthquakes;

          return Column(
            children: [
              if (showAppBar)
                const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Data Gempa Bumi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${earthquakes.length} data tersimpan',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.mediumGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _addEarthquake(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        foregroundColor: AppTheme.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: earthquakes.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildEmptyState(),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          4,
                          16,
                          20,
                        ),
                        itemCount: earthquakes.length,
                        itemBuilder: (context, index) {
                          return _buildEarthquakeCard(
                            context,
                            earthquakes[index],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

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

  bool _isSaving = false;

  bool get _isEditing => widget.earthquake != null;

  @override
  void initState() {
    super.initState();

    final earthquake = widget.earthquake;

    _locationController = TextEditingController(
      text: earthquake?.location ?? '',
    );
    _regionController = TextEditingController(
      text: earthquake?.region ?? '',
    );
    _latitudeController = TextEditingController(
      text: earthquake?.latitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: earthquake?.longitude?.toString() ?? '',
    );
    _magnitudeController = TextEditingController(
      text: earthquake?.magnitude.toString() ?? '',
    );
    _depthController = TextEditingController(
      text: earthquake?.depth.toString() ?? '',
    );
    _dateTimeController = TextEditingController(
      text: earthquake?.dateTime ?? '',
    );
    _descriptionController = TextEditingController(
      text: earthquake?.description ?? '',
    );
    _impactController = TextEditingController(
      text: earthquake?.impact ?? '',
    );
    _sourceController = TextEditingController(
      text: earthquake?.source ?? '',
    );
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

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }
    return null;
  }

  String? _numberValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }

    if (double.tryParse(value.trim().replaceAll(',', '.')) == null) {
      return 'Masukkan angka yang valid';
    }

    return null;
  }

  String? _latitudeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final number = double.tryParse(value.trim().replaceAll(',', '.'));

    if (number == null || number < -90 || number > 90) {
      return 'Latitude harus antara -90 sampai 90';
    }

    return null;
  }

  String? _longitudeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final number = double.tryParse(value.trim().replaceAll(',', '.'));

    if (number == null || number < -180 || number > 180) {
      return 'Longitude harus antara -180 sampai 180';
    }

    return null;
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: AppTheme.mediumGrey,
        size: 20,
      ),
      filled: true,
      fillColor: AppTheme.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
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
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            validator: validator ?? _requiredValidator,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: _inputDecoration(
              hint: hint,
              icon: icon,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateTime() async {
    final now = DateTime.now();

    final initialDate = DateTime.tryParse(
          _dateTimeController.text,
        ) ??
        now;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (selectedTime == null || !mounted) return;

    final dateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    _dateTimeController.text =
        '${dateTime.day.toString().padLeft(2, '0')}-'
        '${dateTime.month.toString().padLeft(2, '0')}-'
        '${dateTime.year} '
        '${selectedTime.format(context)}';
  }

  double _parseNumber(String value) {
    return double.parse(value.trim().replaceAll(',', '.'));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final provider = context.read<EarthquakeProvider>();
      final oldEarthquake = widget.earthquake;

      final earthquake = EarthquakeModel(
        id: oldEarthquake?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        location: _locationController.text.trim(),
        region: _regionController.text.trim(),
        latitude: _latitudeController.text.trim().isEmpty
            ? null
            : _parseNumber(_latitudeController.text),
        longitude: _longitudeController.text.trim().isEmpty
            ? null
            : _parseNumber(_longitudeController.text),
        magnitude: _parseNumber(_magnitudeController.text),
        depth: _parseNumber(_depthController.text),
        dateTime: _dateTimeController.text.trim(),
        description: _descriptionController.text.trim(),
        impact: _impactController.text.trim(),
        source: _sourceController.text.trim(),
        tsunamiPotential: oldEarthquake?.tsunamiPotential,
        occurredAt: oldEarthquake?.occurredAt,
      );

      if (_isEditing) {
        provider.updateEarthquake(earthquake);
      } else {
        provider.addEarthquake(earthquake);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Data gempa berhasil diperbarui.'
                : 'Data gempa berhasil ditambahkan.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $error'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Data Gempa' : 'Tambah Data Gempa',
        ),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    color: AppTheme.white,
                    size: 30,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Lengkapi informasi gempa bumi dengan benar '
                      'agar informasi yang ditampilkan akurat.',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildField(
              label: 'Lokasi Gempa',
              controller: _locationController,
              hint: 'Contoh: Kabupaten Buleleng',
              icon: Icons.location_on_outlined,
            ),
            _buildField(
              label: 'Wilayah',
              controller: _regionController,
              hint: 'Contoh: Bali dan sekitarnya',
              icon: Icons.map_outlined,
            ),
            _buildField(
              label: 'Magnitudo',
              controller: _magnitudeController,
              hint: 'Contoh: 4.5',
              icon: Icons.show_chart_rounded,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _numberValidator,
            ),
            _buildField(
              label: 'Kedalaman (km)',
              controller: _depthController,
              hint: 'Contoh: 10',
              icon: Icons.layers_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _numberValidator,
            ),
            const Text(
              'Waktu Kejadian',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _dateTimeController,
              readOnly: true,
              validator: _requiredValidator,
              onTap: _selectDateTime,
              decoration: _inputDecoration(
                hint: 'Pilih tanggal dan waktu',
                icon: Icons.calendar_month_outlined,
              ).copyWith(
                suffixIcon: const Icon(
                  Icons.arrow_drop_down,
                  color: AppTheme.mediumGrey,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildField(
              label: 'Latitude (opsional)',
              controller: _latitudeController,
              hint: 'Contoh: -8.1234',
              icon: Icons.my_location_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: _latitudeValidator,
            ),
            _buildField(
              label: 'Longitude (opsional)',
              controller: _longitudeController,
              hint: 'Contoh: 115.1234',
              icon: Icons.explore_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: _longitudeValidator,
            ),
            _buildField(
              label: 'Deskripsi',
              controller: _descriptionController,
              hint: 'Masukkan deskripsi kejadian gempa',
              icon: Icons.description_outlined,
              maxLines: 3,
            ),
            _buildField(
              label: 'Dampak',
              controller: _impactController,
              hint: 'Masukkan informasi dampak gempa',
              icon: Icons.warning_amber_rounded,
              maxLines: 3,
            ),
            _buildField(
              label: 'Sumber Informasi',
              controller: _sourceController,
              hint: 'Contoh: BMKG atau Data Simulasi',
              icon: Icons.source_outlined,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : _isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Data Gempa',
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
