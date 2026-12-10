import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KantinFakdaPOSApp());
}

class KantinFakdaPOSApp extends StatelessWidget {
  const KantinFakdaPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Kantin Kontainer FAKDA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0C0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFE5C158),
          surface: Color(0xFF181613),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0C0A),
          foregroundColor: Color(0xFFF5F2EB),
          elevation: 0,
        ),
      ),
      home: const MainPosScreen(),
    );
  }
}

// ============================================================================
// MODEL DATA (MENU, TRANSAKSI, PROFIL TOKO)
// ============================================================================

class MenuItem {
  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final bool laris;
  final String? imagePath; // Path file permanen hasil pilih dari Galeri HP

  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    this.laris = false,
    this.imagePath,
  });

  MenuItem copyWith({
    String? id,
    String? nama,
    String? kategori,
    int? harga,
    bool? laris,
    String? imagePath,
    bool clearImage = false,
  }) {
    return MenuItem(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      laris: laris ?? this.laris,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'laris': laris,
        'imagePath': imagePath,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        nama: json['nama'] as String,
        kategori: json['kategori'] as String,
        harga: (json['harga'] as num).toInt(),
        laris: json['laris'] as bool? ?? false,
        imagePath: json['imagePath'] as String?,
      );
}

class ItemTransaksi {
  final String nama;
  final int harga;
  final int qty;

  const ItemTransaksi({
    required this.nama,
    required this.harga,
    required this.qty,
  });

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'harga': harga,
        'qty': qty,
      };

  factory ItemTransaksi.fromJson(Map<String, dynamic> json) => ItemTransaksi(
        nama: json['nama'] as String,
        harga: (json['harga'] as num).toInt(),
        qty: (json['qty'] as num).toInt(),
      );
}

class TransaksiRecord {
  final String id;
  final DateTime waktu;
  final bool statusMahasiswa;
  final String nimMahasiswa;
  final String metodeBayar;
  final int totalBelanja;
  final double potonganDiskon;
  final int totalAkhir;
  final String cabangLogika;
  final List<ItemTransaksi> items;

  const TransaksiRecord({
    required this.id,
    required this.waktu,
    required this.statusMahasiswa,
    required this.nimMahasiswa,
    required this.metodeBayar,
    required this.totalBelanja,
    required this.potonganDiskon,
    required this.totalAkhir,
    required this.cabangLogika,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'waktu': waktu.toIso8601String(),
        'statusMahasiswa': statusMahasiswa,
        'nimMahasiswa': nimMahasiswa,
        'metodeBayar': metodeBayar,
        'totalBelanja': totalBelanja,
        'potonganDiskon': potonganDiskon,
        'totalAkhir': totalAkhir,
        'cabangLogika': cabangLogika,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory TransaksiRecord.fromJson(Map<String, dynamic> json) =>
      TransaksiRecord(
        id: json['id'] as String,
        waktu: DateTime.parse(json['waktu'] as String),
        statusMahasiswa: json['statusMahasiswa'] as bool,
        nimMahasiswa: json['nimMahasiswa'] as String? ?? '',
        metodeBayar: json['metodeBayar'] as String,
        totalBelanja: (json['totalBelanja'] as num).toInt(),
        potonganDiskon: (json['potonganDiskon'] as num).toDouble(),
        totalAkhir: (json['totalAkhir'] as num).toInt(),
        cabangLogika: json['cabangLogika'] as String? ?? '',
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => ItemTransaksi.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ProfilToko {
  final String namaKantin;
  final String alamat;
  final String lokasiKampus;
  final String slogan;
  final String namaPemilik;

  const ProfilToko({
    required this.namaKantin,
    required this.alamat,
    required this.lokasiKampus,
    required this.slogan,
    required this.namaPemilik,
  });

  factory ProfilToko.defaultProfil() => const ProfilToko(
        namaKantin: 'Kantin Kontainer FAKDA',
        alamat: 'Jl. Lingkar Salatiga Km. 2, Pulutan, Kec. Sidorejo, Kota Salatiga',
        lokasiKampus: 'Dekat Lapangan Voli • Depan FAKDA UIN Salatiga',
        slogan: 'Teman makan santai, pilihan menu beragam.',
        namaPemilik: 'Muhamad Sholahuddin Al Ayubi (7310260035)',
      );

  Map<String, dynamic> toJson() => {
        'namaKantin': namaKantin,
        'alamat': alamat,
        'lokasiKampus': lokasiKampus,
        'slogan': slogan,
        'namaPemilik': namaPemilik,
      };

  factory ProfilToko.fromJson(Map<String, dynamic> json) => ProfilToko(
        namaKantin: json['namaKantin'] as String? ?? 'Kantin Kontainer FAKDA',
        alamat: json['alamat'] as String? ?? '',
        lokasiKampus: json['lokasiKampus'] as String? ?? '',
        slogan: json['slogan'] as String? ?? '',
        namaPemilik: json['namaPemilik'] as String? ?? '',
      );
}

// ============================================================================
// HELPER FORMAT RUPIAH, TANGGAL & TAMPILAN FOTO MENU
// ============================================================================

String formatRupiah(int angka) {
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

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatTanggal(DateTime dt) {
  return '${dt.day.toString().padLeft(2, '0')} ${_namaBulan[dt.month - 1]} ${dt.year}';
}

String formatBulanTahun(DateTime dt) {
  return '${_namaBulan[dt.month - 1]} ${dt.year}';
}

String formatJam(DateTime dt) {
  return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

IconData ikonKategori(String kategori) {
  switch (kategori) {
    case 'Makanan':
      return Icons.lunch_dining;
    case 'Minuman':
      return Icons.local_cafe;
    default:
      return Icons.cookie;
  }
}

Color warnaKategori(String kategori) {
  switch (kategori) {
    case 'Makanan':
      return const Color(0xFFE06D3B);
    case 'Minuman':
      return const Color(0xFF29B6F6);
    default:
      return const Color(0xFFD4AF37);
  }
}

Widget bangunFotoMenu(MenuItem item, {double iconSize = 40}) {
  final path = item.imagePath;
  if (path != null && path.isNotEmpty) {
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallbackIkonMenu(item, iconSize),
      );
    }
  }
  return _fallbackIkonMenu(item, iconSize);
}

Widget _fallbackIkonMenu(MenuItem item, double iconSize) {
  final warna = warnaKategori(item.kategori);
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          warna.withOpacity(0.28),
          const Color(0xFF12100E),
        ],
      ),
    ),
    child: Center(
      child: Icon(
        ikonKategori(item.kategori),
        size: iconSize,
        color: warna,
      ),
    ),
  );
}

