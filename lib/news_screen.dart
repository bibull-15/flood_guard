import 'package:flutter/material.dart';

// 1. MODEL & DATA DUMMY BERITA SUMBAR
class NewsModel {
  final String title;
  final String excerpt;
  final String time;
  final String category;
  final String? imageUrl;

  NewsModel({required this.title, required this.excerpt, required this.time, required this.category, this.imageUrl});
}

final List<NewsModel> dummyNews = [
  NewsModel(
    title: 'Debit Air Batang Kuranji Meningkat, Warga Nanggalo Diminta Mengungsi',
    excerpt: 'Hujan lebat sejak sore membuat debit air di Batang Kuranji...',
    time: '1 Jam yang lalu', category: 'Peringatan Dini',
    imageUrl: 'https://images.unsplash.com/photo-1584346853359-29938c5384bc?q=80&w=200&auto=format&fit=crop',
  ),
  NewsModel(
    title: 'Bantuan Logistik Pemprov Sumbar Tiba di Posko Pengungsian Tarusan',
    excerpt: 'BPBD Sumbar mulai menyalurkan ratusan paket sembako...',
    time: '3 Jam yang lalu', category: 'Logistik',
    imageUrl: 'https://images.unsplash.com/photo-1593115057322-e94b77572f20?q=80&w=200&auto=format&fit=crop',
  ),
  NewsModel(
    title: 'Longsor di Jalur Sitinjau Lauik, Akses Padang - Solok Terputus',
    excerpt: 'Material longsor menutup seluruh badan jalan, alat berat sudah...',
    time: '5 Jam yang lalu', category: 'Evakuasi',
  ),
  NewsModel(
    title: 'Tim SAR Padang Lanjutkan Evakuasi Warga Terjebak Banjir di Pessel',
    excerpt: 'Puluhan perahu karet dikerahkan menyisir wilayah Bayang...',
    time: '6 Jam yang lalu', category: 'Evakuasi',
    imageUrl: 'https://images.unsplash.com/photo-1547683905-f686c993aae5?q=80&w=200&auto=format&fit=crop',
  ),
];

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Peringatan Dini', 'Evakuasi', 'Logistik'];

  @override
  Widget build(BuildContext context) {
    final filteredNews = _selectedCategory == 'Semua' ? dummyNews : dummyNews.where((news) => news.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.newspaper, color: Colors.blue),
                  SizedBox(width: 10),
                  Text('Berita Regional Sumbar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 15),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: isSelected ? Colors.blue : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300)),
                        child: Text(category, style: TextStyle(color: isSelected ? Colors.white : Colors.grey.shade700, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              if (_selectedCategory == 'Semua' || _selectedCategory == 'Peringatan Dini')
                Container(
                  height: 200, width: double.infinity, margin: const EdgeInsets.only(bottom: 25),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20), color: Colors.grey.shade800,
                    image: const DecorationImage(image: NetworkImage('https://images.unsplash.com/photo-1547683905-f686c993aae5?q=80&w=600&auto=format&fit=crop'), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5))]
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(5)), child: const Text('BREAKING NEWS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                      const SizedBox(height: 10),
                      const Text('Banjir Bandang Terjang Pesisir Selatan, Ribuan Warga Mengungsi', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1.3)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Row(children: [Icon(Icons.access_time, color: Colors.white70, size: 14), SizedBox(width: 5), Text('15 Menit yang lalu', style: TextStyle(color: Colors.white70, fontSize: 12))]),
                          Icon(Icons.share, color: Colors.white, size: 18),
                        ],
                      )
                    ],
                  ),
                ),

              if (filteredNews.isEmpty)
                const Padding(padding: EdgeInsets.all(20.0), child: Center(child: Text('Tidak ada berita untuk kategori ini.', style: TextStyle(color: Colors.grey))))
              else
                ...filteredNews.map((news) => _buildNewsItem(title: news.title, excerpt: news.excerpt, time: news.time, iconOrImageUrl: news.imageUrl)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewsItem({required String title, required String excerpt, required String time, String? iconOrImageUrl}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100), boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 2))]),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80, width: 80,
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10), image: iconOrImageUrl != null ? DecorationImage(image: NetworkImage(iconOrImageUrl), fit: BoxFit.cover) : null),
            child: iconOrImageUrl == null ? const Icon(Icons.image_not_supported_outlined, color: Colors.grey) : null,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Text(excerpt, style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Row(children: [const Icon(Icons.access_time, color: Colors.grey, size: 12), const SizedBox(width: 4), Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11))])
              ],
            ),
          )
        ],
      ),
    );
  }
}