/// Kampüs içi ulaşım duyurusu modeli.
class Announcement {
  final String id;
  final String title;
  final String body;
  final String dateLabel;
  final String tag; // ÖNEMLİ / DOLUM / YENİ

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.dateLabel,
    required this.tag,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: (json['id'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? 'Duyuru',
      body: (json['body'] as String?)?.trim() ?? '',
      dateLabel: (json['dateLabel'] as String?)?.trim() ?? '',
      tag: (json['tag'] as String?)?.trim() ?? 'BİLGİ',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'dateLabel': dateLabel,
        'tag': tag,
      };
}
