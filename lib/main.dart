import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AplikasiKasirKantinApp());
}

// ============================================================================
// DAFTAR TEMPLATE FOTO BAWAAN (assets/images/menu/)
// ============================================================================

const List<({String label, String path, String kategori})> kTemplateFotoMenu = [
  (
    label: 'Tusuk Jajanan',
    path: 'assets/images/menu/tusuk_jajanan.jpg',
    kategori: 'Makanan',
  ),
  (
    label: 'Chiki',
    path: 'assets/images/menu/chiki.jpg',
    kategori: 'Cemilan',
  ),
  (
    label: 'Roti',
    path: 'assets/images/menu/roti_sari_roti.jpg',
    kategori: 'Makanan',
  ),
  (
    label: 'Beng-Beng',
    path: 'assets/images/menu/beng_beng.jpg',
    kategori: 'Cemilan',
  ),
  (
    label: 'Pop Mie',
    path: 'assets/images/menu/pop_mie.jpg',
    kategori: 'Makanan',
  ),
  (
    label: 'Mie Instan',
    path: 'assets/images/menu/mie_instan.jpg',
    kategori: 'Makanan',
  ),
  (
    label: 'Gorengan',
    path: 'assets/images/menu/gorengan.jpg',
    kategori: 'Makanan',
  ),
  (
    label: 'Kopi Sachet',
    path: 'assets/images/menu/kopi_sachet.jpg',
    kategori: 'Minuman',
  ),
  (
    label: 'Nutrisari',
    path: 'assets/images/menu/nutrisari_popice.jpg',
    kategori: 'Minuman',
  ),
  (
    label: 'Susu Sachet',
    path: 'assets/images/menu/susu_sachet.jpg',
    kategori: 'Minuman',
  ),
  (
    label: 'Teh / Air',
    path: 'assets/images/menu/teh_air_mineral.jpg',
    kategori: 'Minuman',
  ),
];

bool isAssetPath(String? path) =>
    path != null && path.trim().startsWith('assets/');

// ============================================================================
// PALET WARNA ADAPTIF (DARK MODE & LIGHT MODE)
// ============================================================================

class AppPalette {
  final bool isDark;

  const AppPalette(this.isDark);

  Color get bg => isDark ? const Color(0xFF0E0D0B) : const Color(0xFFF6F4EF);
  Color get card => isDark ? const Color(0xFF181613) : const Color(0xFFFFFFFF);
  Color get cardAlt =>
      isDark ? const Color(0xFF211E1A) : const Color(0xFFEEECE6);
  Color get border =>
      isDark ? const Color(0xFF2C2822) : const Color(0xFFE0DCD2);
  Color get gold => isDark ? const Color(0xFFD4AF37) : const Color(0xFFB58912);
  Color get goldSoft => isDark
      ? const Color(0xFFD4AF37).withOpacity(0.15)
      : const Color(0xFFB58912).withOpacity(0.12);
  Color get textPrimary =>
      isDark ? const Color(0xFFF5F2EB) : const Color(0xFF1B1916);
  Color get textSecondary =>
      isDark ? const Color(0xFF9E988E) : const Color(0xFF6B655C);
  Color get navBg => isDark ? const Color(0xFF14120F) : const Color(0xFFFFFFFF);
  Color get onGold => isDark ? const Color(0xFF12100C) : Colors.white;
}

class AplikasiKasirKantinApp extends StatefulWidget {
  const AplikasiKasirKantinApp({super.key});

  @override
  State<AplikasiKasirKantinApp> createState() => _AplikasiKasirKantinAppState();
}

class _AplikasiKasirKantinAppState extends State<AplikasiKasirKantinApp> {
  static const String _keyTheme = 'kasir_kantin_is_dark_v1';
  bool _isDarkMode = true;

  @override
  void initState() {
    super.initState();
    _muatTema();
  }

  Future<void> _muatTema() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isDarkMode = prefs.getBool(_keyTheme) ?? true;
    });
  }

  Future<void> _ubahTema(bool dark) async {
    setState(() => _isDarkMode = dark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, dark);
  }

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette(_isDarkMode);

    return MaterialApp(
      title: 'Aplikasi Kasir Kantin',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: pal.bg,
        colorScheme: ColorScheme.light(
          primary: pal.gold,
          secondary: pal.gold,
          surface: pal.card,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: pal.bg,
          foregroundColor: pal.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: pal.bg,
        colorScheme: ColorScheme.dark(
          primary: pal.gold,
          secondary: pal.gold,
          surface: pal.card,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: pal.bg,
          foregroundColor: pal.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: MainPosScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: _ubahTema,
      ),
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
  final String? imagePath;

  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    this.laris = false,
    this.imagePath,
  });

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
  final String keteranganPromo;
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
    required this.keteranganPromo,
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
        'keteranganPromo': keteranganPromo,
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
        keteranganPromo: json['keteranganPromo'] as String? ??
            json['cabangLogika'] as String? ??
            '',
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
        namaKantin: 'Aplikasi Kasir Kantin',
        alamat:
            'Jl. Lingkar Salatiga Km. 2, Pulutan, Kec. Sidorejo, Kota Salatiga',
        lokasiKampus: 'Area Kantin Kampus • UIN Salatiga',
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
        namaKantin: json['namaKantin'] as String? ?? 'Aplikasi Kasir Kantin',
        alamat: json['alamat'] as String? ?? '',
        lokasiKampus: json['lokasiKampus'] as String? ?? '',
        slogan: json['slogan'] as String? ?? '',
        namaPemilik: json['namaPemilik'] as String? ?? '',
      );
}

// ============================================================================
// HELPER FORMATTER & WIDGET FOTO HYBRID (ASSET TEMPLATE + GALERI HP)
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

String formatTanggal(DateTime dt) =>
    '${dt.day.toString().padLeft(2, '0')} ${_namaBulan[dt.month - 1]} ${dt.year}';

String formatBulanTahun(DateTime dt) =>
    '${_namaBulan[dt.month - 1]} ${dt.year}';

String formatJam(DateTime dt) =>
    '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

IconData ikonKategori(String kategori) {
  switch (kategori) {
    case 'Makanan':
      return Icons.lunch_dining_rounded;
    case 'Minuman':
      return Icons.local_cafe_rounded;
    default:
      return Icons.cookie_rounded;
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

Widget bangunFotoMenu(MenuItem item, AppPalette pal, {double iconSize = 38}) {
  final path = item.imagePath?.trim();
  if (path != null && path.isNotEmpty) {
    // 1. Jika foto berasal dari template bawaan folder assets/
    if (isAssetPath(path)) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallbackIkonMenu(item, pal, iconSize),
      );
    }
    // 2. Jika foto berasal dari unggahan galeri smartphone
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallbackIkonMenu(item, pal, iconSize),
      );
    }
  }
  // 3. Cadangan ikon kategori jika tanpa foto / file belum tersedia
  return _fallbackIkonMenu(item, pal, iconSize);
}