// ============================================================================
// HALAMAN UTAMA DENGAN 6 NAVBAR MENU BAWAH
// ============================================================================

class MainPosScreen extends StatefulWidget {
  const MainPosScreen({super.key});

  @override
  State<MainPosScreen> createState() => _MainPosScreenState();
}

class _MainPosScreenState extends State<MainPosScreen> {
  static const String _keyMenu = 'kantin_fakda_menus_v1';
  static const String _keyTransaksi = 'kantin_fakda_transaksi_v1';
  static const String _keyProfil = 'kantin_fakda_profil_v1';

  int _tabIndex = 0;
  bool _sedangMemuat = true;

  ProfilToko _profil = ProfilToko.defaultProfil();
  List<MenuItem> _daftarMenu = [];
  List<TransaksiRecord> _riwayatTransaksi = [];

  // State Keranjang Aktif
  final Map<String, int> _keranjang = {};
  final TextEditingController _manualNominalController = TextEditingController();
  final TextEditingController _nimController =
      TextEditingController(text: '7310260035');
  final TextEditingController _uangTunaiController = TextEditingController();

  bool _modeMahasiswa = true;
  String _metodeBayar = 'QRIS';

  @override
  void initState() {
    super.initState();
    _muatSemuaData();
  }

  @override
  void dispose() {
    _manualNominalController.dispose();
    _nimController.dispose();
    _uangTunaiController.dispose();
    super.dispose();
  }

  List<MenuItem> _menuDefaultAwal() => const [
        MenuItem(
          id: 'm1',
          nama: 'Tusuk Jajanan (Sosis/Bakso)',
          kategori: 'Makanan',
          harga: 1000,
          laris: true,
        ),
        MenuItem(
          id: 'c1',
          nama: 'Chiki (Taro/Cheetos/dll)',
          kategori: 'Cemilan',
          harga: 2000,
          laris: true,
        ),
        MenuItem(
          id: 'm2',
          nama: 'Roti Sari Roti',
          kategori: 'Makanan',
          harga: 5000,
          laris: true,
        ),
        MenuItem(
          id: 'c2',
          nama: 'Beng-Beng / Cokelat',
          kategori: 'Cemilan',
          harga: 2000,
          laris: true,
        ),
        MenuItem(
          id: 'm3',
          nama: 'Pop Mie Cup',
          kategori: 'Makanan',
          harga: 5000,
          laris: true,
        ),
        MenuItem(
          id: 'm4',
          nama: 'Mie Instan (Goreng/Kuah)',
          kategori: 'Makanan',
          harga: 3500,
        ),
        MenuItem(
          id: 'm5',
          nama: 'Gorengan (Tempe/Tahu/Bakwan)',
          kategori: 'Makanan',
          harga: 1000,
          laris: true,
        ),
        MenuItem(
          id: 'd1',
          nama: 'Kopi Sachet (Kapal Api/Good Day)',
          kategori: 'Minuman',
          harga: 3000,
          laris: true,
        ),
        MenuItem(
          id: 'd2',
          nama: 'Nutrisari / Marimas / Pop Ice',
          kategori: 'Minuman',
          harga: 2000,
          laris: true,
        ),
        MenuItem(
          id: 'd3',
          nama: 'Susu Sachet (Frisian Flag/Milo)',
          kategori: 'Minuman',
          harga: 3000,
        ),
        MenuItem(
          id: 'd4',
          nama: 'Teh Gelas / Air Mineral',
          kategori: 'Minuman',
          harga: 1000,
        ),
      ];

  Future<void> _muatSemuaData() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Muat Profil Toko
    final profilStr = prefs.getString(_keyProfil);
    if (profilStr != null) {
      try {
        _profil = ProfilToko.fromJson(
            jsonDecode(profilStr) as Map<String, dynamic>);
      } catch (_) {
        _profil = ProfilToko.defaultProfil();
      }
    }

    // 2. Muat Daftar Menu
    final menuStr = prefs.getString(_keyMenu);
    if (menuStr != null) {
      try {
        final list = jsonDecode(menuStr) as List<dynamic>;
        _daftarMenu = list
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _daftarMenu = _menuDefaultAwal();
      }
    } else {
      _daftarMenu = _menuDefaultAwal();
      await _simpanMenuKeDisk();
    }

    // 3. Muat Riwayat Transaksi
    final trxStr = prefs.getString(_keyTransaksi);
    if (trxStr != null) {
      try {
        final list = jsonDecode(trxStr) as List<dynamic>;
        _riwayatTransaksi = list
            .map((e) => TransaksiRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _riwayatTransaksi = [];
      }
    }

    if (mounted) {
      setState(() {
        _sedangMemuat = false;
      });
    }
  }

