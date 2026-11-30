// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  static const List<({String value, String label})> _categories = [
    (value: 'full-time', label: 'Full-Time'),
    (value: 'part-time', label: 'Part-Time'),
    (value: 'internship', label: 'Internship'),
    (value: 'research', label: 'Research'),
    (value: 'volunteer', label: 'Volunteer'),
    (value: 'freelance', label: 'Freelance'),
  ];

  String _title = '';
  String _organization = '';
  String _category = _categories.first.value;
  DateTime? _startDate;
  DateTime? _endDate;
  String _description = '';
  String _thumbnail = '';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _startDateController.clear();
    _endDateController.clear();
    setState(() {
      _title = '';
      _organization = '';
      _category = _categories.first.value;
      _startDate = null;
      _endDate = null;
      _description = '';
      _thumbnail = '';
    });
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _startDateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
        _endDateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      organization: _organization.trim(),
      startedAtString: _startDate != null ? _formatDate(_startDate!) : '',
      endedAtString: _endDate != null ? _formatDate(_endDate!) : '',
      thumbnail: _thumbnail.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createExperience(
        newExperience,
        token: token,
      );
      if (!mounted) return;

      final categoryLabel = created.categoryDisplay.isNotEmpty
          ? created.categoryDisplay
          : created.category;
      final endDateText = created.endedAtString.isNotEmpty
          ? created.endedAtString
          : 'Sekarang';

      final goToList = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Pengalaman berhasil tersimpan'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Judul: ${created.title}'),
                  if (created.organization.isNotEmpty)
                    Text('Organisasi: ${created.organization}'),
                  Text('Kategori: $categoryLabel'),
                  if (created.startedAtString.isNotEmpty)
                    Text('Tanggal Mulai: ${created.startedAtString}'),
                  Text('Tanggal Selesai: $endDateText'),
                  Text('Deskripsi: ${created.description}'),
                  if (created.thumbnail.isNotEmpty)
                    Text('Thumbnail: ${created.thumbnail}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('OK'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Lihat Daftar'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      if (goToList == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
        );
      } else {
        _resetForm();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Sesi berakhir (401). Silakan login kembali.'),
            ),
          );
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Akses ditolak (403): hanya pemilik/editor yang diizinkan.',
              ),
            ),
          );
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menyimpan pengalaman (HTTP ${e.statusCode}).',
              ),
            ),
          );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat terhubung ke server. Coba lagi.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Form Tambah Pengalaman',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Input Judul / Peran Pengalaman
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: 'Contoh: Software Engineering Intern',
                    labelText: 'Judul Pengalaman',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _title = value ?? '';
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul pengalaman tidak boleh kosong!';
                    }
                    if (value.trim().length > 255) {
                      return 'Judul pengalaman maksimal 255 karakter!';
                    }
                    return null;
                  },
                ),
              ),

              // Input Organisasi / Perusahaan (opsional pada model Django)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: 'Contoh: Fasilkom UI',
                    labelText: 'Organisasi / Perusahaan (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _organization = value ?? '';
                    });
                  },
                  validator: (String? value) {
                    if (value != null && value.trim().length > 255) {
                      return 'Nama organisasi maksimal 255 karakter!';
                    }
                    return null;
                  },
                ),
              ),

              // Input Kategori Pengalaman (sinkron dengan EXPERIENCE_CHOICES Django)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  initialValue: _categories.first.value,
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat.value,
                          child: Text(cat.label),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _category = newValue;
                      });
                    }
                  },
                ),
              ),

              // Input Tanggal Mulai menggunakan showDatePicker
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _startDateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'Pilih tanggal mulai',
                    labelText: 'Tanggal Mulai',
                    suffixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onTap: () => _selectStartDate(context),
                  validator: (String? value) {
                    if (_startDate == null ||
                        value == null ||
                        value.trim().isEmpty) {
                      return 'Tanggal mulai tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),

              // Input Tanggal Selesai (opsional) menggunakan showDatePicker
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _endDateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'Kosongkan jika masih berlangsung',
                    labelText: 'Tanggal Selesai (Opsional)',
                    suffixIcon: _endDate != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Hapus tanggal selesai',
                            onPressed: () {
                              setState(() {
                                _endDate = null;
                                _endDateController.clear();
                              });
                            },
                          )
                        : const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onTap: () => _selectEndDate(context),
                  validator: (String? value) {
                    if (_startDate != null &&
                        _endDate != null &&
                        _endDate!.isBefore(_startDate!)) {
                      return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
                    }
                    return null;
                  },
                ),
              ),

              // Input Deskripsi Pengalaman
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Ceritakan peran dan pencapaian Anda',
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value ?? '';
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Deskripsi pengalaman tidak boleh kosong!';
                    }
                    if (value.trim().length < 10) {
                      return 'Deskripsi minimal 10 karakter!';
                    }
                    return null;
                  },
                ),
              ),

              // Input URL Thumbnail (opsional)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: 'https://example.com/thumbnail.png',
                    labelText: 'URL Thumbnail (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _thumbnail = value ?? '';
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    final uri = Uri.tryParse(value.trim());
                    if (uri == null ||
                        (uri.scheme != 'http' && uri.scheme != 'https') ||
                        uri.host.isEmpty) {
                      return 'Masukkan URL yang valid (diawali http:// atau https://)!';
                    }
                    return null;
                  },
                ),
              ),

              // Tombol Simpan
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        theme.colorScheme.primary,
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
