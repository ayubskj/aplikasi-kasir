import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const KantinFakdaPOSApp());
}

class KantinFakdaPOSApp extends StatelessWidget {
  const KantinFakdaPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Pintar Kantin Kontainer Fakda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0C0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37), // Emas Kantin Kontainer
          secondary: Color(0xFFE5C158),
          surface: Color(0xFF181613),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0C0A),
          foregroundColor: Color(0xFFF5F2EB),
          elevation: 0,
        ),
      ),
      home: const KasirKantinPage(),
    );
  }
}
class MenuItem {
  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final IconData ikon;
  final Color warnaAksen;
  final bool laris;
  final bool seringDibeli;
  final String? foto; // Isi URL https://... atau path assets/menu/...

  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.ikon,
    required this.warnaAksen,
    this.laris = false,
    this.seringDibeli = false,
    this.foto,
  });
}

class KasirKantinPage extends StatefulWidget {
  const KasirKantinPage({super.key});

  @override
  State<KasirKantinPage> createState() => _KasirKantinPageState();
}

class _KasirKantinPageState extends State<KasirKantinPage> {
  // 21 Daftar Menu Riil sesuai Web Kantin Kontainer FAKDA
  final List<MenuItem> _daftarMenu = const [
MenuItem(
  id: 'm1',
  nama: 'Tusuk Jajanan (Sosis/Bakso)',
  kategori: 'Makanan',
  harga: 1000,
  ikon: Icons.kebab_dining,
  warnaAksen: Color(0xFFE06D3B),
  laris: true,
  seringDibeli: true,
  foto: 'assets/menu/sosis.jpg', // atau URL gambar dari web
),
    MenuItem(
      id: 'c1',
      nama: 'Chiki (Taro/Cheetos/dll)',
      kategori: 'Cemilan',
      harga: 2000,
      ikon: Icons.bakery_dining,
      warnaAksen: Color(0xFF4CAF50),
      laris: true,
      seringDibeli: true,
    ),
    MenuItem(
      id: 'm2',
      nama: 'Roti Sari Roti',
      kategori: 'Makanan',
      harga: 5000,
      ikon: Icons.breakfast_dining,
      warnaAksen: Color(0xFFD4A359),
      laris: true,
      seringDibeli: true,
    ),
    MenuItem(
      id: 'c2',
      nama: 'Beng-Beng / Cokelat',
      kategori: 'Cemilan',
      harga: 2000,
      ikon: Icons.grid_view_rounded,
      warnaAksen: Color(0xFFC62828),
      laris: true,
    ),
    MenuItem(
      id: 'm3',
      nama: 'Pop Mie Cup',
      kategori: 'Makanan',
      harga: 5000,
      ikon: Icons.ramen_dining,
      warnaAksen: Color(0xFFEF6C00),
      laris: true,
    ),
    MenuItem(
      id: 'm4',
      nama: 'Mie Instan (Goreng/Kuah)',
      kategori: 'Makanan',
      harga: 3500,
      ikon: Icons.dinner_dining,
      warnaAksen: Color(0xFFF9A825),
    ),
    MenuItem(
      id: 'm5',
      nama: 'Gorengan (Tempe/Tahu/Bakwan)',
      kategori: 'Makanan',
      harga: 1000,
      ikon: Icons.local_fire_department,
      warnaAksen: Color(0xFFFF8F00),
      laris: true,
    ),
    MenuItem(
      id: 'c3',
      nama: 'Mochi / Kue Basah',
      kategori: 'Cemilan',
      harga: 2000,
      ikon: Icons.circle,
      warnaAksen: Color(0xFF7CB342),
    ),
    MenuItem(
      id: 'm6',
      nama: 'Piscok / Risoles',
      kategori: 'Makanan',
      harga: 2000,
      ikon: Icons.tapas,
      warnaAksen: Color(0xFF8D6E63),
    ),
    MenuItem(
      id: 'm7',
      nama: 'Tahu Walik / Cilok',
      kategori: 'Makanan',
      harga: 1000,
      ikon: Icons.rice_bowl,
      warnaAksen: Color(0xFFA1887F),
    ),
    MenuItem(
      id: 'c4',
      nama: 'Wafer Nabati / Tango',
      kategori: 'Cemilan',
      harga: 2000,
      ikon: Icons.view_stream,
      warnaAksen: Color(0xFFE53935),
    ),
    MenuItem(
      id: 'c5',
      nama: 'Kerupuk / Makaroni',
      kategori: 'Cemilan',
      harga: 1000,
      ikon: Icons.bubble_chart,
      warnaAksen: Color(0xFFFFB300),
    ),
    MenuItem(
      id: 'c6',
      nama: 'Oreo / Biskuit',
      kategori: 'Cemilan',
      harga: 2000,
      ikon: Icons.cookie,
      warnaAksen: Color(0xFF3949AB),
    ),
    MenuItem(
      id: 'c7',
      nama: 'Mie Lidi / Snack Pedas',
      kategori: 'Cemilan',
      harga: 1000,
      ikon: Icons.grass,
      warnaAksen: Color(0xFFD84315),
    ),
    MenuItem(
      id: 'c8',
      nama: 'Kacang / Pilus Garuda',
      kategori: 'Cemilan',
      harga: 1000,
      ikon: Icons.scatter_plot,
      warnaAksen: Color(0xFF6D4C41),
    ),
    MenuItem(
      id: 'd1',
      nama: 'Kopi Sachet (Kapal Api/Good Day)',
      kategori: 'Minuman',
      harga: 3000,
      ikon: Icons.coffee,
      warnaAksen: Color(0xFF795548),
      laris: true,
    ),
    MenuItem(
      id: 'd2',
      nama: 'Nutrisari / Marimas / Pop Ice',
      kategori: 'Minuman',
      harga: 2000,
      ikon: Icons.local_drink,
      warnaAksen: Color(0xFFFB8C00),
      laris: true,
    ),
    MenuItem(
      id: 'd3',
      nama: 'Susu Sachet (Frisian Flag/Milo)',
      kategori: 'Minuman',
      harga: 3000,
      ikon: Icons.emoji_food_beverage,
      warnaAksen: Color(0xFF29B6F6),
    ),
    MenuItem(
      id: 'd4',
      nama: 'Teh Gelas / Air Mineral',
      kategori: 'Minuman',
      harga: 1000,
      ikon: Icons.water_drop,
      warnaAksen: Color(0xFF26A69A),
    ),
    MenuItem(
      id: 'd5',
      nama: 'Energen / Sari Kacang Ijo',
      kategori: 'Minuman',
      harga: 3000,
      ikon: Icons.local_cafe,
      warnaAksen: Color(0xFF8BC34A),
    ),
    MenuItem(
      id: 'd6',
      nama: 'Chocolatos / Beng-Beng Drink',
      kategori: 'Minuman',
      harga: 3000,
      ikon: Icons.free_breakfast,
      warnaAksen: Color(0xFF5D4037),
    ),
  ];