  Future<void> _simpanMenuKeDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_daftarMenu.map((e) => e.toJson()).toList());
    await prefs.setString(_keyMenu, encoded);
  }

  Future<void> _simpanTransaksiKeDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        jsonEncode(_riwayatTransaksi.map((e) => e.toJson()).toList());
    await prefs.setString(_keyTransaksi, encoded);
  }

  Future<void> _simpanProfilKeDisk(ProfilToko profilBaru) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfil, jsonEncode(profilBaru.toJson()));
    setState(() {
      _profil = profilBaru;
    });
  }

  // Salin foto dari Galeri HP ke folder permanen aplikasi agar tidak pernah hilang
  Future<String?> _salinFotoKePenyimpananPermanen(XFile pickedFile) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folderMenu = Directory('${dir.path}/foto_menu');
      if (!await folderMenu.exists()) {
        await folderMenu.create(recursive: true);
      }
      final namaFile = 'menu_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final fileTujuan = File('${folderMenu.path}/$namaFile');
      await File(pickedFile.path).copy(fileTujuan.path);
      return fileTujuan.path;
    } catch (_) {
      return pickedFile.path;
    }
  }

  // ==========================================================================
  // CRUD MENU (CREATE, READ, UPDATE, DELETE)
  // ==========================================================================

  Future<void> _tambahAtauEditMenu(MenuItem itemBaru, {bool isEdit = false}) async {
    setState(() {
      if (isEdit) {
        final idx = _daftarMenu.indexWhere((m) => m.id == itemBaru.id);
        if (idx != -1) {
          _daftarMenu[idx] = itemBaru;
        }
      } else {
        _daftarMenu.insert(0, itemBaru);
      }
    });
    await _simpanMenuKeDisk();
    _sinkronkanTotalKeranjang();
  }

  Future<void> _hapusMenu(MenuItem item) async {
    setState(() {
      _daftarMenu.removeWhere((m) => m.id == item.id);
      _keranjang.remove(item.id);
    });
    await _simpanMenuKeDisk();
    _sinkronkanTotalKeranjang();
  }

  // ==========================================================================
  // KERANJANG & LOGIKA PERCABANGAN UTS BERBASIS VERIFIKASI NIM
  // ==========================================================================

  int get _totalItemKeranjang {
    int count = 0;
    for (final qty in _keranjang.values) {
      count += qty;
    }
    return count;
  }

  int _hitungTotalBelanjaKeranjang() {
    int sum = 0;
    for (final entry in _keranjang.entries) {
      final idx = _daftarMenu.indexWhere((m) => m.id == entry.key);
      if (idx != -1) {
        sum += _daftarMenu[idx].harga * entry.value;
      }
    }
    return sum;
  }

  void _sinkronkanTotalKeranjang() {
    final total = _hitungTotalBelanjaKeranjang();
    setState(() {
      _manualNominalController.text = total > 0 ? total.toString() : '';
    });
  }

  void _tambahKeKeranjang(MenuItem item) {
    setState(() {
      _keranjang[item.id] = (_keranjang[item.id] ?? 0) + 1;
      _manualNominalController.text =
          _hitungTotalBelanjaKeranjang().toString();
    });
  }

  void _kurangiDariKeranjang(MenuItem item) {
    setState(() {
      final qty = _keranjang[item.id] ?? 0;
      if (qty <= 1) {
        _keranjang.remove(item.id);
      } else {
        _keranjang[item.id] = qty - 1;
      }
      final total = _hitungTotalBelanjaKeranjang();
      _manualNominalController.text = total > 0 ? total.toString() : '';
    });
  }

  // Validasi NIM format UIN (9-12 digit angka, misal 7310260035)
  bool get _isNimValid {
    if (!_modeMahasiswa) return false;
    final nim = _nimController.text.trim();
    return RegExp(r'^\d{9,12}$').hasMatch(nim);
  }

  // Evaluasi Logika UTS (Bab II Poin 2.3 & 2.4)
  ({
    bool statusMahasiswa,
    int totalBelanja,
    double potonganDiskon,
    int totalAkhir,
    String cabangLogika,
  }) _evaluasiLogikaUTS() {
    final bool statusMhs = _isNimValid;
    final int totalBelanja =
        int.tryParse(_manualNominalController.text.trim()) ?? 0;

    double diskon = 0.0;
    String cabang = '';

    if (statusMhs == true && _metodeBayar == 'QRIS') {
      if (totalBelanja > 20000) {
        diskon = totalBelanja * 0.10;
        cabang = 'IF (Mhs NIM Valid & QRIS) -> Nested IF (>20rb): Diskon 10%';
      } else {
        diskon = totalBelanja * 0.05;
        cabang = 'IF (Mhs NIM Valid & QRIS) -> Nested ELSE (<=20rb): Diskon 5%';
      }
    } else if (statusMhs == true && _metodeBayar == 'CASH') {
      if (totalBelanja > 15000) {
        diskon = 2000.0;
        cabang =
            'ELIF (Mhs NIM Valid & CASH) -> (>15rb): Diskon Flat Rp 2.000';
      } else {
        diskon = 0.0;
        cabang = 'ELIF (Mhs NIM Valid & CASH) -> (<=15rb): Diskon Rp 0';
      }
    } else {
      diskon = 0.0;
      cabang = _modeMahasiswa
          ? 'ELSE (NIM belum lengkap 9-12 digit): Dihitung Umum (Diskon 0%)'
          : 'ELSE (Pembeli Umum): Tidak mendapat potongan (Diskon 0%)';
    }

    int totalAkhir = (totalBelanja - diskon).round();
    if (totalAkhir < 0) totalAkhir = 0;

    return (
      statusMahasiswa: statusMhs,
      totalBelanja: totalBelanja,
      potonganDiskon: diskon,
      totalAkhir: totalAkhir,
      cabangLogika: cabang,
    );
  }

  Future<void> _simpanTransaksiBaru() async {
    final hasil = _evaluasiLogikaUTS();
    if (hasil.totalBelanja <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Pilih menu atau isi nominal belanja terlebih dahulu!'),
        ),
      );
      return;
    }

    final List<ItemTransaksi> daftarItem = [];
    for (final entry in _keranjang.entries) {
      final idx = _daftarMenu.indexWhere((m) => m.id == entry.key);
      if (idx != -1) {
        daftarItem.add(ItemTransaksi(
          nama: _daftarMenu[idx].nama,
          harga: _daftarMenu[idx].harga,
          qty: entry.value,
        ));
      }
    }
    if (daftarItem.isEmpty) {
      daftarItem.add(ItemTransaksi(
        nama: 'Input Nominal Manual',
        harga: hasil.totalBelanja,
        qty: 1,
      ));
    }

    final trxBaru = TransaksiRecord(
      id: 'TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      waktu: DateTime.now(),
      statusMahasiswa: hasil.statusMahasiswa,
      nimMahasiswa: hasil.statusMahasiswa ? _nimController.text.trim() : '-',
      metodeBayar: _metodeBayar,
      totalBelanja: hasil.totalBelanja,
      potonganDiskon: hasil.potonganDiskon,
      totalAkhir: hasil.totalAkhir,
      cabangLogika: hasil.cabangLogika,
      items: daftarItem,
    );

    setState(() {
      _riwayatTransaksi.insert(0, trxBaru);
      _keranjang.clear();
      _manualNominalController.clear();
      _uangTunaiController.clear();
    });

    await _simpanTransaksiKeDisk();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFD4AF37),
        content: Text(
          'Transaksi ${trxBaru.id} tersimpan! Total: ${formatRupiah(trxBaru.totalAkhir)}',
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _hapusTransaksi(String id) async {
    setState(() {
      _riwayatTransaksi.removeWhere((t) => t.id == id);
    });
    await _simpanTransaksiKeDisk();
  }

  // ==========================================================================
  // MODAL TAMBAH / EDIT MENU + PILIH FOTO DARI GALERI HP
  // ==========================================================================

  Future<void> _bukaFormMenu({MenuItem? menuEdit}) async {
    final namaCtrl = TextEditingController(text: menuEdit?.nama ?? '');
    final hargaCtrl = TextEditingController(
        text: menuEdit != null ? menuEdit.harga.toString() : '');
    String kategoriTerpilih = menuEdit?.kategori ?? 'Makanan';
    bool isLaris = menuEdit?.laris ?? false;
    String? pathFotoSementara = menuEdit?.imagePath;
    bool hapusFoto = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161411),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> pilihDariGaleri() async {
              final picker = ImagePicker();
              final XFile? gambar = await picker.pickImage(
                source: ImageSource.gallery,
                maxWidth: 1024,
                imageQuality: 85,
              );
              if (gambar != null) {
                final savedPath =
                    await _salinFotoKePenyimpananPermanen(gambar);
                setModalState(() {
                  pathFotoSementara = savedPath;
                  hapusFoto = false;
                });
              }
            }

            final bool adaFotoValid = !hapusFoto &&
                pathFotoSementara != null &&
                pathFotoSementara!.isNotEmpty &&
                File(pathFotoSementara!).existsSync();

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Text(
                      menuEdit == null ? 'Tambah Menu Baru' : 'Edit Data Menu',
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF5F2EB),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Preview Foto Menu dari Galeri HP
                    GestureDetector(
                      onTap: pilihDariGaleri,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D0C0A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(0.5),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: adaFotoValid
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.file(
                                      File(pathFotoSementara!),
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.black87,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.photo_library,
                                                size: 14,
                                                color: Color(0xFFD4AF37)),
                                            SizedBox(width: 4),
                                            Text('Ganti Foto',
                                                style: TextStyle(fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_outlined,
                                        size: 40, color: Color(0xFFD4AF37)),
                                    SizedBox(height: 8),
                                    Text(
                                      'Ketuk untuk Pilih Foto dari Galeri HP',
                                      style: TextStyle(
                                        color: Color(0xFFF5F2EB),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Foto tersimpan permanen di perangkat',
                                      style: TextStyle(
                                          color: Colors.white54, fontSize: 11),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    if (adaFotoValid)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            setModalState(() {
                              hapusFoto = true;
                              pathFotoSementara = null;
                            });
                          },
                          icon: const Icon(Icons.delete_outline,
                              size: 16, color: Colors.redAccent),
                          label: const Text('Hapus Foto',
                              style: TextStyle(
                                  color: Colors.redAccent, fontSize: 12)),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Input Nama Menu
                    TextField(
                      controller: namaCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nama Menu',
                        hintText: 'Misal: Sosis Bakar Jumbo',
                        filled: true,
                        fillColor: const Color(0xFF0D0C0A),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Input Harga Menu
                    TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Harga (Rupiah)',
                        prefixText: 'Rp ',
                        filled: true,
                        fillColor: const Color(0xFF0D0C0A),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pilih Kategori
                    const Text('Kategori Menu:',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['Makanan', 'Minuman', 'Cemilan'].map((kat) {
                        final dipilih = kategoriTerpilih == kat;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: kat != 'Cemilan' ? 8 : 0),
                            child: ChoiceChip(
                              label: Center(child: Text(kat)),
                              selected: dipilih,
                              selectedColor: const Color(0xFFD4AF37),
                              labelStyle: TextStyle(
                                color: dipilih ? Colors.black : Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                setModalState(() {
                                  kategoriTerpilih = kat;
                                });
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    // Switch Badge LARIS
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFFD4AF37),
                      title: const Text('Tandai sebagai Menu LARIS',
                          style: TextStyle(fontSize: 13)),
                      value: isLaris,
                      onChanged: (val) => setModalState(() => isLaris = val),
                    ),
                    const SizedBox(height: 10),

                    // Tombol Simpan Menu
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
                        onPressed: () async {
                          final nama = namaCtrl.text.trim();
                          final harga =
                              int.tryParse(hargaCtrl.text.trim()) ?? 0;
                          if (nama.isEmpty || harga <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.redAccent,
                                content: Text(
                                    'Nama menu dan harga wajib diisi dengan benar!'),
                              ),
                            );
                            return;
                          }

                          final itemHasil = MenuItem(
                            id: menuEdit?.id ??
                                'menu_${DateTime.now().millisecondsSinceEpoch}',
                            nama: nama,
                            kategori: kategoriTerpilih,
                            harga: harga,
                            laris: isLaris,
                            imagePath: hapusFoto ? null : pathFotoSementara,
                          );

                          await _tambahAtauEditMenu(itemHasil,
                              isEdit: menuEdit != null);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.save),
                        label: Text(
                          menuEdit == null
                              ? 'SIMPAN MENU BARU'
                              : 'SIMPAN PERUBAHAN',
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

  // ==========================================================================
  // BUILD UTAMA & 6 NAVBAR MENU BAWAH
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    if (_sedangMemuat) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
        ),
      );
    }

    final List<Widget> halaman = [
      _buildTabHome(),
      _buildTabMenu(),
      _buildTabPesanan(),
      _buildTabTransaksi(),
      _buildTabRekapan(),
      _buildTabProfil(),
    ];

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
              child:
                  const Icon(Icons.storefront, color: Colors.black, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _profil.namaKantin,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF5F2EB),
                    ),
                  ),
                  Text(
                    _profil.lokasiKampus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9E988E)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: halaman,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF2B2722), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabIndex,
          onTap: (idx) => setState(() => _tabIndex = idx),
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF14120F),
          selectedItemColor: const Color(0xFFD4AF37),
          unselectedItemColor: const Color(0xFF8C867C),
          selectedFontSize: 10,
          unselectedFontSize: 10,
          iconSize: 21,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_outlined),
              activeIcon: Icon(Icons.restaurant_menu),
              label: 'Menu',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: _totalItemKeranjang > 0,
                backgroundColor: const Color(0xFFD4AF37),
                textColor: Colors.black,
                label: Text('$_totalItemKeranjang'),
                child: const Icon(Icons.point_of_sale_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: _totalItemKeranjang > 0,
                backgroundColor: const Color(0xFFD4AF37),
                textColor: Colors.black,
                label: Text('$_totalItemKeranjang'),
                child: const Icon(Icons.point_of_sale),
              ),
              label: 'Pesanan',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'Rekapan',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.store_outlined),
              activeIcon: Icon(Icons.store),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // TAB 1: HOME (DASHBOARD KANTIN & AKSES CEPAT)
  // ==========================================================================

  Widget _buildTabHome() {
    final now = DateTime.now();
    final trxHariIni = _riwayatTransaksi.where((t) =>
        t.waktu.year == now.year &&
        t.waktu.month == now.month &&
        t.waktu.day == now.day);

    final int omzetHariIni =
        trxHariIni.fold(0, (sum, item) => sum + item.totalAkhir);
    final int jumlahTrxHariIni = trxHariIni.length;
    final menuLaris = _daftarMenu.where((m) => m.laris).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Identitas Kantin
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF231F18), Color(0xFF151310)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SISTEM KASIR PINTAR',
                  style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _profil.slogan,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF5F2EB),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _profil.alamat,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => setState(() => _tabIndex = 2),
                        icon: const Icon(Icons.point_of_sale, size: 18),
                        label: const Text('Buka Kasir',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD4AF37),
                          side: const BorderSide(color: Color(0xFFD4AF37)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _bukaFormMenu(),
                        icon: const Icon(Icons.add_photo_alternate, size: 18),
                        label: const Text('Tambah Menu',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Statistik Ringkas Hari Ini
          Row(
            children: [
              Expanded(
                child: _kartuStatistik(
                  judul: 'Omzet Hari Ini',
                  nilai: formatRupiah(omzetHariIni),
                  ikon: Icons.payments,
                  warna: const Color(0xFFD4AF37),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kartuStatistik(
                  judul: 'Transaksi Hari Ini',
                  nilai: '$jumlahTrxHariIni Struk',
                  ikon: Icons.receipt_long,
                  warna: const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _kartuStatistik(
                  judul: 'Total Katalog Menu',
                  nilai: '${_daftarMenu.length} Item',
                  ikon: Icons.restaurant_menu,
                  warna: const Color(0xFF29B6F6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kartuStatistik(
                  judul: 'Total Riwayat',
                  nilai: '${_riwayatTransaksi.length} Trx',
                  ikon: Icons.history,
                  warna: const Color(0xFFE06D3B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Menu Laris (Tap Cepat Masuk Pesanan)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menu Terlaris (Tap Cepat Order)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5F2EB),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _tabIndex = 1),
                child: const Text('Kelola Menu',
                    style: TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (menuLaris.isEmpty)
            const Text('Belum ada menu yang ditandai LARIS.',
                style: TextStyle(color: Colors.white54, fontSize: 12))
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menuLaris.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, index) {
                final item = menuLaris[index];
                final qty = _keranjang[item.id] ?? 0;
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF181613),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: qty > 0
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF2B2722),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(13)),
                          child: bangunFotoMenu(item),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formatRupiah(item.harga),
                                  style: const TextStyle(
                                    color: Color(0xFFD4AF37),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    _tambahKeKeranjang(item);
                                    ScaffoldMessenger.of(context)
                                        .hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        duration:
                                            const Duration(milliseconds: 900),
                                        backgroundColor:
                                            const Color(0xFF1F1C18),
                                        content: Text(
                                            '+1 ${item.nama} masuk keranjang'),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4AF37),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      qty > 0 ? '+ ($qty)' : '+ Order',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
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
            ),
        ],
      ),
    );
  }

  Widget _kartuStatistik({
    required String judul,
    required String nilai,
    required IconData ikon,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF181613),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2B2722)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 20),
          const SizedBox(height: 8),
          Text(judul,
              style: const TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            nilai,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFFF5F2EB),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 2: MENU (KATALOG + FULL CRUD + UPLOAD FOTO DARI GALERI HP)
  // ==========================================================================

  String _filterKategoriMenu = 'Semua';
  String _cariMenuKeyword = '';

  Widget _buildTabMenu() {
    final listTersaring = _daftarMenu.where((m) {
      final cocokKat = _filterKategoriMenu == 'Semua' ||
          m.kategori == _filterKategoriMenu;
      final cocokCari =
          m.nama.toLowerCase().contains(_cariMenuKeyword.toLowerCase());
      return cocokKat && cocokCari;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
        onPressed: () => _bukaFormMenu(),
        icon: const Icon(Icons.add_photo_alternate),
        label: const Text('Menu Baru',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _cariMenuKeyword = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama menu...',
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFD4AF37)),
                    filled: true,
                    fillColor: const Color(0xFF181613),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Makanan', 'Minuman', 'Cemilan']
                        .map((kat) {
                      final aktif = _filterKategoriMenu == kat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(kat),
                          selected: aktif,
                          selectedColor: const Color(0xFFD4AF37),
                          labelStyle: TextStyle(
                            color: aktif ? Colors.black : Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          onSelected: (_) =>
                              setState(() => _filterKategoriMenu = kat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: listTersaring.isEmpty
                ? const Center(
                    child: Text('Menu tidak ditemukan.',
                        style: TextStyle(color: Colors.white54)),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: listTersaring.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final item = listTersaring[index];
                      final qty = _keranjang[item.id] ?? 0;

                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF181613),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: qty > 0
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFF2B2722),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(13)),
                                    child: bangunFotoMenu(item),
                                  ),
                                  // Tombol Edit & Hapus CRUD di pojok kanan atas kartu
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Row(
                                      children: [
                                        _tombolIkonKecil(
                                          ikon: Icons.edit,
                                          warna: const Color(0xFFD4AF37),
                                          onTap: () =>
                                              _bukaFormMenu(menuEdit: item),
                                        ),
                                        const SizedBox(width: 4),
                                        _tombolIkonKecil(
                                          ikon: Icons.delete,
                                          warna: Colors.redAccent,
                                          onTap: () =>
                                              _konfirmasiHapusMenu(item),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (item.laris)
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD4AF37),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'LARIS',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.kategori,
                                    style: const TextStyle(
                                        color: Colors.white54, fontSize: 10),
                                  ),
                                  Text(
                                    item.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formatRupiah(item.harga),
                                        style: const TextStyle(
                                          color: Color(0xFFD4AF37),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (qty == 0)
                                        GestureDetector(
                                          onTap: () => _tambahKeKeranjang(item),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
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
                                              onTap: () =>
                                                  _kurangiDariKeranjang(item),
                                              child: const Icon(
                                                  Icons.remove_circle,
                                                  color: Colors.redAccent,
                                                  size: 20),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4),
                                              child: Text('$qty',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12)),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  _tambahKeKeranjang(item),
                                              child: const Icon(
                                                  Icons.add_circle,
                                                  color: Color(0xFFD4AF37),
                                                  size: 20),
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
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tombolIkonKecil({
    required IconData ikon,
    required Color warna,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.75),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(ikon, size: 14, color: warna),
      ),
    );
  }

  void _konfirmasiHapusMenu(MenuItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF181613),
        title: const Text('Hapus Menu?'),
        content: Text('Yakin ingin menghapus "${item.nama}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              await _hapusMenu(item);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 3: PESANAN / KASIR (VERIFIKASI NIM 7310260035 + LOGIKA UTS + CHECKOUT)
  // ==========================================================================

  Widget _buildTabPesanan() {
    final hasil = _evaluasiLogikaUTS();
    final int uangDiterima =
        int.tryParse(_uangTunaiController.text.trim()) ?? 0;
    final int kembalian = uangDiterima - hasil.totalAkhir;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tombol Uji Cepat Skenario Kasus UTS
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF181613),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: const Color(0xFFD4AF37).withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simulasi Cepat Skenario UTS',
                  style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
                const SizedBox(height: 8),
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
                          setState(() {
                            _keranjang.clear();
                            _modeMahasiswa = true;
                            _nimController.text = '7310260035';
                            _metodeBayar = 'QRIS';
                            _manualNominalController.text = '30000';
                          });
                        },
                        child: const Text(
                          'Skenario 1\n(NIM • QRIS • 30rb)',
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
                          setState(() {
                            _keranjang.clear();
                            _modeMahasiswa = false;
                            _metodeBayar = 'CASH';
                            _manualNominalController.text = '45000';
                          });
                        },
                        child: const Text(
                          'Skenario 2\n(Umum • CASH • 45rb)',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Daftar Item di Keranjang
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rincian Pesanan Aktif',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              if (_keranjang.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _keranjang.clear();
                      _manualNominalController.clear();
                    });
                  },
                  child: const Text('Kosongkan',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                ),
            ],
          ),
          if (_keranjang.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF181613),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2B2722)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shopping_bag_outlined,
                      color: Colors.white54),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Belum ada item dipilih dari menu, atau isi nominal belanja manual di bawah.',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _tabIndex = 1),
                    child: const Text('Pilih Menu',
                        style: TextStyle(color: Color(0xFFD4AF37))),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF181613),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2B2722)),
              ),
              child: Column(
                children: _keranjang.entries.map((entry) {
                  final idx =
                      _daftarMenu.indexWhere((m) => m.id == entry.key);
                  if (idx == -1) return const SizedBox.shrink();
                  final item = _daftarMenu[idx];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.nama,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              Text(
                                  '${formatRupiah(item.harga)} x ${entry.value}',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 11)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline,
                              color: Colors.redAccent, size: 20),
                          onPressed: () => _kurangiDariKeranjang(item),
                        ),
                        Text('${entry.value}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: Color(0xFFD4AF37), size: 20),
                          onPressed: () => _tambahKeKeranjang(item),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 14),

          // Input Nominal Belanja (Otomatis atau Manual)
          TextField(
            controller: _manualNominalController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'total_belanja (Rupiah)',
              prefixText: 'Rp ',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 14),

          // Verifikasi Status Mahasiswa Berdasarkan NIM
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF181613),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isNimValid
                    ? const Color(0xFFD4AF37).withOpacity(0.6)
                    : const Color(0xFF2B2722),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Mahasiswa (NIM)')),
                        selected: _modeMahasiswa,
                        selectedColor: const Color(0xFFD4AF37),
                        labelStyle: TextStyle(
                          color: _modeMahasiswa ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) =>
                            setState(() => _modeMahasiswa = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Pembeli Umum')),
                        selected: !_modeMahasiswa,
                        selectedColor: const Color(0xFFD4AF37),
                        labelStyle: TextStyle(
                          color:
                              !_modeMahasiswa ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) =>
                            setState(() => _modeMahasiswa = false),
                      ),
                    ),
                  ],
                ),
                if (_modeMahasiswa) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nimController,
                    keyboardType: TextInputType.number,
                    maxLength: 12,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Masukkan NIM Mahasiswa UIN',
                      hintText: 'Contoh: 7310260035',
                      counterText: '',
                      prefixIcon: const Icon(Icons.badge_outlined,
                          color: Color(0xFFD4AF37)),
                      suffixIcon: Icon(
                        _isNimValid ? Icons.verified : Icons.error_outline,
                        color: _isNimValid
                            ? const Color(0xFF4CAF50)
                            : Colors.orangeAccent,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF0D0C0A),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isNimValid
                            ? 'status_mahasiswa = True (NIM Terverifikasi)'
                            : 'Isi 9-12 digit NIM agar diskon aktif',
                        style: TextStyle(
                          fontSize: 11,
                          color: _isNimValid
                              ? const Color(0xFF4CAF50)
                              : Colors.orangeAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(
                            () => _nimController.text = '7310260035'),
                        child: const Text(
                          'Pakai 7310260035',
                          style: TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 11,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'status_mahasiswa = False (Kategori Umum • Tanpa Diskon)',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Pilihan Metode Pembayaran (QRIS / CASH)
          Row(
            children: ['QRIS', 'CASH'].map((metode) {
              final aktif = _metodeBayar == metode;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: metode == 'QRIS' ? 8 : 0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: aktif
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF181613),
                      foregroundColor: aktif ? Colors.black : Colors.white70,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: aktif
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFF2B2722),
                        ),
                      ),
                    ),
                    onPressed: () => setState(() => _metodeBayar = metode),
                    icon: Icon(metode == 'QRIS'
                        ? Icons.qr_code_scanner
                        : Icons.payments_outlined),
                    label: Text(metode,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Monitor Variabel & Output Logika UTS
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF181613),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasil.cabangLogika,
                  style: const TextStyle(
                    color: Color(0xFFE5C158),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(color: Colors.white12, height: 16),
                _barisRingkasan(
                    'total_belanja', formatRupiah(hasil.totalBelanja)),
                _barisRingkasan('potongan_diskon',
                    '- ${formatRupiah(hasil.potonganDiskon.round())}'),
                const SizedBox(height: 4),
                _barisRingkasan(
                  'total_akhir (Wajib Bayar)',
                  formatRupiah(hasil.totalAkhir),
                  tebal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // QRIS atau Kalkulator Kembalian Tunai
          if (_metodeBayar == 'QRIS' && hasil.totalAkhir > 0)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F2EB),
                borderRadius: BorderRadius.circular(14),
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
                        Text(
                          'QRIS ${_profil.namaKantin}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Nominal tagihan: ${formatRupiah(hasil.totalAkhir)}',
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (_metodeBayar == 'CASH' && hasil.totalAkhir > 0)
            Column(
              children: [
                TextField(
                  controller: _uangTunaiController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Uang Tunai Diterima (Hitung Kembalian)',
                    prefixText: 'Rp ',
                    filled: true,
                    fillColor: const Color(0xFF181613),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (uangDiterima > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _barisRingkasan(
                      kembalian >= 0 ? 'Kembalian Tunai' : 'Kurang Bayar',
                      formatRupiah(kembalian.abs()),
                      tebal: true,
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 16),

          // Tombol Simpan & Selesaikan Transaksi
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _simpanTransaksiBaru,
              icon: const Icon(Icons.check_circle),
              label: Text(
                'SIMPAN TRANSAKSI (${formatRupiah(hasil.totalAkhir)})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisRingkasan(String label, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: tebal ? const Color(0xFFF5F2EB) : Colors.white70,
              fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              fontSize: tebal ? 14 : 12,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              color: tebal ? const Color(0xFFD4AF37) : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: tebal ? 15 : 12,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 4: TRANSAKSI (RIWAYAT LENGKAP + DETAIL STRUK + HAPUS)
  // ==========================================================================

  String _filterWaktuTransaksi = 'Semua';

  Widget _buildTabTransaksi() {
    final now = DateTime.now();
    final filtered = _riwayatTransaksi.where((t) {
      if (_filterWaktuTransaksi == 'Hari Ini') {
        return t.waktu.year == now.year &&
            t.waktu.month == now.month &&
            t.waktu.day == now.day;
      } else if (_filterWaktuTransaksi == 'Bulan Ini') {
        return t.waktu.year == now.year && t.waktu.month == now.month;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['Semua', 'Hari Ini', 'Bulan Ini'].map((label) {
              final aktif = _filterWaktuTransaksi == label;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: aktif,
                  selectedColor: const Color(0xFFD4AF37),
                  labelStyle: TextStyle(
                    color: aktif ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  onSelected: (_) =>
                      setState(() => _filterWaktuTransaksi = label),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada transaksi tersimpan.',
                    style: TextStyle(color: Colors.white54),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final trx = filtered[index];
                    return Card(
                      color: const Color(0xFF181613),
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFF2B2722)),
                      ),
                      child: ListTile(
                        onTap: () => _tampilkanDetailStruk(trx),
                        leading: CircleAvatar(
                          backgroundColor:
                              const Color(0xFFD4AF37).withOpacity(0.15),
                          child: Icon(
                            trx.metodeBayar == 'QRIS'
                                ? Icons.qr_code
                                : Icons.payments,
                            color: const Color(0xFFD4AF37),
                            size: 20,
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(trx.id,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13)),
                            Text(
                              formatRupiah(trx.totalAkhir),
                              style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              '${formatTanggal(trx.waktu)} • ${formatJam(trx.waktu)} WIB • ${trx.metodeBayar}',
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 11),
                            ),
                            Text(
                              trx.statusMahasiswa
                                  ? 'Mahasiswa (NIM: ${trx.nimMahasiswa}) • Diskon ${formatRupiah(trx.potonganDiskon.round())}'
                                  : 'Pembeli Umum • Tanpa Diskon',
                              style: TextStyle(
                                color: trx.statusMahasiswa
                                    ? const Color(0xFF4CAF50)
                                    : Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent, size: 20),
                          onPressed: () => _hapusTransaksi(trx.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _tampilkanDetailStruk(TransaksiRecord trx) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161411),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                _profil.namaKantin,
                style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            Center(
              child: Text(
                '${trx.id} • ${formatTanggal(trx.waktu)} ${formatJam(trx.waktu)}',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
            const Divider(color: Colors.white24, height: 22),
            ...trx.items.map((it) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${it.qty}x ${it.nama}',
                          style: const TextStyle(fontSize: 12)),
                      Text(formatRupiah(it.harga * it.qty),
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                )),
            const Divider(color: Colors.white24, height: 20),
            _barisRingkasan(
                'Status',
                trx.statusMahasiswa
                    ? 'Mahasiswa (${trx.nimMahasiswa})'
                    : 'Umum'),
            _barisRingkasan('Metode Bayar', trx.metodeBayar),
            _barisRingkasan(
                'Total Belanja', formatRupiah(trx.totalBelanja)),
            _barisRingkasan('Potongan Diskon',
                '- ${formatRupiah(trx.potonganDiskon.round())}'),
            _barisRingkasan('TOTAL BAYAR', formatRupiah(trx.totalAkhir),
                tebal: true),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup Struk',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // TAB 5: REKAPAN KEUANGAN HARIAN & BULANAN
  // ==========================================================================

  bool _modeRekapBulanan = false;
  DateTime _tanggalRekapDipilih = DateTime.now();

  Widget _buildTabRekapan() {
    final dataRekap = _riwayatTransaksi.where((t) {
      if (_modeRekapBulanan) {
        return t.waktu.year == _tanggalRekapDipilih.year &&
            t.waktu.month == _tanggalRekapDipilih.month;
      } else {
        return t.waktu.year == _tanggalRekapDipilih.year &&
            t.waktu.month == _tanggalRekapDipilih.month &&
            t.waktu.day == _tanggalRekapDipilih.day;
      }
    }).toList();

    final int omzetKotor =
        dataRekap.fold(0, (sum, t) => sum + t.totalBelanja);
    final int totalDiskon =
        dataRekap.fold(0, (sum, t) => sum + t.potonganDiskon.round());
    final int pendapatanBersih =
        dataRekap.fold(0, (sum, t) => sum + t.totalAkhir);
    final int jumlahQris =
        dataRekap.where((t) => t.metodeBayar == 'QRIS').length;
    final int jumlahCash =
        dataRekap.where((t) => t.metodeBayar == 'CASH').length;
    final int jumlahMhs = dataRekap.where((t) => t.statusMahasiswa).length;

    // Hitung produk terlaris pada periode terpilih
    final Map<String, int> rekapProduk = {};
    for (final trx in dataRekap) {
      for (final item in trx.items) {
        rekapProduk[item.nama] = (rekapProduk[item.nama] ?? 0) + item.qty;
      }
    }
    final produkTerurut = rekapProduk.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle Harian vs Bulanan
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Rekapan Harian')),
                  selected: !_modeRekapBulanan,
                  selectedColor: const Color(0xFFD4AF37),
                  labelStyle: TextStyle(
                    color: !_modeRekapBulanan ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => _modeRekapBulanan = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Rekapan Bulanan')),
                  selected: _modeRekapBulanan,
                  selectedColor: const Color(0xFFD4AF37),
                  labelStyle: TextStyle(
                    color: _modeRekapBulanan ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => _modeRekapBulanan = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Pemilih Tanggal / Bulan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF181613),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF2B2722)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _modeRekapBulanan ? 'Periode Bulan' : 'Tanggal Laporan',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _modeRekapBulanan
                          ? formatBulanTahun(_tanggalRekapDipilih)
                          : formatTanggal(_tanggalRekapDipilih),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _tanggalRekapDipilih,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _tanggalRekapDipilih = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_month, size: 16),
                  label: const Text('Pilih',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kartu Utama Pendapatan Bersih
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF181613),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOTAL PENDAPATAN BERSIH',
                  style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatRupiah(pendapatanBersih),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF5F2EB),
                  ),
                ),
                const Divider(color: Colors.white12, height: 20),
                _barisRingkasan('Omzet Kotor', formatRupiah(omzetKotor)),
                _barisRingkasan(
                    'Total Diskon Mahasiswa', '- ${formatRupiah(totalDiskon)}'),
                _barisRingkasan('Jumlah Transaksi', '${dataRekap.length} Trx'),
                _barisRingkasan(
                    'Metode Bayar', 'QRIS: $jumlahQris | CASH: $jumlahCash'),
                _barisRingkasan('Pelanggan Mahasiswa',
                    '$jumlahMhs Mhs | ${dataRekap.length - jumlahMhs} Umum'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Daftar Produk Terjual
          const Text(
            'Rincian Produk Terjual',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          if (produkTerurut.isEmpty)
            const Text(
              'Belum ada penjualan pada periode ini.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF181613),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2B2722)),
              ),
              child: Column(
                children: produkTerurut.map((e) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(e.key,
                              style: const TextStyle(fontSize: 13)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${e.value} terjual',
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 16),

          // Tombol Salin Laporan Rekapan ke Clipboard (Siap Paste ke WA)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD4AF37),
                side: const BorderSide(color: Color(0xFFD4AF37)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final periode = _modeRekapBulanan
                    ? formatBulanTahun(_tanggalRekapDipilih)
                    : formatTanggal(_tanggalRekapDipilih);
                final teksLaporan = '''
*REKAPAN KEUANGAN ${_profil.namaKantin.toUpperCase()}*
Periode: $periode
Total Transaksi: ${dataRekap.length} (QRIS: $jumlahQris, CASH: $jumlahCash)
Omzet Kotor: ${formatRupiah(omzetKotor)}
Total Diskon: ${formatRupiah(totalDiskon)}
*Pendapatan Bersih: ${formatRupiah(pendapatanBersih)}*
''';
                Clipboard.setData(ClipboardData(text: teksLaporan.trim()));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFFD4AF37),
                    content: Text(
                      'Laporan rekapan berhasil disalin! Siap ditempel ke WhatsApp.',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Salin Laporan ke Clipboard',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 6: PROFIL (EDIT NAMA KANTIN, ALAMAT, LOKASI, SLOGAN SECARA PERMANEN)
  // ==========================================================================

  Widget _buildTabProfil() {
    final namaCtrl = TextEditingController(text: _profil.namaKantin);
    final lokasiCtrl = TextEditingController(text: _profil.lokasiKampus);
    final alamatCtrl = TextEditingController(text: _profil.alamat);
    final sloganCtrl = TextEditingController(text: _profil.slogan);
    final pemilikCtrl = TextEditingController(text: _profil.namaPemilik);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan Identitas Kantin',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF5F2EB),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Semua perubahan tersimpan permanen di memori aplikasi HP.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: namaCtrl,
            decoration: InputDecoration(
              labelText: 'Nama Kantin / Toko',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: lokasiCtrl,
            decoration: InputDecoration(
              labelText: 'Lokasi Singkat (Header Aplikasi)',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: alamatCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Alamat Lengkap',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: sloganCtrl,
            decoration: InputDecoration(
              labelText: 'Slogan / Tagline Home',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: pemilikCtrl,
            decoration: InputDecoration(
              labelText: 'Nama Pemilik / Pengembang',
              filled: true,
              fillColor: const Color(0xFF181613),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final profilBaru = ProfilToko(
                  namaKantin: namaCtrl.text.trim().isEmpty
                      ? 'Kantin Kontainer FAKDA'
                      : namaCtrl.text.trim(),
                  lokasiKampus: lokasiCtrl.text.trim(),
                  alamat: alamatCtrl.text.trim(),
                  slogan: sloganCtrl.text.trim(),
                  namaPemilik: pemilikCtrl.text.trim(),
                );
                await _simpanProfilKeDisk(profilBaru);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFFD4AF37),
                    content: Text(
                      'Profil kantin berhasil disimpan secara permanen!',
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text(
                'SIMPAN PROFIL KANTIN',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
