class NewsModel {
  String title;
  String link;
  String imageLink;
  String description;
  String publishedAt;
  String sourceName;
  String sourceLink;

  NewsModel({
    required this.imageLink,
    required this.link,
    required this.title,
    required this.description,
    required this.publishedAt,
    required this.sourceLink,
    required this.sourceName,
  });
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'link': link,
      'imageLink': imageLink,
      'description': description,
      'publishedAt': publishedAt,
      'sourceName': sourceName,
      'sourceLink': sourceLink,
    };
  }
}
