import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:news_app/model/news_model.dart';
import 'package:news_app/view/screens/news_screen.dart';
import 'package:shimmer/shimmer.dart';

class NewsContainer extends StatelessWidget {
  final NewsModel model;
  final int tag;
  final List<NewsModel> newsList;

  const NewsContainer({
    super.key,
    required this.model,
    required this.tag,
    required this.newsList,
  });

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return NewsScreen(newsList: newsList, initialIndex: tag);
              },
            ),
          );
        },
        child: Container(
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black),
          ),
          child: Column(
            children: [
              Hero(
                tag: tag,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: model.imageLink,
                    width: width,
                    height: 200,
                    fit: BoxFit.cover,
                    placeholder:
                        (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.blueGrey.shade900,
                            highlightColor: Colors.white,
                            child: Container(
                              height: 200,
                              width: width,
                              color: Colors.blueGrey.shade900,
                            ),
                          ),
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
                  model.title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  model.description,
                  maxLines: 5,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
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