Widget _fallbackIkonMenu(MenuItem item, AppPalette pal, double iconSize) {
  final warna = warnaKategori(item.kategori);
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          warna.withOpacity(pal.isDark ? 0.24 : 0.16),
          pal.cardAlt,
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

class AnimatedRupiahText extends StatelessWidget {
  final int nilai;
  final TextStyle style;

  const AnimatedRupiahText({
    super.key,
    required this.nilai,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: nilai),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) => Text(formatRupiah(val), style: style),
    );
  }
}

// ============================================================================
// HALAMAN UTAMA DENGAN 6 NAVBAR MENU BAWAH & ANIMASI TRANSISI CLEAN
// ============================================================================

class MainPosScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;

  const MainPosScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainPosScreen> createState() => _MainPosScreenState();
}

class _MainPosScreenState extends State<MainPosScreen> {
  static const String _keyMenu = 'kasir_kantin_menus_v2';
  static const String _keyTransaksi = 'kasir_kantin_transaksi_v1';
  static const String _keyProfil = 'kasir_kantin_profil_v1';

  int _tabIndex = 0;
  bool _sedangMemuat = true;

  ProfilToko _profil = ProfilToko.defaultProfil();
  List<MenuItem> _daftarMenu = [];
  List<TransaksiRecord> _riwayatTransaksi = [];

  // Controller Pesanan
  final Map<String, int> _keranjang = {};
  final TextEditingController _manualNominalController = TextEditingController();
  final TextEditingController _nimController =
      TextEditingController(text: '7310260035');
  final TextEditingController _uangTunaiController = TextEditingController();

  // Controller Profil
  late final TextEditingController _profilNamaCtrl;
  late final TextEditingController _profilLokasiCtrl;
  late final TextEditingController _profilAlamatCtrl;
  late final TextEditingController _profilSloganCtrl;
  late final TextEditingController _profilPemilikCtrl;

  bool _modeMahasiswa = true;
  String _metodeBayar = 'QRIS';

  String _filterKategoriMenu = 'Semua';
  String _cariMenuKeyword = '';
  String _filterWaktuTransaksi = 'Semua';
  bool _modeRekapBulanan = false;
  DateTime _tanggalRekapDipilih = DateTime.now();

  @override
  void initState() {
    super.initState();
    _profilNamaCtrl = TextEditingController(text: _profil.namaKantin);
    _profilLokasiCtrl = TextEditingController(text: _profil.lokasiKampus);
    _profilAlamatCtrl = TextEditingController(text: _profil.alamat);
    _profilSloganCtrl = TextEditingController(text: _profil.slogan);
    _profilPemilikCtrl = TextEditingController(text: _profil.namaPemilik);
    _muatSemuaData();
  }

  @override
  void dispose() {
    _manualNominalController.dispose();
    _nimController.dispose();
    _uangTunaiController.dispose();
    _profilNamaCtrl.dispose();
    _profilLokasiCtrl.dispose();
    _profilAlamatCtrl.dispose();
    _profilSloganCtrl.dispose();
    _profilPemilikCtrl.dispose();
    super.dispose();
  }

  void _sinkronkanControllerProfil() {
    _profilNamaCtrl.text = _profil.namaKantin;
    _profilLokasiCtrl.text = _profil.lokasiKampus;
    _profilAlamatCtrl.text = _profil.alamat;
    _profilSloganCtrl.text = _profil.slogan;
    _profilPemilikCtrl.text = _profil.namaPemilik;
  }

  List<MenuItem> _menuDefaultAwal() => const [
        MenuItem(
          id: 'm1',
          nama: 'Tusuk Jajanan (Sosis/Bakso)',
          kategori: 'Makanan',
          harga: 1000,
          laris: true,
          imagePath: 'assets/images/menu/tusuk_jajanan.jpg',
        ),
        MenuItem(
          id: 'c1',
          nama: 'Chiki (Taro/Cheetos/dll)',
          kategori: 'Cemilan',
          harga: 2000,
          laris: true,
          imagePath: 'assets/images/menu/chiki.jpg',
        ),
        MenuItem(
          id: 'm2',
          nama: 'Roti Sari Roti',
          kategori: 'Makanan',
          harga: 5000,
          laris: true,
          imagePath: 'assets/images/menu/roti_sari_roti.jpg',
        ),
        MenuItem(
          id: 'c2',
          nama: 'Beng-Beng / Cokelat',
          kategori: 'Cemilan',
          harga: 2000,
          laris: true,
          imagePath: 'assets/images/menu/beng_beng.jpg',
        ),
        MenuItem(
          id: 'm3',
          nama: 'Pop Mie Cup',
          kategori: 'Makanan',
          harga: 5000,
          laris: true,
          imagePath: 'assets/images/menu/pop_mie.jpg',
        ),
        MenuItem(
          id: 'm4',
          nama: 'Mie Instan (Goreng/Kuah)',
          kategori: 'Makanan',
          harga: 3500,
          imagePath: 'assets/images/menu/mie_instan.jpg',
        ),
        MenuItem(
          id: 'm5',
          nama: 'Gorengan (Tempe/Tahu/Bakwan)',
          kategori: 'Makanan',
          harga: 1000,
          laris: true,
          imagePath: 'assets/images/menu/gorengan.jpg',
        ),
        MenuItem(
          id: 'd1',
          nama: 'Kopi Sachet (Kapal Api/Good Day)',
          kategori: 'Minuman',
          harga: 3000,
          laris: true,
          imagePath: 'assets/images/menu/kopi_sachet.jpg',
        ),
        MenuItem(
          id: 'd2',
          nama: 'Nutrisari / Marimas / Pop Ice',
          kategori: 'Minuman',
          harga: 2000,
          laris: true,
          imagePath: 'assets/images/menu/nutrisari_popice.jpg',
        ),
        MenuItem(
          id: 'd3',
          nama: 'Susu Sachet (Frisian Flag/Milo)',
          kategori: 'Minuman',
          harga: 3000,
          imagePath: 'assets/images/menu/susu_sachet.jpg',
        ),
        MenuItem(
          id: 'd4',
          nama: 'Teh Gelas / Air Mineral',
          kategori: 'Minuman',
          harga: 1000,
          imagePath: 'assets/images/menu/teh_air_mineral.jpg',
        ),
      ];

