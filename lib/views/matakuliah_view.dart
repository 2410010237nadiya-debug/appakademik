import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../controllers/matakuliah_controller.dart';
import '../models/mata_kuliah.dart';

class MatakuliahView extends StatefulWidget {
  @override
  _MataKuliahListState createState() => _MataKuliahListState();
}

class _MataKuliahListState extends State<MatakuliahView> {
  late Future<List<MataKuliah>> futureMataKuliah;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = ApiService().fetchMataKuliah();
  }

  Future<void> generatePdf(List<MataKuliah> data) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('Laporan Mata Kuliah', style: pw.TextStyle(fontSize: 24)),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Kode', 'Mata Kuliah', 'SKS', 'Semester'],
            data: data
                .map((m) => [m.kode, m.matakuliah, '${m.sks}', '${m.semester}'])
                .toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _showForm(BuildContext context, {MataKuliah? mataKuliah}) {
    final kodeController = TextEditingController(text: mataKuliah?.kode);
    final matakuliahController =
        TextEditingController(text: mataKuliah?.matakuliah);
    final sksController =
        TextEditingController(text: mataKuliah?.sks.toString());
    final semesterController =
        TextEditingController(text: mataKuliah?.semester.toString());

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
              mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: InputDecoration(labelText: 'Kode'),
                ),
                TextField(
                  controller: matakuliahController,
                  decoration: InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                TextField(
                  controller: sksController,
                  decoration: InputDecoration(labelText: 'SKS'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: semesterController,
                  decoration: InputDecoration(labelText: 'Semester'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final data = MataKuliah(
                  id: mataKuliah?.id ?? 0,
                  kode: kodeController.text,
                  matakuliah: matakuliahController.text,
                  sks: int.tryParse(sksController.text) ?? 0,
                  semester: int.tryParse(semesterController.text) ?? 0,
                );

                if (mataKuliah == null) {
                  await ApiService().createMataKuliah(data);
                } else {
                  await ApiService().updateMataKuliah(mataKuliah.id, data);
                }

                if (context.mounted) Navigator.of(context).pop();
                _refresh();
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      futureMataKuliah = ApiService().fetchMataKuliah();
    });
  }

  Future<void> _deleteMataKuliah(int id) async {
    await ApiService().deleteMataKuliah(id);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mata Kuliah'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () async {
              await generatePdf(await futureMataKuliah);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: futureMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Data Mata Kuliah Kosong'));
          }

          final mataKuliahs = snapshot.data!;
          return ListView.builder(
            itemCount: mataKuliahs.length,
            itemBuilder: (context, index) {
              final item = mataKuliahs[index];
              return ListTile(
                title: Text(item.matakuliah),
                subtitle: Text('Kode: ${item.kode}, SKS: ${item.sks}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () => _showForm(context, mataKuliah: item),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _deleteMataKuliah(item.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}