import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];

  bool isLoading = true;
  bool isEdit = false;
  int? selectedId;

  @override
  void initState() {
    super.initState();
    getData();
  }

  // GET Data
  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiServices.getMahasiswa();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    setState(() {
      isLoading = false;
    });
  }

  // Tambah Data
  Future<void> tambahData() async {
    //validasi, agar data kosong tidak terkirim
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return; // hentikan proses input
    }

    // MODE EDIT
    if (isEdit) {
      bool success = await ApiServices.updateMahasiswa(
        id: selectedId!,
        nim: nimController.text,
        nama: namaController.text,
      );

      if (success) {
        setState(() {
          isEdit = false;
          selectedId = null;
        });

        nimController.clear();
        namaController.clear();

        getData();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Data berhasil diupdate')));
      }
      return; // hentikan proses input
    }

    bool success = await ApiServices.tambahMahasiswa(
      nim: nimController.text,
      nama: namaController.text,
    );

    //jika success
    if (success) {
      nimController.clear(); // kosongkan form nim
      namaController.clear(); // kosongkan form nama

      getData(); //reload ambil data agar data yang kita input muncul
      // pesan
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
    }
  }

  Future<void> hapusData(int id) async {
    bool success = await ApiServices.deleteMahasiswa(id);

    if (success) {
      getData();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data berhasil dihapus')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal menghapus data')));
    }
  }

  void konfirmasiHapus(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Yakin ingin menghapus data?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // tutup dialog
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // tutup dialog
                hapusData(id); // panggil fungsi hapus data
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void editData(Mahasiswa data) {
    setState(() {
      isEdit = true;
      selectedId = data.id;
    });

    nimController.text = data.nim;
    namaController.text = data.nama;
  }

  // ini untuk tampilan/design
  // sebenarnya untuk awwal yang dikerjakan adalah design, tapi biar gak membingungkan jadi dimulai dari models.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("REST API FLUTTER")),

      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // text input nim
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              // text input nama
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // ini button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: tambahData,
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ),

              const SizedBox(height: 20),
              //list
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];

                          // tampilan card
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')),
                              title: Text(data.nama),
                              subtitle: Text(data.nim),

                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {
                                      editData(data);
                                    },
                                  ),

                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () {
                                      konfirmasiHapus(data.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
