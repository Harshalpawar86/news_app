
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:news_app/controller/services/gemini_service.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class YtNewsPage extends StatefulWidget {
  final List<Map<String, String>> list;
  final int initialIndex;
  const YtNewsPage({super.key, required this.list, required this.initialIndex});

  @override
  State<YtNewsPage> createState() => _YtNewsPageState();
}

class _YtNewsPageState extends State<YtNewsPage> {
  late PageController _pageController;
  List<Map<String, String>> list = [];
  late int _currentIndex;
  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    list = widget.list;
    Size size = MediaQuery.of(context).size;
    double width = size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: GestureDetector(
        onTap: () async {
          await launchUrl(Uri.parse(list[_currentIndex]['link']!));
        },
        child: Container(
          width: width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blueGrey.shade900,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 0),
                color: Colors.blueGrey.shade900,
                spreadRadius: 1,
                blurRadius: 1,
              ),
            ],
          ),
          child: const Text(
            "See Full Video",
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.fade,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: list.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return NewsPage(
            index: index,
            title: list[index]['title']!,
            thumbnail: list[index]['thumbnail']!,
            link: list[index]['link']!,
          );
        },
      ),
    );
  }
}

class NewsPage extends StatefulWidget {
  final int index;
  final String title;
  final String thumbnail;
  final String link;
  const NewsPage({
    super.key,

    required this.index,
    required this.title,
    required this.thumbnail,
    required this.link,
  });

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  late int index;
  late String title;
  late String thumbnail;
  late String link;
  String info = "No Info Available";
  bool loading = true;
  @override
  void initState() {
    super.initState();
    // log("In InitState");
    loading = true;
    setState(() {});
    NewsPage w = widget;

    index = w.index;
    title = w.title;
    thumbnail = w.thumbnail;
    link = w.link;
    loadInfo();
  }

  Future<void> loadInfo() async {
    try {
      if (context.mounted) {
        // log("In loadInfo : $link");
        info = await GeminiService().getInfo(link: link, title: title);
        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      // log("Error : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    double height = size.height;
    double width = size.width;
    return SizedBox(
      height: height,
      width: width,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: index,
                  child: Container(
                    height: height / 2.75,
                    width: width,
                    decoration: BoxDecoration(
                      boxShadow: const [
                        BoxShadow(
                          offset: Offset(0, 1),
                          spreadRadius: 1,
                          blurRadius: 1,
                          color: Colors.black,
                        ),
                      ],
                    ),
                    child: CachedNetworkImage(
                      imageUrl: thumbnail,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      placeholder:
                          (context, url) => Shimmer.fromColors(
                            baseColor: Colors.blueGrey.shade900,
                            highlightColor: Colors.white,
                            child: SizedBox(
                              height: height / 2.75,
                              width: width,
                            ),
                          ),
                      errorWidget:
                          (context, url, error) => const Center(
                            child: Icon(
                              Icons.error,
                              size: 50,
                              color: Colors.red,
                            ),
                          ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(thickness: 2, indent: 3, endIndent: 3),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child:
                  (loading)
                      ? Shimmer.fromColors(
                        baseColor: Colors.blueGrey.shade900,
                        highlightColor: Colors.grey.shade100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(15, (index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6.0),
                              height: 14.0,
                              width: double.infinity,
                              color: Colors.blueGrey.shade900,
                            );
                          }),
                        ),
                      )
                      : Text(
                        info,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
