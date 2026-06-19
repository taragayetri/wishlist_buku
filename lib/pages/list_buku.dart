import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ListBukuPage extends StatefulWidget {
  const ListBukuPage({super.key});

  @override
  State<ListBukuPage> createState() => _ListBukuPageState();
}

class _ListBukuPageState extends State<ListBukuPage> {
  Future<void> hapusBuku(String id) async {
    await FirebaseFirestore.instance.collection("buku").doc(id).delete();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Buku berhasil dihapus")));
  }

  Future<void> editBuku(
    String id,
    String judulLama,
    String penulisLama,
    String statusLama,
  ) async {
    TextEditingController judulController = TextEditingController(
      text: judulLama,
    );

    TextEditingController penulisController = TextEditingController(
      text: penulisLama,
    );

    String status = statusLama;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text("Edit Buku"),

            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: judulController,
                    decoration: const InputDecoration(
                      labelText: "Judul Buku",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: penulisController,
                    decoration: const InputDecoration(
                      labelText: "Penulis",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  DropdownButtonFormField<String>(
                    value: status,

                    decoration: const InputDecoration(
                      labelText: "Status",
                      border: OutlineInputBorder(),
                    ),

                    items: const [
                      DropdownMenuItem(
                        value: "Sudah Dibaca",
                        child: Text("Sudah Dibaca"),
                      ),

                      DropdownMenuItem(
                        value: "Belum Dibaca",
                        child: Text("Belum Dibaca"),
                      ),
                    ],

                    onChanged: (value) {
                      setDialogState(() {
                        status = value!;
                      });
                    },
                  ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Batal"),
              ),

              TextButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection("buku")
                      .doc(id)
                      .update({
                        "judul": judulController.text,
                        "penulis": penulisController.text,
                        "status": status,
                      });

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Buku berhasil diperbarui")),
                  );
                },
                child: const Text("Simpan"),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Buku"),
        backgroundColor: Colors.pink.shade100,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("buku").snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi kesalahan"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.docs;

          if (data.isEmpty) {
            return const Center(child: Text("Belum ada buku"));
          }

          return ListView.builder(
            itemCount: data.length,

            itemBuilder: (context, index) {
              final buku = data[index].data() as Map<String, dynamic>;

              final id = data[index].id;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

                child: ListTile(
                  leading: const Icon(
                    Icons.menu_book,
                    color: Colors.pink,
                    size: 32,
                  ),

                  title: Text(
                    buku["judul"] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),

                      Text(buku["penulis"] ?? ""),

                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),

                        decoration: BoxDecoration(
                          color: buku["status"] == "Sudah Dibaca"
                              ? Colors.green.shade100
                              : Colors.orange.shade100,

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          buku["status"] ?? "",

                          style: TextStyle(
                            color: buku["status"] == "Sudah Dibaca"
                                ? Colors.green
                                : Colors.orange,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          editBuku(
                            id,
                            buku["judul"] ?? "",
                            buku["penulis"] ?? "",
                            buku["status"] ?? "Belum Dibaca",
                          );
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          hapusBuku(id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
