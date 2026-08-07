import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CraftsmanStoriesScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const CraftsmanStoriesScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<CraftsmanStoriesScreen> createState() => _CraftsmanStoriesScreenState();
}

class _CraftsmanStoriesScreenState extends State<CraftsmanStoriesScreen> {
  // Theme getters
  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  // Mock stories data
  final List<Map<String, dynamic>> _stories = [
    {
      'id': '1',
      'author': 'Mohammed Artisan',
      'authorAr': 'محمد الحرفي',
      'avatar': null,
      'textAr': 'أنهيت للتو طاولة طعام من خشب البلوط لعميل في عمّان ✅',
      'textEn':
          'Just finished a custom oak dining table for a client in Amman ✅',
      'image': null,
      'timeAr': 'منذ ساعتين',
      'timeEn': '2 hours ago',
      'likes': 12,
      'comments': 3,
      'liked': false,
    },
    {
      'id': '2',
      'author': 'Fatima Al-Najjar',
      'authorAr': 'فاطمة النجار',
      'avatar': null,
      'textAr':
          'بدأت مشروعاً جديداً لتصميم خزانة حائطية مودرن. سأشارككم التقدم! 🔨',
      'textEn':
          'Started a new project for a modern wall cabinet. Will share progress! 🔨',
      'image': null,
      'timeAr': 'منذ 5 ساعات',
      'timeEn': '5 hours ago',
      'likes': 8,
      'comments': 2,
      'liked': true,
    },
    {
      'id': '3',
      'author': 'Sara Al-Zahrani',
      'authorAr': 'سارة الزهراني',
      'avatar': null,
      'textAr':
          'تشكيلة جديدة من المجوهرات الفضية مع حجر العقيق. متاحة للطلب الآن! 💍',
      'textEn':
          'New collection of silver jewelry with agate stones. Available for order now! 💍',
      'image': null,
      'timeAr': 'منذ يوم',
      'timeEn': '1 day ago',
      'likes': 25,
      'comments': 7,
      'liked': false,
    },
  ];

  void _postStory() {
    final textController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: dim.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t('انشر تحديثاً', 'Post an Update'),
              style: GoogleFonts.cairo(
                color: text,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: textController,
              maxLines: 4,
              style: TextStyle(color: text),
              decoration: InputDecoration(
                hintText: t('شارك مع متابعيك آخر أعمالك...',
                    'Share your latest work with followers...'),
                hintStyle: TextStyle(color: dim),
                filled: true,
                fillColor: widget.isDarkMode
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Image picker placeholder
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('سيتم فتح اختيار الصور',
                              'Image picker will open')),
                          backgroundColor: accent,
                        ),
                      );
                    },
                    icon: Icon(Icons.image_outlined, color: dim),
                    label: Text(
                      t('إضافة صورة', 'Add Image'),
                      style: TextStyle(color: dim),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (textController.text.trim().isNotEmpty) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(t('تم نشر التحديث ✅', 'Update posted ✅')),
                            backgroundColor: Colors.green,
                          ),
                        );
                        // Optionally add to _stories list
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                t('يرجى كتابة نص', 'Please write some text')),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      t('نشر', 'Post'),
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: null, // shell provides app bar
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _postStory,
          icon: const Icon(Icons.add),
          label: Text(t('قصة جديدة', 'New Story')),
          backgroundColor: accent,
          foregroundColor: Colors.black,
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _stories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              // Story header with "Post a Story" quick button
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _storyCircle(
                      onTap: _postStory,
                      icon: Icons.add,
                      label: t('انشر', 'Post'),
                    ),
                    _storyCircle(
                      onTap: () {},
                      icon: Icons.camera_alt,
                      label: t('صورة', 'Photo'),
                    ),
                    _storyCircle(
                      onTap: () {},
                      icon: Icons.video_camera_back,
                      label: t('فيديو', 'Video'),
                    ),
                  ],
                ),
              );
            }
            final story = _stories[index - 1];
            return _buildStoryCard(story);
          },
        ),
      ),
    );
  }

  Widget _storyCircle({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.1),
              border: Border.all(color: accent, width: 2),
            ),
            child: Icon(icon, color: accent, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: dim,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCard(Map<String, dynamic> story) {
    final author = widget.isArabic ? story['authorAr'] : story['author'];
    final text = widget.isArabic ? story['textAr'] : story['textEn'];
    final time = widget.isArabic ? story['timeAr'] : story['timeEn'];
    final likes = story['likes'];
    final comments = story['comments'];
    final liked = story['liked'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: accent.withValues(alpha: 0.2),
                child: Text(
                  author[0],
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: TextStyle(
                        color: text,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(color: dim, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.more_vert, color: dim, size: 18),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: TextStyle(color: text, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      color: liked ? Colors.redAccent : dim,
                      size: 20,
                    ),
                    onPressed: () {
                      // Toggle like
                      setState(() {
                        story['liked'] = !liked;
                        story['likes'] += liked ? -1 : 1;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    likes.toString(),
                    style: TextStyle(color: dim, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 20,
                    color: dim,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    comments.toString(),
                    style: TextStyle(color: dim, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(t('سيتم فتح التعليقات', 'Comments will open')),
                      backgroundColor: accent,
                    ),
                  );
                },
                child: Text(
                  t('تفاعل', 'Engage'),
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