  final Map<String, int> _keranjang = {};
  String _kategoriAktif = 'Semua';
  String _kataKunci = '';

  // =========================================================
  // VARIABEL UTAMA SESUAI DOKUMEN UTS (BAB II - POIN 2.2)
  // =========================================================
  bool statusMahasiswa = true; // status_mahasiswa (Boolean)
  int totalBelanja = 0; // total_belanja (Integer)
  String metodeBayar = 'QRIS'; // metode_bayar (String: "QRIS" / "CASH")
  double potonganDiskon = 0.0; // potongan_diskon (Float/Double)
  int totalAkhir = 0; // total_akhir (Integer)

  String _cabangLogikaAktif = 'Menunggu input transaksi';
  final TextEditingController _manualTotalController = TextEditingController();
  final TextEditingController _uangTunaiController = TextEditingController();

  @override
  void dispose() {
    _manualTotalController.dispose();
    _uangTunaiController.dispose();
    super.dispose();
  }

  // =========================================================
  // LOGIKA PERCABANGAN BERTINGKAT (BAB II - POIN 2.3 & 2.4)
  // =========================================================
  void _hitungLogikaDiskon() {
    if (statusMahasiswa == true && metodeBayar == 'QRIS') {
      if (totalBelanja > 20000) {
        potonganDiskon = totalBelanja * 0.10;
        _cabangLogikaAktif =
            'IF (Mahasiswa & QRIS) -> Nested IF (> Rp 20.000): Diskon 10%';
      } else {
        potonganDiskon = totalBelanja * 0.05;
        _cabangLogikaAktif =
            'IF (Mahasiswa & QRIS) -> Nested ELSE (<= Rp 20.000): Diskon 5%';
      }
    } else if (statusMahasiswa == true && metodeBayar == 'CASH') {
      if (totalBelanja > 15000) {
        potonganDiskon = 2000.0;
        _cabangLogikaAktif =
            'ELIF (Mahasiswa & CASH) -> (> Rp 15.000): Diskon Flat Rp 2.000';
      } else {
        potonganDiskon = 0.0;
        _cabangLogikaAktif =
            'ELIF (Mahasiswa & CASH) -> (<= Rp 15.000): Diskon Rp 0';
      }
    } else {
      potonganDiskon = 0.0;
      _cabangLogikaAktif =
          'ELSE (Pembeli Umum): Tidak mendapat potongan (Diskon 0%)';
    }

    totalAkhir = (totalBelanja - potonganDiskon).round();
    if (totalAkhir < 0) totalAkhir = 0;
  }