  Future<void> _muatSemuaData() async {
    final prefs = await SharedPreferences.getInstance();

    final profilStr = prefs.getString(_keyProfil);
    if (profilStr != null) {
      try {
        _profil = ProfilToko.fromJson(
            jsonDecode(profilStr) as Map<String, dynamic>);
      } catch (_) {
        _profil = ProfilToko.defaultProfil();
      }
    }
    _sinkronkanControllerProfil();

    final menuStr = prefs.getString(_keyMenu);
    if (menuStr != null) {
      try {
        final list = jsonDecode(menuStr) as List<dynamic>;
        _daftarMenu = list
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _daftarMenu = List<MenuItem>.from(_menuDefaultAwal());
      }
    } else {
      _daftarMenu = List<MenuItem>.from(_menuDefaultAwal());
      await _simpanMenuKeDisk();
    }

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
      setState(() => _sedangMemuat = false);
    }
  }

  Future<void> _simpanMenuKeDisk() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _keyMenu, jsonEncode(_daftarMenu.map((e) => e.toJson()).toList()));
  }

  Future<void> _simpanTransaksiKeDisk() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTransaksi,
        jsonEncode(_riwayatTransaksi.map((e) => e.toJson()).toList()));
  }

  Future<void> _simpanProfilKeDisk(ProfilToko profilBaru) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfil, jsonEncode(profilBaru.toJson()));
    setState(() {
      _profil = profilBaru;
    });
  }

  Future<void> _pulihkanMenuTemplate() async {
    setState(() {
      _daftarMenu = List<MenuItem>.from(_menuDefaultAwal());
      _keranjang.clear();
      _manualNominalController.clear();
    });
    await _simpanMenuKeDisk();
    _tampilkanNotif('11 menu & template foto berhasil dipulihkan!');
  }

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
  // CRUD MENU
  // ==========================================================================

  Future<void> _tambahAtauEditMenu(MenuItem itemBaru,
      {bool isEdit = false}) async {
    setState(() {
      if (isEdit) {
        final idx = _daftarMenu.indexWhere((m) => m.id == itemBaru.id);
        if (idx != -1) _daftarMenu[idx] = itemBaru;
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
  // KERANJANG & LOGIKA PERCABANGAN UTS (TAMPILAN CLEAN TANPA KODE BOCOR)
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

  bool get _isNimValid {
    if (!_modeMahasiswa) return false;
    final nim = _nimController.text.trim();
    return RegExp(r'^\d{9,12}$').hasMatch(nim);
  }

  ({
    bool statusMahasiswa,
    int totalBelanja,
    double potonganDiskon,
    int totalAkhir,
    String labelPromo,
    String detailLogikaUts,
  }) _hitungTagihanKasir() {
    final bool statusMahasiswa = _isNimValid;
    final int totalBelanja =
        int.tryParse(_manualNominalController.text.trim()) ?? 0;
    final String metodeBayar = _metodeBayar;

    double potonganDiskon = 0.0;
    String labelPromo = '';
    String detailLogikaUts = '';

    if (statusMahasiswa == true && metodeBayar == 'QRIS') {
      if (totalBelanja > 20000) {
        potonganDiskon = totalBelanja * 0.10;
        labelPromo = 'Promo Mahasiswa QRIS • Diskon 10%';
        detailLogikaUts =
            'Cabang 1 (Nested IF): Mahasiswa + QRIS + Belanja > Rp 20.000 -> Diskon 10%';
      } else {
        potonganDiskon = totalBelanja * 0.05;
        labelPromo = 'Promo Mahasiswa QRIS • Diskon 5%';
        detailLogikaUts =
            'Cabang 1 (Nested ELSE): Mahasiswa + QRIS + Belanja <= Rp 20.000 -> Diskon 5%';
      }
    } else if (statusMahasiswa == true && metodeBayar == 'CASH') {
      if (totalBelanja > 15000) {
        potonganDiskon = 2000.0;
        labelPromo = 'Promo Mahasiswa Tunai • Potongan Rp 2.000';
        detailLogikaUts =
            'Cabang 2 (ELIF): Mahasiswa + CASH + Belanja > Rp 15.000 -> Diskon Flat Rp 2.000';
      } else {
        potonganDiskon = 0.0;
        labelPromo = 'Mahasiswa Tunai • Min. belanja > Rp 15.000 untuk diskon';
        detailLogikaUts =
            'Cabang 2 (ELIF): Mahasiswa + CASH + Belanja <= Rp 15.000 -> Diskon Rp 0';
      }
    } else {
      potonganDiskon = 0.0;
      labelPromo = _modeMahasiswa
          ? 'Masukkan 9–12 digit NIM untuk mengaktifkan diskon mahasiswa'
          : 'Tarif Reguler (Pelanggan Umum)';
      detailLogikaUts =
          'Cabang 3 (ELSE): Pembeli Umum / NIM tidak valid -> Diskon 0%';
    }

    int totalAkhir = (totalBelanja - potonganDiskon).round();
    if (totalAkhir < 0) totalAkhir = 0;

    return (
      statusMahasiswa: statusMahasiswa,
      totalBelanja: totalBelanja,
      potonganDiskon: potonganDiskon,
      totalAkhir: totalAkhir,
      labelPromo: labelPromo,
      detailLogikaUts: detailLogikaUts,
    );
  }

  Future<void> _simpanTransaksiBaru() async {
    final hasil = _hitungTagihanKasir();
    if (hasil.totalBelanja <= 0) {
      _tampilkanNotif('Pilih menu atau isi nominal belanja terlebih dahulu.',
          isError: true);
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
        nama: 'Pesanan Manual',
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
      keteranganPromo: hasil.labelPromo,
      items: daftarItem,
    );

    setState(() {
      _riwayatTransaksi.insert(0, trxBaru);
      _keranjang.clear();
      _manualNominalController.clear();
      _uangTunaiController.clear();
    });

    await _simpanTransaksiKeDisk();
    _tampilkanNotif(
        'Transaksi ${trxBaru.id} tersimpan (${formatRupiah(trxBaru.totalAkhir)})');
  }

  Future<void> _hapusTransaksi(String id) async {
    setState(() {
      _riwayatTransaksi.removeWhere((t) => t.id == id);
    });
    await _simpanTransaksiKeDisk();
  }

  void _tampilkanNotif(String pesan, {bool isError = false}) {
    if (!mounted) return;
    final pal = AppPalette(widget.isDarkMode);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: isError ? Colors.redAccent : pal.gold,
        content: Text(
          pesan,
          style: TextStyle(
            color: isError ? Colors.white : pal.onGold,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // MODAL TAMBAH / EDIT MENU + FOTO GALERI HP + TEMPLATE FOTO BAWAAN
  // ==========================================================================

  Future<void> _bukaFormMenu({MenuItem? menuEdit}) async {
    final pal = AppPalette(widget.isDarkMode);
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
      backgroundColor: pal.card,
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

            final bool fotoIsAsset =
                !hapusFoto && isAssetPath(pathFotoSementara);
            final bool fotoIsFile = !hapusFoto &&
                !fotoIsAsset &&
                pathFotoSementara != null &&
                pathFotoSementara!.isNotEmpty &&
                File(pathFotoSementara!).existsSync();
            final bool adaFotoValid = fotoIsAsset || fotoIsFile;

            Widget buildPreviewImage() {
              if (fotoIsAsset) {
                return Image.asset(
                  pathFotoSementara!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        ikonKategori(kategoriTerpilih),
                        size: 38,
                        color: warnaKategori(kategoriTerpilih),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'File template belum diunggah ke assets/',
                        style: TextStyle(
                            color: pal.textSecondary, fontSize: 11.5),
                      ),
                    ],
                  ),
                );
              }
              return Image.file(
                File(pathFotoSementara!),
                fit: BoxFit.cover,
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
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
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: pal.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Text(
                      menuEdit == null ? 'Tambah Menu Baru' : 'Edit Data Menu',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: pal.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: pilihDariGaleri,
                      child: Container(
                        height: 155,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: pal.cardAlt,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: pal.gold.withOpacity(0.45)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: adaFotoValid
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    buildPreviewImage(),
                                    Positioned(
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.black87,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.photo_library_rounded,
                                                size: 14, color: pal.gold),
                                            const SizedBox(width: 6),
                                            const Text(
                                              'Ganti Foto',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_rounded,
                                        size: 42, color: pal.gold),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Pilih Foto dari Galeri HP',
                                      style: TextStyle(
                                        color: pal.textPrimary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Atau pilih template foto di bawah',
                                      style: TextStyle(
                                          color: pal.textSecondary,
                                          fontSize: 11),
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
                    const SizedBox(height: 10),
                    Text(
                      'Template Foto Bawaan',
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 78,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: kTemplateFotoMenu.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final tpl = kTemplateFotoMenu[idx];
                          final terpilih =
                              !hapusFoto && pathFotoSementara == tpl.path;
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                pathFotoSementara = tpl.path;
                                hapusFoto = false;
                              });
                            },
                            child: Container(
                              width: 72,
                              decoration: BoxDecoration(
                                color: pal.cardAlt,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: terpilih ? pal.gold : pal.border,
                                  width: terpilih ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(10),
                                      ),
                                      child: Image.asset(
                                        tpl.path,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Center(
                                          child: Icon(
                                            ikonKategori(tpl.kategori),
                                            size: 20,
                                            color: warnaKategori(tpl.kategori),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 3, vertical: 3),
                                    child: Text(
                                      tpl.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: terpilih
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: terpilih
                                            ? pal.gold
                                            : pal.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: namaCtrl,
                      decoration: _dekorasiInput(pal, 'Nama Menu',
                          hint: 'Misal: Sosis Bakar Jumbo'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration:
                          _dekorasiInput(pal, 'Harga Jual', prefix: 'Rp '),
                    ),
                    const SizedBox(height: 14),
                    Text('Kategori Menu',
                        style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Makanan', 'Minuman', 'Cemilan'].map((kat) {
                        final dipilih = kategoriTerpilih == kat;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: kat != 'Cemilan' ? 8 : 0),
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => kategoriTerpilih = kat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: dipilih ? pal.gold : pal.cardAlt,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: dipilih ? pal.gold : pal.border,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    kat,
                                    style: TextStyle(
                                      color: dipilih
                                          ? pal.onGold
                                          : pal.textSecondary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: pal.gold,
                      title: Text('Tandai sebagai Menu Terlaris',
                          style:
                              TextStyle(fontSize: 13, color: pal.textPrimary)),
                      value: isLaris,
                      onChanged: (val) => setModalState(() => isLaris = val),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pal.gold,
                          foregroundColor: pal.onGold,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () async {
                          final nama = namaCtrl.text.trim();
                          final harga =
                              int.tryParse(hargaCtrl.text.trim()) ?? 0;
                          if (nama.isEmpty || harga <= 0) {
                            _tampilkanNotif(
                                'Nama menu dan harga wajib diisi dengan benar.',
                                isError: true);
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
                          _tampilkanNotif(menuEdit == null
                              ? 'Menu baru berhasil ditambahkan'
                              : 'Perubahan menu disimpan');
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          menuEdit == null
                              ? 'Simpan Menu Baru'
                              : 'Simpan Perubahan',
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

  InputDecoration _dekorasiInput(
    AppPalette pal,
    String label, {
    String? hint,
    String? prefix,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: pal.cardAlt,
      labelStyle: TextStyle(color: pal.textSecondary, fontSize: 13),
      hintStyle: TextStyle(color: pal.textSecondary.withOpacity(0.7)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: pal.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: pal.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: pal.gold, width: 1.5),
      ),
    );
  }

  // ==========================================================================
  // BUILD UTAMA & CUSTOM ANIMATED BOTTOM NAVBAR (6 MENU LEGA & ESTETIK)
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final pal = AppPalette(widget.isDarkMode);

    if (_sedangMemuat) {
      return Scaffold(
        backgroundColor: pal.bg,
        body: Center(child: CircularProgressIndicator(color: pal.gold)),
      );
    }

    final List<Widget> halaman = [
      _buildTabHome(pal),
      _buildTabMenu(pal),
      _buildTabPesanan(pal),
      _buildTabTransaksi(pal),
      _buildTabRekapan(pal),
      _buildTabProfil(pal),
    ];

    return Scaffold(
      backgroundColor: pal.bg,
      appBar: AppBar(
        backgroundColor: pal.bg,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: pal.gold,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(Icons.storefront_rounded,
                  color: pal.onGold, size: 19),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _profil.namaKantin,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: pal.textPrimary,
                    ),
                  ),
                  Text(
                    _profil.lokasiKampus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: pal.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => widget.onToggleTheme(!widget.isDarkMode),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: pal.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pal.border),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(
                    widget.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    key: ValueKey(widget.isDarkMode),
                    color: pal.gold,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.018),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_tabIndex),
          child: halaman[_tabIndex],
        ),
      ),
      bottomNavigationBar: _buildEstetikNavbar(pal),
    );
  }

  Widget _buildEstetikNavbar(AppPalette pal) {
    final items = [
      (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
      (
        icon: Icons.restaurant_menu_outlined,
        activeIcon: Icons.restaurant_menu_rounded,
        label: 'Menu'
      ),
      (
        icon: Icons.point_of_sale_outlined,
        activeIcon: Icons.point_of_sale_rounded,
        label: 'Pesanan'
      ),
      (
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: 'Transaksi'
      ),
      (
        icon: Icons.bar_chart_outlined,
        activeIcon: Icons.bar_chart_rounded,
        label: 'Rekapan'
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil'
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: pal.navBg,
        border: Border(top: BorderSide(color: pal.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(pal.isDark ? 0.35 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(items.length, (idx) {
              final item = items[idx];
              final aktif = _tabIndex == idx;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tabIndex = idx),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: aktif ? 13 : 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: aktif ? pal.goldSoft : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedScale(
                              scale: aktif ? 1.12 : 1.0,
                              duration: const Duration(milliseconds: 220),
                              child: Icon(
                                aktif ? item.activeIcon : item.icon,
                                size: 24,
                                color: aktif ? pal.gold : pal.textSecondary,
                              ),
                            ),
                            if (idx == 2 && _totalItemKeranjang > 0)
                              Positioned(
                                right: -7,
                                top: -5,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: pal.gold,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$_totalItemKeranjang',
                                    style: TextStyle(
                                      color: pal.onGold,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                          color: aktif ? pal.gold : pal.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // TAB 1: HOME
  // ==========================================================================

  Widget _buildTabHome(AppPalette pal) {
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: pal.gold.withOpacity(0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pal.goldSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'KASIR DIGITAL KAMPUS',
                    style: TextStyle(
                      color: pal.gold,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _profil.slogan,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: pal.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _profil.alamat,
                  style: TextStyle(color: pal.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pal.gold,
                          foregroundColor: pal.onGold,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13)),
                        ),
                        onPressed: () => setState(() => _tabIndex = 2),
                        icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                        label: const Text('Buka Kasir',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pal.gold,
                          side: BorderSide(color: pal.gold),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13)),
                        ),
                        onPressed: () => _bukaFormMenu(),
                        icon: const Icon(Icons.add_photo_alternate_rounded,
                            size: 18),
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
          Row(
            children: [
              Expanded(
                child: _kartuStatistik(
                  pal: pal,
                  judul: 'Omzet Hari Ini',
                  nilaiWidget: AnimatedRupiahText(
                    nilai: omzetHariIni,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: pal.textPrimary,
                    ),
                  ),
                  ikon: Icons.payments_rounded,
                  warna: pal.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kartuStatistik(
                  pal: pal,
                  judul: 'Transaksi Hari Ini',
                  nilaiWidget: Text(
                    '$jumlahTrxHariIni Struk',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: pal.textPrimary,
                    ),
                  ),
                  ikon: Icons.receipt_long_rounded,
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
                  pal: pal,
                  judul: 'Katalog Menu',
                  nilaiWidget: Text(
                    '${_daftarMenu.length} Item',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: pal.textPrimary,
                    ),
                  ),
                  ikon: Icons.restaurant_menu_rounded,
                  warna: const Color(0xFF29B6F6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kartuStatistik(
                  pal: pal,
                  judul: 'Total Riwayat',
                  nilaiWidget: Text(
                    '${_riwayatTransaksi.length} Transaksi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: pal.textPrimary,
                    ),
                  ),
                  ikon: Icons.history_rounded,
                  warna: const Color(0xFFE06D3B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menu Terlaris',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: pal.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _tabIndex = 1),
                child: Text('Lihat Semua',
                    style: TextStyle(
                        color: pal.gold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (menuLaris.isEmpty)
            Text('Belum ada menu terlaris.',
                style: TextStyle(color: pal.textSecondary, fontSize: 12))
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
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: pal.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: qty > 0 ? pal.gold : pal.border,
                      width: qty > 0 ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15)),
                          child: bangunFotoMenu(item, pal),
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
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: pal.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formatRupiah(item.harga),
                                  style: TextStyle(
                                    color: pal.gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    _tambahKeKeranjang(item);
                                    _tampilkanNotif(
                                        '+1 ${item.nama} masuk keranjang');
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: pal.gold,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      qty > 0 ? '+ ($qty)' : '+ Order',
                                      style: TextStyle(
                                        color: pal.onGold,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10.5,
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
    required AppPalette pal,
    required String judul,
    required Widget nilaiWidget,
    required IconData ikon,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: warna.withOpacity(0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(ikon, color: warna, size: 18),
          ),
          const SizedBox(height: 10),
          Text(judul,
              style: TextStyle(color: pal.textSecondary, fontSize: 11.5)),
          const SizedBox(height: 3),
          nilaiWidget,
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 2: MENU (KATALOG + CRUD + TEMPLATE FOTO + UPLOAD GALERI HP)
  // ==========================================================================

  Widget _buildTabMenu(AppPalette pal) {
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
        backgroundColor: pal.gold,
        foregroundColor: pal.onGold,
        onPressed: () => _bukaFormMenu(),
        icon: const Icon(Icons.add_photo_alternate_rounded),
        label: const Text('Menu Baru',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _cariMenuKeyword = val),
                  style: TextStyle(color: pal.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Cari nama menu...',
                    hintStyle: TextStyle(color: pal.textSecondary),
                    prefixIcon: Icon(Icons.search_rounded, color: pal.gold),
                    filled: true,
                    fillColor: pal.card,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: pal.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: pal.border),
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
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _filterKategoriMenu = kat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 8),
                            decoration: BoxDecoration(
                              color: aktif ? pal.gold : pal.card,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: aktif ? pal.gold : pal.border),
                            ),
                            child: Text(
                              kat,
                              style: TextStyle(
                                color:
                                    aktif ? pal.onGold : pal.textSecondary,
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
              ],
            ),
          ),
          Expanded(
            child: listTersaring.isEmpty
                ? Center(
                    child: Text('Menu tidak ditemukan.',
                        style: TextStyle(color: pal.textSecondary)),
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

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          color: pal.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: qty > 0 ? pal.gold : pal.border,
                            width: qty > 0 ? 1.5 : 1,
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
                                        top: Radius.circular(15)),
                                    child: bangunFotoMenu(item, pal),
                                  ),
                                  Positioned(
                                    top: 7,
                                    right: 7,
                                    child: Row(
                                      children: [
                                        _tombolIkonKecil(
                                          ikon: Icons.edit_rounded,
                                          warna: const Color(0xFFD4AF37),
                                          onTap: () =>
                                              _bukaFormMenu(menuEdit: item),
                                        ),
                                        const SizedBox(width: 5),
                                        _tombolIkonKecil(
                                          ikon: Icons.delete_rounded,
                                          warna: Colors.redAccent,
                                          onTap: () =>
                                              _konfirmasiHapusMenu(pal, item),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (item.laris)
                                    Positioned(
                                      top: 7,
                                      left: 7,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: pal.gold,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'LARIS',
                                          style: TextStyle(
                                            color: pal.onGold,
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
                                    style: TextStyle(
                                        color: pal.textSecondary,
                                        fontSize: 10.5),
                                  ),
                                  Text(
                                    item.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                      color: pal.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formatRupiah(item.harga),
                                        style: TextStyle(
                                          color: pal.gold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (qty == 0)
                                        GestureDetector(
                                          onTap: () => _tambahKeKeranjang(item),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 9, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: pal.gold,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '+ Tambah',
                                              style: TextStyle(
                                                color: pal.onGold,
                                                fontSize: 10.5,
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
                                                  Icons.remove_circle_rounded,
                                                  color: Colors.redAccent,
                                                  size: 20),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              child: Text(
                                                '$qty',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                  color: pal.textPrimary,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  _tambahKeKeranjang(item),
                                              child: Icon(
                                                  Icons.add_circle_rounded,
                                                  color: pal.gold,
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
        padding: const EdgeInsets.all(5.5),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.75),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(ikon, size: 14, color: warna),
      ),
    );
  }

  void _konfirmasiHapusMenu(AppPalette pal, MenuItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: pal.card,
        title: Text('Hapus Menu?', style: TextStyle(color: pal.textPrimary)),
        content: Text(
          'Yakin ingin menghapus "${item.nama}" dari katalog?',
          style: TextStyle(color: pal.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: pal.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              await _hapusMenu(item);
              _tampilkanNotif('Menu dihapus');
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _konfirmasiPulihkanMenu(AppPalette pal) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: pal.card,
        title: Text('Pulihkan Menu Template?',
            style: TextStyle(color: pal.textPrimary)),
        content: Text(
          'Daftar menu akan dikembalikan ke 11 menu awal lengkap dengan template fotonya. Riwayat transaksi dan profil kantin tetap aman.',
          style: TextStyle(color: pal.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: pal.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pal.gold,
              foregroundColor: pal.onGold,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _pulihkanMenuTemplate();
            },
            child: const Text('Pulihkan',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 3: PESANAN / KASIR
  // ==========================================================================

  Widget _buildTabPesanan(AppPalette pal) {
    final hasil = _hitungTagihanKasir();
    final int uangDiterima =
        int.tryParse(_uangTunaiController.text.trim()) ?? 0;
    final int kembalian = uangDiterima - hasil.totalAkhir;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rincian Pesanan Aktif',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: pal.textPrimary,
                ),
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
          const SizedBox(height: 6),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: _keranjang.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: pal.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shopping_bag_outlined,
                            color: pal.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Pilih item dari katalog menu atau masukkan total belanja langsung di bawah.',
                            style: TextStyle(
                                color: pal.textSecondary, fontSize: 12),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _tabIndex = 1),
                          child: Text('Pilih Menu',
                              style: TextStyle(
                                  color: pal.gold,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pal.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: pal.border),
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
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                            color: pal.textPrimary)),
                                    Text(
                                        '${formatRupiah(item.harga)} x ${entry.value}',
                                        style: TextStyle(
                                            color: pal.textSecondary,
                                            fontSize: 11.5)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline,
                                    color: Colors.redAccent, size: 20),
                                onPressed: () => _kurangiDariKeranjang(item),
                              ),
                              Text('${entry.value}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: pal.textPrimary)),
                              IconButton(
                                icon: Icon(Icons.add_circle_rounded,
                                    color: pal.gold, size: 20),
                                onPressed: () => _tambahKeKeranjang(item),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _manualNominalController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            style: TextStyle(
                color: pal.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15),
            decoration: _dekorasiInput(
              pal,
              'Total Belanja (Rupiah)',
              hint: '0',
              prefix: 'Rp ',
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isNimValid ? pal.gold.withOpacity(0.55) : pal.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kategori Pelanggan',
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _modeMahasiswa = true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: _modeMahasiswa ? pal.gold : pal.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: _modeMahasiswa ? pal.gold : pal.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.school_rounded,
                                size: 17,
                                color: _modeMahasiswa
                                    ? pal.onGold
                                    : pal.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Mahasiswa UIN',
                                style: TextStyle(
                                  color: _modeMahasiswa
                                      ? pal.onGold
                                      : pal.textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _modeMahasiswa = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: !_modeMahasiswa ? pal.gold : pal.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: !_modeMahasiswa ? pal.gold : pal.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                size: 17,
                                color: !_modeMahasiswa
                                    ? pal.onGold
                                    : pal.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Pembeli Umum',
                                style: TextStyle(
                                  color: !_modeMahasiswa
                                      ? pal.onGold
                                      : pal.textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: _modeMahasiswa
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _nimController,
                                keyboardType: TextInputType.number,
                                maxLength: 12,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                                decoration: _dekorasiInput(
                                  pal,
                                  'Nomor Induk Mahasiswa (NIM)',
                                  hint: 'Contoh: 7310260035',
                                  prefixIcon: Icon(Icons.badge_outlined,
                                      color: pal.gold),
                                  suffixIcon: Icon(
                                    _isNimValid
                                        ? Icons.verified_rounded
                                        : Icons.info_outline_rounded,
                                    color: _isNimValid
                                        ? const Color(0xFF4CAF50)
                                        : Colors.orangeAccent,
                                  ),
                                ).copyWith(counterText: ''),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _isNimValid
                                          ? 'NIM Terverifikasi • Diskon Mahasiswa Aktif'
                                          : 'Isi 9–12 digit NIM untuk diskon mahasiswa',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: _isNimValid
                                            ? const Color(0xFF4CAF50)
                                            : Colors.orangeAccent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => setState(() =>
                                        _nimController.text = '7310260035'),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 9, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: pal.goldSoft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Isi 7310260035',
                                        style: TextStyle(
                                          color: pal.gold,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            'Pelanggan umum dikenakan harga normal tanpa potongan diskon.',
                            style: TextStyle(
                                color: pal.textSecondary, fontSize: 12),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: ['QRIS', 'CASH'].map((metode) {
              final aktif = _metodeBayar == metode;
              final labelTampil = metode == 'CASH' ? 'Tunai (Cash)' : 'QRIS';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: metode == 'QRIS' ? 8 : 0),
                  child: GestureDetector(
                    onTap: () => setState(() => _metodeBayar = metode),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: aktif ? pal.gold : pal.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: aktif ? pal.gold : pal.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            metode == 'QRIS'
                                ? Icons.qr_code_scanner_rounded
                                : Icons.payments_rounded,
                            size: 18,
                            color: aktif ? pal.onGold : pal.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            labelTampil,
                            style: TextStyle(
                              color: aktif ? pal.onGold : pal.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: pal.gold.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_offer_rounded, size: 15, color: pal.gold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        hasil.labelPromo,
                        style: TextStyle(
                          color: pal.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _tampilkanInfoLogikaUts(
                          pal, hasil.detailLogikaUts),
                      child: Icon(Icons.info_outline_rounded,
                          size: 17, color: pal.textSecondary),
                    ),
                  ],
                ),
                Divider(color: pal.border, height: 20),
                _barisRingkasan(
                    pal, 'Subtotal Belanja', formatRupiah(hasil.totalBelanja)),
                _barisRingkasan(pal, 'Potongan Diskon',
                    '- ${formatRupiah(hasil.potonganDiskon.round())}'),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Tagihan',
                      style: TextStyle(
                        color: pal.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    AnimatedRupiahText(
                      nilai: hasil.totalAkhir,
                      style: TextStyle(
                        color: pal.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 240),
            crossFadeState: hasil.totalAkhir <= 0
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: const SizedBox.shrink(),
            secondChild: _metodeBayar == 'QRIS'
                ? Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pal.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: pal.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.qr_code_2_rounded,
                              size: 56, color: Colors.black87),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'QRIS ${_profil.namaKantin}',
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Silakan scan & bayar sesuai nominal ${formatRupiah(hasil.totalAkhir)}',
                                style: TextStyle(
                                    color: pal.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      TextField(
                        controller: _uangTunaiController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: pal.textPrimary),
                        decoration: _dekorasiInput(
                          pal,
                          'Uang Tunai Diterima (Hitung Kembalian)',
                          prefix: 'Rp ',
                        ),
                      ),
                      if (uangDiterima > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _barisRingkasan(
                            pal,
                            kembalian >= 0 ? 'Kembalian Tunai' : 'Kurang Bayar',
                            formatRupiah(kembalian.abs()),
                            tebal: true,
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: pal.gold,
                foregroundColor: pal.onGold,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _simpanTransaksiBaru,
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(
                'Selesaikan Transaksi (${formatRupiah(hasil.totalAkhir)})',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _tampilkanInfoLogikaUts(AppPalette pal, String detail) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: pal.card,
        title: Text('Aturan Diskon Sistem',
            style: TextStyle(color: pal.textPrimary, fontSize: 16)),
        content: Text(detail,
            style: TextStyle(color: pal.textSecondary, fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup', style: TextStyle(color: pal.gold)),
          ),
        ],
      ),
    );
  }

  Widget _barisRingkasan(AppPalette pal, String label, String nilai,
      {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: tebal ? pal.textPrimary : pal.textSecondary,
              fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              fontSize: tebal ? 14 : 12.5,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              color: tebal ? pal.gold : pal.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: tebal ? 15 : 12.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 4: TRANSAKSI
  // ==========================================================================

  Widget _buildTabTransaksi(AppPalette pal) {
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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: ['Semua', 'Hari Ini', 'Bulan Ini'].map((label) {
              final aktif = _filterWaktuTransaksi == label;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _filterWaktuTransaksi = label),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: aktif ? pal.gold : pal.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: aktif ? pal.gold : pal.border),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: aktif ? pal.onGold : pal.textSecondary,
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
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada riwayat transaksi.',
                    style: TextStyle(color: pal.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final trx = filtered[index];
                    return Card(
                      color: pal.card,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: pal.border),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        onTap: () => _tampilkanDetailStruk(pal, trx),
                        leading: CircleAvatar(
                          backgroundColor: pal.goldSoft,
                          child: Icon(
                            trx.metodeBayar == 'QRIS'
                                ? Icons.qr_code_rounded
                                : Icons.payments_rounded,
                            color: pal.gold,
                            size: 20,
                          ),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(trx.id,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: pal.textPrimary)),
                            Text(
                              formatRupiah(trx.totalAkhir),
                              style: TextStyle(
                                color: pal.gold,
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
                              '${formatTanggal(trx.waktu)} • ${formatJam(trx.waktu)} • ${trx.metodeBayar == 'CASH' ? 'Tunai' : 'QRIS'}',
                              style: TextStyle(
                                  color: pal.textSecondary, fontSize: 11.5),
                            ),
                            Text(
                              trx.statusMahasiswa
                                  ? 'Mahasiswa (${trx.nimMahasiswa}) • Hemat ${formatRupiah(trx.potonganDiskon.round())}'
                                  : 'Pelanggan Umum • Harga Normal',
                              style: TextStyle(
                                color: trx.statusMahasiswa
                                    ? const Color(0xFF4CAF50)
                                    : pal.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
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

  void _tampilkanDetailStruk(AppPalette pal, TransaksiRecord trx) {
    showModalBottomSheet(
      context: context,
      backgroundColor: pal.card,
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
                style: TextStyle(
                  color: pal.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            Center(
              child: Text(
                '${trx.id} • ${formatTanggal(trx.waktu)} ${formatJam(trx.waktu)}',
                style: TextStyle(color: pal.textSecondary, fontSize: 11.5),
              ),
            ),
            Divider(color: pal.border, height: 22),
            ...trx.items.map((it) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${it.qty}x ${it.nama}',
                          style: TextStyle(
                              fontSize: 12.5, color: pal.textPrimary)),
                      Text(formatRupiah(it.harga * it.qty),
                          style: TextStyle(
                              fontSize: 12.5, color: pal.textPrimary)),
                    ],
                  ),
                )),
            Divider(color: pal.border, height: 20),
            _barisRingkasan(
                pal,
                'Pelanggan',
                trx.statusMahasiswa
                    ? 'Mahasiswa (${trx.nimMahasiswa})'
                    : 'Umum'),
            _barisRingkasan(pal, 'Metode Bayar',
                trx.metodeBayar == 'CASH' ? 'Tunai' : 'QRIS'),
            _barisRingkasan(
                pal, 'Subtotal Belanja', formatRupiah(trx.totalBelanja)),
            _barisRingkasan(pal, 'Potongan Diskon',
                '- ${formatRupiah(trx.potonganDiskon.round())}'),
            _barisRingkasan(
                pal, 'Total Dibayar', formatRupiah(trx.totalAkhir),
                tebal: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: pal.gold,
                  foregroundColor: pal.onGold,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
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

  Widget _buildTabRekapan(AppPalette pal) {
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
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _modeRekapBulanan = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: !_modeRekapBulanan ? pal.gold : pal.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: !_modeRekapBulanan ? pal.gold : pal.border),
                    ),
                    child: Center(
                      child: Text(
                        'Rekapan Harian',
                        style: TextStyle(
                          color: !_modeRekapBulanan
                              ? pal.onGold
                              : pal.textSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _modeRekapBulanan = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: _modeRekapBulanan ? pal.gold : pal.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _modeRekapBulanan ? pal.gold : pal.border),
                    ),
                    child: Center(
                      child: Text(
                        'Rekapan Bulanan',
                        style: TextStyle(
                          color: _modeRekapBulanan
                              ? pal.onGold
                              : pal.textSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: pal.border),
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
                          TextStyle(color: pal.textSecondary, fontSize: 11.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _modeRekapBulanan
                          ? formatBulanTahun(_tanggalRekapDipilih)
                          : formatTanggal(_tanggalRekapDipilih),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: pal.gold,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pal.gold,
                    foregroundColor: pal.onGold,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11)),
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
                  icon: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: const Text('Ganti',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.gold.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PENDAPATAN BERSIH',
                  style: TextStyle(
                    color: pal.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedRupiahText(
                  nilai: pendapatanBersih,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: pal.textPrimary,
                  ),
                ),
                Divider(color: pal.border, height: 22),
                _barisRingkasan(pal, 'Omzet Kotor', formatRupiah(omzetKotor)),
                _barisRingkasan(pal, 'Total Diskon Mahasiswa',
                    '- ${formatRupiah(totalDiskon)}'),
                _barisRingkasan(
                    pal, 'Jumlah Transaksi', '${dataRekap.length} Struk'),
                _barisRingkasan(pal, 'Metode Pembayaran',
                    'QRIS: $jumlahQris | Tunai: $jumlahCash'),
                _barisRingkasan(pal, 'Kategori Pelanggan',
                    '$jumlahMhs Mahasiswa | ${dataRekap.length - jumlahMhs} Umum'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Rincian Produk Terjual',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: pal.textPrimary),
          ),
          const SizedBox(height: 8),
          if (produkTerurut.isEmpty)
            Text(
              'Belum ada penjualan pada periode ini.',
              style: TextStyle(color: pal.textSecondary, fontSize: 12),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: pal.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: pal.border),
              ),
              child: Column(
                children: produkTerurut.map((e) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(e.key,
                              style: TextStyle(
                                  fontSize: 13, color: pal.textPrimary)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: pal.goldSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${e.value} terjual',
                            style: TextStyle(
                              color: pal.gold,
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
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: pal.gold,
                side: BorderSide(color: pal.gold),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final periode = _modeRekapBulanan
                    ? formatBulanTahun(_tanggalRekapDipilih)
                    : formatTanggal(_tanggalRekapDipilih);
                final teksLaporan = '''
*REKAPAN KEUANGAN ${_profil.namaKantin.toUpperCase()}*
Periode: $periode
Total Transaksi: ${dataRekap.length} (QRIS: $jumlahQris, Tunai: $jumlahCash)
Omzet Kotor: ${formatRupiah(omzetKotor)}
Total Diskon: ${formatRupiah(totalDiskon)}
*Pendapatan Bersih: ${formatRupiah(pendapatanBersih)}*
''';
                Clipboard.setData(ClipboardData(text: teksLaporan.trim()));
                _tampilkanNotif('Laporan rekapan disalin! Siap paste ke WA.');
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Salin Laporan ke WhatsApp',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 6: PROFIL, TEMA & PULIHKAN MENU TEMPLATE
  // ==========================================================================

  Widget _buildTabProfil(AppPalette pal) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.gold.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: pal.goldSoft,
                  child: Icon(Icons.storefront_rounded,
                      color: pal.gold, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profil.namaKantin,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: pal.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _profil.lokasiKampus,
                        style:
                            TextStyle(color: pal.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tampilan Aplikasi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: pal.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onToggleTheme(true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: widget.isDarkMode ? pal.gold : pal.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  widget.isDarkMode ? pal.gold : pal.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.dark_mode_rounded,
                                size: 18,
                                color: widget.isDarkMode
                                    ? pal.onGold
                                    : pal.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Dark Mode',
                                style: TextStyle(
                                  color: widget.isDarkMode
                                      ? pal.onGold
                                      : pal.textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onToggleTheme(false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !widget.isDarkMode ? pal.gold : pal.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  !widget.isDarkMode ? pal.gold : pal.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.light_mode_rounded,
                                size: 18,
                                color: !widget.isDarkMode
                                    ? pal.onGold
                                    : pal.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Light Mode',
                                style: TextStyle(
                                  color: !widget.isDarkMode
                                      ? pal.onGold
                                      : pal.textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Menu Template',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: pal.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gunakan tombol ini jika ingin mengembalikan 11 menu awal lengkap dengan foto template bawaan.',
                  style: TextStyle(color: pal.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: pal.gold,
                      side: BorderSide(color: pal.gold),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _konfirmasiPulihkanMenu(pal),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text(
                      'Pulihkan 11 Menu & Foto Template',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: pal.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Identitas Kantin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: pal.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Perubahan otomatis tersimpan permanen di HP.',
                  style: TextStyle(color: pal.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _profilNamaCtrl,
                  style: TextStyle(color: pal.textPrimary),
                  decoration: _dekorasiInput(pal, 'Nama Kantin / Toko'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _profilLokasiCtrl,
                  style: TextStyle(color: pal.textPrimary),
                  decoration: _dekorasiInput(pal, 'Lokasi Kampus (Header)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _profilAlamatCtrl,
                  maxLines: 2,
                  style: TextStyle(color: pal.textPrimary),
                  decoration: _dekorasiInput(pal, 'Alamat Lengkap'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _profilSloganCtrl,
                  style: TextStyle(color: pal.textPrimary),
                  decoration: _dekorasiInput(pal, 'Slogan Utama'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _profilPemilikCtrl,
                  style: TextStyle(color: pal.textPrimary),
                  decoration: _dekorasiInput(pal, 'Pemilik / Pengelola'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pal.gold,
                      foregroundColor: pal.onGold,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final profilBaru = ProfilToko(
                        namaKantin: _profilNamaCtrl.text.trim().isEmpty
                            ? 'Aplikasi Kasir Kantin'
                            : _profilNamaCtrl.text.trim(),
                        lokasiKampus: _profilLokasiCtrl.text.trim(),
                        alamat: _profilAlamatCtrl.text.trim(),
                        slogan: _profilSloganCtrl.text.trim(),
                        namaPemilik: _profilPemilikCtrl.text.trim(),
                      );
                      await _simpanProfilKeDisk(profilBaru);
                      _tampilkanNotif('Profil kantin berhasil diperbarui!');
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text(
                      'Simpan Profil Kantin',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
