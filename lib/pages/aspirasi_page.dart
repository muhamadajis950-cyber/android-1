import 'package:flutter/material.dart';
import '../models/aspirasi.dart';
import '../db/sql_connection.dart';

class AspirasiPage extends StatefulWidget {
  const AspirasiPage({super.key});

  @override
  State<AspirasiPage> createState() => _AspirasiPageState();
}

class _AspirasiPageState extends State<AspirasiPage> {
  List<Aspirasi> aspirasiList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshAspirasi();
  }

  Future<void> refreshAspirasi() async {
    setState(() => isLoading = true);
    try {
      aspirasiList = await DatabaseHelper.instance.getAspirasi();
    } catch (e) {
      debugPrint("Error loading aspirasi: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _addOrUpdateAspirasi({Aspirasi? aspirasi}) async {
    final nameController = TextEditingController(
      text: aspirasi?.nama_mahasiswa ?? '',
    );
    final fakultasController = TextEditingController(
      text: aspirasi?.fakultas ?? '',
    );
    final jurusanController = TextEditingController(
      text: aspirasi?.jurusan ?? '',
    );
    final aspirasiContentController = TextEditingController(
      text: aspirasi?.aspirasi ?? '',
    );
    final statusController = TextEditingController(
      text: aspirasi?.status ?? '',
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                aspirasi == null ? 'Tambah Aspirasi' : 'Edit Aspirasi',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Mahasiswa',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: fakultasController,
                decoration: const InputDecoration(
                  labelText: 'Fakultas',
                  prefixIcon: Icon(Icons.school),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: jurusanController,
                decoration: const InputDecoration(
                  labelText: 'Jurusan',
                  prefixIcon: Icon(Icons.book),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: aspirasiContentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Aspirasi',
                  prefixIcon: Icon(Icons.chat_bubble),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: statusController,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.info),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () async {
                  final name = nameController.text;
                  final fakultas = fakultasController.text;
                  final jurusan = jurusanController.text;
                  final content = aspirasiContentController.text;
                  final status = statusController.text;

                  if (name.isNotEmpty && content.isNotEmpty) {
                    if (aspirasi == null) {
                      await DatabaseHelper.instance.insertAspirasi(
                        Aspirasi(
                          nama_mahasiswa: name,
                          fakultas: fakultas,
                          jurusan: jurusan,
                          aspirasi: content,
                          status: status,
                        ),
                      );
                    } else {
                      await DatabaseHelper.instance.updateAspirasi(
                        Aspirasi(
                          id: aspirasi.id,
                          nama_mahasiswa: name, 
                          fakultas: fakultas,
                          jurusan: jurusan,
                          aspirasi: content,
                          status: status,
                        ),
                      );
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      refreshAspirasi();
                    }
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
                child: Text(
                  aspirasi == null ? 'Simpan Aspirasi' : 'Update Aspirasi',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteAspirasi(int id) async {
    await DatabaseHelper.instance.deleteAspirasi(id);
    refreshAspirasi();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'proses':
        return Colors.orange;
      case 'batal':
      case 'ditolak':
        return Colors.red;
      case 'baru':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Aspirasi Mahasiswa",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : aspirasiList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: 0.8,
                    child: Image.asset('assets/icon.jpeg', height: 120),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Belum ada aspirasi",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: aspirasiList.length,
              itemBuilder: (context, index) {
                final item = aspirasiList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.deepPurple.shade100,
                              child: Text(
                                item.nama_mahasiswa.isNotEmpty
                                    ? item.nama_mahasiswa[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  color: Colors.deepPurple.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nama_mahasiswa,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    "${item.fakultas} • ${item.jurusan}",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(item.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.status,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          item.aspirasi,
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () =>
                                  _addOrUpdateAspirasi(aspirasi: item),
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text("Edit"),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.blue,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _deleteAspirasi(item.id!),
                              icon: const Icon(Icons.delete, size: 18),
                              label: const Text("Hapus"),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrUpdateAspirasi(),
        icon: const Icon(Icons.add),
        label: const Text("Tambah"),
      ),
    );
  }
}