  int get _totalItemKeranjang {
    int total = 0;
    for (final qty in _keranjang.values) {
      total += qty;
    }
    return total;
  }

  void _sinkronkanDariKeranjang() {
    int jumlah = 0;
    for (final item in _daftarMenu) {
      final qty = _keranjang[item.id] ?? 0;
      jumlah += item.harga * qty;
    }
    setState(() {
      totalBelanja = jumlah;
      _manualTotalController.text = jumlah == 0 ? '' : jumlah.toString();
      _hitungLogikaDiskon();
    });
  }

  void _tambahItem(MenuItem item) {
    _keranjang[item.id] = (_keranjang[item.id] ?? 0) + 1;
    _sinkronkanDariKeranjang();
  }

  void _kurangiItem(MenuItem item) {
    final saatIni = _keranjang[item.id] ?? 0;
    if (saatIni <= 1) {
      _keranjang.remove(item.id);
    } else {
      _keranjang[item.id] = saatIni - 1;
    }
    _sinkronkanDariKeranjang();
  }

  String _formatRupiah(int angka) {
    final bool negatif = angka < 0;
    final String str = angka.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final int posisiDariKanan = str.length - i;
      buffer.write(str[i]);
      if (posisiDariKanan > 1 && posisiDariKanan % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${negatif ? '-Rp ' : 'Rp '}${buffer.toString()}';
  }

  void _bukaLaciKasir({
    bool? presetMahasiswa,
    int? presetNominal,
    String? presetMetode,
  }) {
    if (presetMahasiswa != null &&
        presetNominal != null &&
        presetMetode != null) {
      setState(() {
        _keranjang.clear();
        statusMahasiswa = presetMahasiswa;
        totalBelanja = presetNominal;
        metodeBayar = presetMetode;
        _manualTotalController.text = presetNominal.toString();
        _uangTunaiController.clear();
        _hitungLogikaDiskon();
      });
    } else {
      _hitungLogikaDiskon();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161411),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void updateKasir(VoidCallback fn) {
              setState(fn);
              setModalState(() {});
            }

            final int uangDiterima =
                int.tryParse(_uangTunaiController.text) ?? 0;
            final int kembalian = uangDiterima - totalAkhir;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kasir & Pembayaran',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF5F2EB),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            updateKasir(() {
                              _keranjang.clear();
                              totalBelanja = 0;
                              potonganDiskon = 0;
                              totalAkhir = 0;
                              _manualTotalController.clear();
                              _uangTunaiController.clear();
                              _cabangLogikaAktif = 'Kasir di-reset';
                            });
                          },
                          icon: const Icon(Icons.refresh,
                              size: 16, color: Colors.redAccent),
                          label: const Text('Reset',
                              style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Tombol Uji Cepat Skenario 1 & 2 UTS
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFD4AF37),
                              side: const BorderSide(color: Color(0xFFD4AF37)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () {
                              updateKasir(() {
                                _keranjang.clear();
                                statusMahasiswa = true;
                                totalBelanja = 30000;
                                metodeBayar = 'QRIS';
                                _manualTotalController.text = '30000';
                                _hitungLogikaDiskon();
                              });
                            },
                            child: const Text(
                              'Uji Skenario 1 UTS\n(Mhs • QRIS • 30rb)',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white70,
                              side: const BorderSide(color: Colors.white24),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () {
                              updateKasir(() {
                                _keranjang.clear();
                                statusMahasiswa = false;
                                totalBelanja = 45000;
                                metodeBayar = 'CASH';
                                _manualTotalController.text = '45000';
                                _hitungLogikaDiskon();
                              });
                            },
                            child: const Text(
                              'Uji Skenario 2 UTS\n(Umum • CASH • 45rb)',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Ringkasan Item Keranjang jika ada
                    if (_keranjang.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D0C0A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rincian Pesanan:',
                              style: TextStyle(
                                  color: Color(0xFFD4AF37),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            ..._keranjang.entries.map((entry) {
                              final item = _daftarMenu
                                  .firstWhere((m) => m.id == entry.key);
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${entry.value}x ${item.nama}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70),
                                      ),
                                    ),
                                    Text(
                                      _formatRupiah(item.harga * entry.value),
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Input 1: status_mahasiswa
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0C0A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: const Color(0xFFD4AF37),
                        title: const Text('Pembeli Mahasiswa UIN',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          'status_mahasiswa = $statusMahasiswa',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white54),
                        ),
                        value: statusMahasiswa,
                        onChanged: (val) {
                          updateKasir(() {
                            statusMahasiswa = val;
                            _hitungLogikaDiskon();
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Input 2: total_belanja
                    TextField(
                      controller: _manualTotalController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (val) {
                        updateKasir(() {
                          _keranjang.clear();
                          totalBelanja = int.tryParse(val) ?? 0;
                          _hitungLogikaDiskon();
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'total_belanja (Otomatis / Input Manual)',
                        prefixText: 'Rp ',
                        filled: true,
                        fillColor: const Color(0xFF0D0C0A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Input 3: metode_bayar
                    Row(
                      children: ['QRIS', 'CASH'].map((metode) {
                        final aktif = metodeBayar == metode;
                        return Expanded(
                          child: Padding(
                            padding:
                                EdgeInsets.only(right: metode == 'QRIS' ? 8 : 0),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: aktif
                                    ? const Color(0xFFD4AF37)
                                    : const Color(0xFF0D0C0A),
                                foregroundColor:
                                    aktif ? Colors.black : Colors.white70,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: aktif
                                        ? const Color(0xFFD4AF37)
                                        : Colors.white24,
                                  ),
                                ),
                              ),
                              onPressed: () {
                                updateKasir(() {
                                  metodeBayar = metode;
                                  _hitungLogikaDiskon();
                                });
                              },
                              icon: Icon(
                                metode == 'QRIS'
                                    ? Icons.qr_code_scanner
                                    : Icons.payments_outlined,
                                size: 18,
                              ),
                              label: Text(metode,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Monitor Logika Percabangan UTS (Transparan untuk Demo Dosen)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0C0A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(0.45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _cabangLogikaAktif,
                            style: const TextStyle(
                              color: Color(0xFFE5C158),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(color: Colors.white12, height: 14),
                          _barisRincian(
                              'total_belanja', _formatRupiah(totalBelanja)),
                          _barisRincian('potongan_diskon',
                              '- ${_formatRupiah(potonganDiskon.round())}'),
                          const SizedBox(height: 4),
                          _barisRincian(
                            'total_akhir',
                            _formatRupiah(totalAkhir),
                            highlight: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tampilan QRIS atau Hitung Kembalian CASH
                    if (metodeBayar == 'QRIS' && totalAkhir > 0)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F2EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.qr_code_2,
                                size: 64, color: Colors.black87),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'QRIS Kantin Kontainer FAKDA',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    'Scan & bayar tepat ${_formatRupiah(totalAkhir)}',
                                    style: const TextStyle(
                                        color: Colors.black54, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (metodeBayar == 'CASH' && totalAkhir > 0)
                      Column(
                        children: [
                          TextField(
                            controller: _uangTunaiController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            onChanged: (_) => setModalState(() {}),
                            decoration: InputDecoration(
                              labelText: 'Uang Tunai Diterima (Opsional)',
                              prefixText: 'Rp ',
                              filled: true,
                              fillColor: const Color(0xFF0D0C0A),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          if (uangDiterima > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: _barisRincian(
                                kembalian >= 0 ? 'Kembalian Tunai' : 'Kurang Bayar',
                                _formatRupiah(kembalian.abs()),
                                highlight: true,
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: totalBelanja <= 0
                            ? null
                            : () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFFD4AF37),
                                    content: Text(
                                      'Transaksi Sukses! Total Bayar: ${_formatRupiah(totalAkhir)} ($metodeBayar)',
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                                setState(() {
                                  _keranjang.clear();
                                  totalBelanja = 0;
                                  potonganDiskon = 0;
                                  totalAkhir = 0;
                                  _manualTotalController.clear();
                                  _uangTunaiController.clear();
                                });
                              },
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(
                          'SELESAIKAN TRANSAKSI (${_formatRupiah(totalAkhir)})',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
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

  Widget _barisRincian(String label, String nilai, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: highlight ? const Color(0xFFF5F2EB) : Colors.white70,
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              fontSize: highlight ? 14 : 12,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              color: highlight ? const Color(0xFFD4AF37) : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 15 : 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuSeringDibeli =
        _daftarMenu.where((m) => m.seringDibeli).toList();

    final menuTersaring = _daftarMenu.where((item) {
      final cocokKategori =
          _kategoriAktif == 'Semua' || item.kategori == _kategoriAktif;
      final cocokCari =
          item.nama.toLowerCase().contains(_kataKunci.toLowerCase());
      return cocokKategori && cocokCari;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.storefront,
                  color: Colors.black, size: 18),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kantin Kontainer FAKDA',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF5F2EB),
                    ),
                  ),
                  Text(
                    'Lap. Voli Depan FAKDA • UIN Salatiga',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9E988E)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFD4AF37),
                backgroundColor: const Color(0xFF181613),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                      color: const Color(0xFFD4AF37).withOpacity(0.4)),
                ),
              ),
              onPressed: () => _bukaLaciKasir(),
              icon: const Icon(Icons.calculate_outlined, size: 16),
              label: const Text('Input / UTS', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MENU KASIR',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Pilih yang kamu suka.',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF5F2EB),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Pencarian Menu
                      TextField(
                        onChanged: (val) => setState(() => _kataKunci = val),
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Cari menu (sosis, chiki, pop mie, kopi)...',
                          hintStyle: const TextStyle(
                              color: Color(0xFF9E988E), fontSize: 13),
                          prefixIcon: const Icon(Icons.search,
                              color: Color(0xFFD4AF37), size: 20),
                          filled: true,
                          fillColor: const Color(0xFF181613),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF2B2722)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF2B2722)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Filter Pill Kategori (Persis Web)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              ['Semua', 'Makanan', 'Minuman', 'Cemilan'].map((kat) {
                            final aktif = _kategoriAktif == kat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _kategoriAktif = kat),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: aktif
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF181613),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: aktif
                                          ? const Color(0xFFD4AF37)
                                          : const Color(0xFF2B2722),
                                    ),
                                  ),
                                  child: Text(
                                    kat,
                                    style: TextStyle(
                                      color: aktif
                                          ? Colors.black
                                          : const Color(0xFF9E988E),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Strip "Sering dibeli" (Quick-Tap Kasir)
                      const Row(
                        children: [
                          Icon(Icons.local_fire_department,
                              color: Color(0xFFD4AF37), size: 15),
                          SizedBox(width: 4),
                          Text(
                            'Sering dibeli (Tap cepat)',
                            style: TextStyle(
                              color: Color(0xFFF5F2EB),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 54,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: menuSeringDibeli.length,
                          itemBuilder: (context, index) {
                            final item = menuSeringDibeli[index];
                            final qty = _keranjang[item.id] ?? 0;
                            return GestureDetector(
                              onTap: () => _tambahItem(item),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF181613),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: qty > 0
                                        ? const Color(0xFFD4AF37)
                                        : const Color(0xFF2B2722),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(item.ikon,
                                        color: item.warnaAksen, size: 20),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.nama,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFF5F2EB),
                                          ),
                                        ),
                                        Text(
                                          _formatRupiah(item.harga),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFFD4AF37),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (qty > 0) ...[
                                      const SizedBox(width: 8),
                                      CircleAvatar(
                                        radius: 10,
                                        backgroundColor:
                                            const Color(0xFFD4AF37),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Semua Menu (${menuTersaring.length} item)',
                        style: const TextStyle(
                          color: Color(0xFF9E988E),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Grid Kartu Menu 2 Kolom (Mengadopsi Layout Kartu Web Kantin Kontainer)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = menuTersaring[index];
                      final qty = _keranjang[item.id] ?? 0;

                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF181613),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: qty > 0
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFF2B2722),
                            width: qty > 0 ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Area Visual & Badge Atas (Kategori + LARIS)
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(13)),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      item.warnaAksen.withOpacity(0.28),
                                      const Color(0xFF12100E),
                                    ],
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                      if (item.foto != null)
                                      Positioned.fill(
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.vertical(
                                              top: Radius.circular(13)),
                                          child: item.foto!.startsWith('http')
                                              ? Image.network(
                                                  item.foto!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Center(
                                                    child: Icon(item.ikon,
                                                        size: 46,
                                                        color: item.warnaAksen),
                                                  ),
                                                )
                                              : Image.asset(
                                                  item.foto!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Center(
                                                    child: Icon(item.ikon,
                                                        size: 46,
                                                        color: item.warnaAksen),
                                                  ),
                                                ),
                                        ),
                                      )
                                    else
                                      Center(
                                        child: Icon(
                                          item.ikon,
                                          size: 46,
                                          color: item.warnaAksen,
                                        ),
                                      ),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.75),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          item.kategori,
                                          style: const TextStyle(
                                            fontSize: 9,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (item.laris)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 7, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD4AF37),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'LARIS',
                                            style: TextStyle(
                                              fontSize: 9,
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                            // Info Nama, Harga & Tombol + Tambah
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nama,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFF5F2EB),
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatRupiah(item.harga),
                                        style: const TextStyle(
                                          color: Color(0xFFD4AF37),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (qty == 0)
                                        GestureDetector(
                                          onTap: () => _tambahItem(item),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 9, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFD4AF37),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              '+ Tambah',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        )
                                      else
                                        Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () => _kurangiItem(item),
                                              child: const Icon(
                                                Icons.remove_circle,
                                                color: Colors.redAccent,
                                                size: 20,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              child: Text(
                                                '$qty',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _tambahItem(item),
                                              child: const Icon(
                                                Icons.add_circle,
                                                color: Color(0xFFD4AF37),
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: menuTersaring.length,
                  ),
                ),
              ),
            ],
          ),

          // Floating Bottom Checkout Bar (Keranjang Kasir Melayang)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1F1C18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: const Color(0xFFD4AF37).withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _totalItemKeranjang > 0
                              ? '$_totalItemKeranjang item dipilih • ${statusMahasiswa ? "Mahasiswa" : "Umum"}'
                              : 'Keranjang kosong • Mode ${statusMahasiswa ? "Mahasiswa" : "Umum"}',
                          style: const TextStyle(
                              color: Color(0xFF9E988E), fontSize: 11),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total: ${_formatRupiah(totalBelanja)}',
                          style: const TextStyle(
                            color: Color(0xFFF5F2EB),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _bukaLaciKasir(),
                    icon: const Icon(Icons.point_of_sale, size: 18),
                    label: const Text(
                      'Proses Bayar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
