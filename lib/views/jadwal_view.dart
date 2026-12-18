import 'package:flutter/material.dart';
import '../models/jadwal.dart';
import '../controllers/jadwal_controller.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final JadwalService _service = JadwalService();
  List<Jadwal> _jadwalList = [];
  bool _loading = true;
  String? _errorList;

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  Future<void> _fetchJadwal() async {
    try {
      final data = await _service.getJadwal();
      if (!mounted) return;
      setState(() {
        _jadwalList = data;
        _loading = false;
        _errorList = null;
      });
    } catch (e) {
      debugPrint('ERROR AMBIL JADWAL: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorList = 'Gagal ambil data: $e';
      });
    }
  }

  void _showForm(BuildContext context, {Jadwal? jadwal}) {
    final isEdit = jadwal != null;

    final namaController =
        TextEditingController(text: isEdit ? jadwal.namaMatakuliah : '');
    final tanggalController =
        TextEditingController(text: isEdit ? jadwal.tanggal : '');
    final jamController =
        TextEditingController(text: isEdit ? jadwal.jam : '');
    final ruanganController =
        TextEditingController(text: isEdit ? jadwal.ruangan : '');

    String? errorText;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration:
                          const InputDecoration(labelText: 'Nama Mata Kuliah'),
                    ),
                    TextField(
                      controller: tanggalController,
                      decoration: const InputDecoration(
                          labelText: 'Tanggal (YYYY-MM-DD)'),
                    ),
                    TextField(
                      controller: jamController,
                      decoration: const InputDecoration(labelText: 'Jam'),
                    ),
                    TextField(
                      controller: ruanganController,
                      decoration: const InputDecoration(labelText: 'Ruangan'),
                    ),
                    if (errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          errorText!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final newJadwal = Jadwal(
                                id: isEdit ? jadwal.id : null,
                                namaMatakuliah: namaController.text.trim(),
                                tanggal: tanggalController.text.trim(),
                                jam: jamController.text.trim(),
                                ruangan: ruanganController.text.trim(),
                              );

                              setSheetState(() {
                                saving = true;
                                errorText = null;
                              });

                              try {
                                if (isEdit) {
                                  await _service.updateJadwal(
                                      jadwal.id!, newJadwal);
                                } else {
                                  await _service.createJadwal(newJadwal);
                                }
                                await _fetchJadwal();
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              } catch (e) {
                                debugPrint('ERROR SIMPAN JADWAL: $e');
                                setSheetState(() {
                                  saving = false;
                                  errorText = 'Gagal simpan: $e';
                                });
                              }
                            },
                      child: Text(saving
                          ? 'Menyimpan...'
                          : (isEdit ? 'Update' : 'Simpan')),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteJadwal(int id) async {
    try {
      await _service.deleteJadwal(id);
      await _fetchJadwal();
    } catch (e) {
      debugPrint('ERROR HAPUS JADWAL: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal hapus: $e')),
      );
    }
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorList != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorList!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _fetchJadwal();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_jadwalList.isEmpty) {
      return const Center(child: Text('Data jadwal kosong'));
    }
    return ListView.builder(
      itemCount: _jadwalList.length,
      itemBuilder: (context, index) {
        final jadwal = _jadwalList[index];
        return ListTile(
          title: Text(jadwal.namaMatakuliah),
          subtitle:
              Text('${jadwal.tanggal} - ${jadwal.jam} (${jadwal.ruangan})'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showForm(context, jadwal: jadwal),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _deleteJadwal(jadwal.id!),
              ),
            ],
          ),
          onTap: () => _showForm(context, jadwal: jadwal),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showForm(context),
      ),
    );
  }
}