import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FormBukuPage extends StatefulWidget {
  const FormBukuPage({super.key});

  @override
  State<FormBukuPage> createState() => _FormBukuPageState();
}

class _FormBukuPageState extends State<FormBukuPage> {
  final TextEditingController judulController = TextEditingController();
  final TextEditingController penulisController = TextEditingController();

  String status = "Belum Dibaca";

  @override
  void dispose() {
    judulController.dispose();
    penulisController.dispose();
    super.dispose();
  }

  Future<void> simpanBuku() async {
    try {
      if (judulController.text.isEmpty || penulisController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lengkapi data terlebih dahulu")),
        );
        return;
      }

      await FirebaseFirestore.instance.collection("buku").add({
        "judul": judulController.text,
        "penulis": penulisController.text,
        "status": status,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data berhasil disimpan ke Firebase")),
      );

      judulController.clear();
      penulisController.clear();

      setState(() {
        status = "Belum Dibaca";
      });
    } catch (e) {
      print("ERROR FIREBASE: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Buku"),
        backgroundColor: Colors.pink.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: judulController,
              decoration: InputDecoration(
                labelText: "Judul Buku",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: penulisController,
              decoration: InputDecoration(
                labelText: "Penulis",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: status,
              decoration: InputDecoration(
                labelText: "Status",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
                setState(() {
                  status = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink.shade100,
                ),
                onPressed: simpanBuku,
                child: const Text(
                  "SIMPAN",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
