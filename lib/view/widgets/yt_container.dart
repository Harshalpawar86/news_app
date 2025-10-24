import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:news_app/view/screens/yt_news_page.dart';
import 'package:shimmer/shimmer.dart';

class YtContainer extends StatelessWidget {
  final List<Map<String, String>> list;
  final int initialIndex;
  const YtContainer({
    super.key,
    required this.list,
    required this.initialIndex,
  });

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return YtNewsPage(initialIndex: initialIndex, list: list);
            },
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: initialIndex,
                child: Container(
                  width: width,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: list[initialIndex]['thumbnail'] ?? "",
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    placeholder:
                        (context, url) => Shimmer.fromColors(
                          baseColor: Colors.blueGrey.shade900,
                          highlightColor: Colors.white,
                          child: SizedBox(height: 200, width: width),
                        ),
                    errorWidget:
                        (context, url, error) => const Center(
                          child: Icon(Icons.error, size: 50, color: Colors.red),
                        ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  list[initialIndex]['title']!,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
