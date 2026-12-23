import '../widgets/foto_menu.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_rupiah.dart';
import '../models/menu_model.dart';
import '../providers/menu_provider.dart';
import '../widgets/hapus_menu_sheet.dart';
import 'menu_form_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  static const _latar = Color(0xFFF6F6F8);

  Future<void> _bukaForm(BuildContext context, {MenuModel? menu}) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MenuFormPage(menu: menu)),
    );
    if (berhasil == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menu berhasil disimpan!')),
      );
    }
  }

  Future<void> _hapus(BuildContext context, MenuModel menu) async {
    final yakin = await tampilkanHapusMenu(context, menu);
    if (yakin != true || !context.mounted) return;

    await context.read<MenuProvider>().hapus(menu.id!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menu berhasil dihapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MenuProvider>();

    return Scaffold(
      backgroundColor: _latar,
      appBar: AppBar(
        backgroundColor: _latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Kelola Menu',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _label('${p.totalMenu} Item Aktif', AppColors.primaryDark),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Kolom cari
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: p.cari,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari nama menu...',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primaryDark),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: _garisCari(Colors.black.withAlpha(15)),
                focusedBorder: _garisCari(AppColors.primary),
              ),
            ),
          ),

          // Filter kategori
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Semua', p.kategoriDipilih == null,
                    () => p.pilihKategori(null)),
                ...p.kategori.map((k) => _chip(k.nama,
                    p.kategoriDipilih == k.id, () => p.pilihKategori(k.id))),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Daftar menu
          Expanded(
            child: p.isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primary))
                : p.menuTampil.isEmpty
                    ? _kosong()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: p.menuTampil.length,
                        itemBuilder: (_, i) =>
                            _kartu(context, p.menuTampil[i]),
                      ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _garisCari(Color warna) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: warna, width: 1.4),
    );
  }

  Widget _label(String teks, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(teks,
          style: TextStyle(
              color: warna, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _kosong() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Icon(Icons.restaurant_menu,
                size: 56, color: AppColors.primary.withAlpha(110)),
            const SizedBox(height: 12),
            const Text('Menu tidak ditemukan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool terpilih, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: terpilih,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        shape: const StadiumBorder(),
        side: BorderSide(
            color: terpilih ? AppColors.primary : Colors.black.withAlpha(20)),
        labelStyle: TextStyle(
            color: terpilih ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600),
        showCheckmark: false,
      ),
    );
  }

  Widget _kartu(BuildContext context, MenuModel m) {
    final habis = m.stokPorsi == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: FotoMenu(path: m.foto, ukuran: 84),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(m.kategoriNama ?? '',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Text(formatRupiah(m.hargaJual),
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark)),
                          _label(
                            habis ? 'Habis' : '${m.stokPorsi} porsi',
                            habis ? AppColors.error : AppColors.primaryDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 22, color: Colors.black.withAlpha(15)),
          Row(
            children: [
              Expanded(
                child: _tombol(
                  Icons.edit_outlined,
                  'Ubah',
                  AppColors.primaryDark,
                  () => _bukaForm(context, menu: m),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tombol(
                  Icons.delete_outline,
                  'Hapus',
                  AppColors.error,
                  () => _hapus(context, m),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tombol(
      IconData ikon, String teks, Color warna, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(ikon, size: 18),
      label: Text(teks, style: const TextStyle(fontWeight: FontWeight.w700)),
      style: TextButton.styleFrom(
        foregroundColor: warna,
        backgroundColor: warna.withAlpha(20),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
//merubah tampilan pada bagian menu