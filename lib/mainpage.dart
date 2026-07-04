import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  List transaksiList = [];
  bool isLoading = true;

  final TextEditingController keteranganController = TextEditingController();
  final TextEditingController nominalController = TextEditingController();
  final TextEditingController tanggalController = TextEditingController();
  String kategoriTerpilih = 'Pemasukan';

  @override
  void initState() {
    super.initState();
    ambilDataTransaksi();
  }

  Future<void> ambilDataTransaksi() async {
    final url = Uri.parse(
      'http://172.20.10.5/app_keuangan_api/catatan_keuangan.php',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          transaksiList = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Error mengambil data: $e");
    }
  }

  Future<void> tambahTransaksi() async {
    final url = Uri.parse(
      'http://172.20.10.5/app_keuangan_api/catatan_keuangan.php',
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nominal": int.tryParse(nominalController.text) ?? 0,
          "kategori": kategoriTerpilih,
          "keterangan": keteranganController.text,
          "tanggal": tanggalController.text,
        }),
      );

      if (response.statusCode == 200) {
        var hasil = jsonDecode(response.body);
        if (hasil['status'] == 'sukses') {
          keteranganController.clear();
          nominalController.clear();
          tanggalController.clear();
          ambilDataTransaksi();
          if (!mounted) return;
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil disimpan!')),
          );
        } else {
          debugPrint("Gagal dari PHP: ${hasil['message']}");
        }
      }
    } catch (e) {
      debugPrint("Error saat kirim data: $e");
    }
  }

  void tampilkanDialogTambah() {
    tanggalController.text = DateTime.now().toString().substring(0, 10);
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Transaksi Baru'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Dropdown Kategori
                    DropdownButtonFormField<String>(
                      value: kategoriTerpilih,
                      items: const [
                        DropdownMenuItem(
                          value: 'Pemasukan',
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: 'Pengeluaran',
                          child: Text('Pengeluaran'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          kategoriTerpilih = value!;
                        });
                      },
                      decoration: const InputDecoration(labelText: 'Kategori'),
                    ),
                    const SizedBox(height: 10),
                    // Input Keterangan
                    TextField(
                      controller: keteranganController,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan/Catatan',
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Input Nominal Angka
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal (Rp)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Input Tanggal
                    TextField(
                      controller: tanggalController,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal (Tahun-Bulan-Tanggal)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (keteranganController.text.isNotEmpty &&
                        nominalController.text.isNotEmpty) {
                      tambahTransaksi(); // Panggil fungsi CREATE
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua kolom wajib diisi!'),
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  int hitungTotalKas() {
    int total = 0;
    for (var item in transaksiList) {
      int jumlah = int.tryParse(item['jumlah'].toString()) ?? 0;
      if (item['kategori'] == 'Pemasukan') {
        total += jumlah;
      } else {
        total -= jumlah;
      }
    }
    return total;
  }

  String formatRupiah(int angka) {
    String angkaStr = angka.toString();
    String hasil = '';
    int counter = 0;

    for (int i = angkaStr.length - 1; i >= 0; i--) {
      hasil = angkaStr[i] + hasil;
      counter++;
      if (counter == 3 && i != 0) {
        hasil = '.' + hasil;
        counter = 0;
      }
    }
    return 'Rp $hasil';
  }

  Future<void> hapusTransaksi(int id) async {
    final url = Uri.parse(
      'http://172.20.10.5/app_keuangan_api/catatan_keuangan.php?id=$id',
    );
    final response = await http.delete(url);

    if (response.statusCode == 200) {
      ambilDataTransaksi();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text(
          'Keuangan Kost Digital',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatRupiah(
                          hitungTotalKas(),
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Divider(color: Colors.white30),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status Kamar Terisi: 8/10',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Icon(Icons.house, color: Colors.white70),
                        ],
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat Transaksi Terakhir',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Icon(Icons.history, color: Colors.grey),
                    ],
                  ),
                ),

                Expanded(
                  child: transaksiList.isEmpty
                      ? const Center(
                          child: Text("Belum ada data transaksi kost."),
                        )
                      : ListView.builder(
                          itemCount: transaksiList.length,
                          itemBuilder: (context, index) {
                            var item = transaksiList[index];
                            bool isPemasukan = item['kategori'] == 'Pemasukan';

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isPemasukan
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.red.withOpacity(0.1),
                                  child: Icon(
                                    isPemasukan
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    color: isPemasukan
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                title: Text(
                                  item['keterangan'] ?? '-',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(item['tanggal'] ?? '-'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "${isPemasukan ? '+' : '-'} Rp ${item['jumlah']}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isPemasukan
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        int idData = int.parse(
                                          item['id'].toString(),
                                        );
                                        hapusTransaksi(idData);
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

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          tampilkanDialogTambah();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
