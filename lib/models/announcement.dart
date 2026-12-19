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
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      dateLabel: json['dateLabel'] as String,
      tag: json['tag'] as String,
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
