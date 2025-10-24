import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:news_app/controller/services/news_api_service.dart';
import 'package:news_app/model/news_model.dart';
import 'package:news_app/view/screens/news_screen.dart';
import 'package:shimmer/shimmer.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State createState() => _SearchScreenState();
}

class _SearchScreenState extends State {
  List<NewsModel> list = [];
  List<NewsModel> filteredList = [];
  final TextEditingController _searchController = TextEditingController();
  bool focusSearch = false;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    _searchNews(null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchNews(String? query) async {
    if (query != null && query.isNotEmpty) {
      list = await NewsApiService().searchNews(query);
    } else {
      list = await NewsApiService().searchNews("Trending In India");
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextFormField(
              onTap: () {
                setState(() {
                  focusSearch = true;
                });
              },
              onFieldSubmitted: (value) async {
                await _searchNews(value.toLowerCase());
              },
              onTapOutside: (event) {
                setState(() {
                  focusSearch = false;
                });
              },
              onChanged: (value) async {
                if (value.isEmpty) {
                  _searchNews(null);
                }
              },
              showCursor: focusSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search news....",
                hintStyle: GoogleFonts.merriweather(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          (isLoading)
              ? Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.blueGrey.shade900,
                  ),
                ),
              )
              : Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount:
                      (filteredList.isEmpty)
                          ? list.length
                          : filteredList.length,
                  itemBuilder: (context, index) {
                    return Hero(
                      transitionOnUserGestures: true,
                      tag: index,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return NewsScreen(
                                  newsList:
                                      (filteredList.isEmpty)
                                          ? list
                                          : filteredList,
                                  initialIndex: index,
                                );
                              },
                            ),
                          );
                        },
                        child: SearchContainer(
                          model:
                              (filteredList.isEmpty)
                                  ? list[index]
                                  : filteredList[index],
                        ),
                      ),
                    );
                  },
                ),
              ),
        ],
      ),
    );
  }
}

class SearchContainer extends StatelessWidget {
  final NewsModel model;
  const SearchContainer({super.key, required this.model});
  String formatTime(String isoDateString) {
    DateTime postDate = DateTime.parse(isoDateString).toLocal();
    Duration diff = DateTime.now().difference(postDate);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    }
    if (diff.inDays < 30) {
      return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() > 1 ? 's' : ''} ago';
    }
    if (diff.inDays < 365) {
      return '${(diff.inDays / 30).floor()} month${(diff.inDays / 30).floor() > 1 ? 's' : ''} ago';
    }

    return '${(diff.inDays / 365).floor()} year${(diff.inDays / 365).floor() > 1 ? 's' : ''} ago';
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 5, left: 10, right: 10),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(11.5),
              ),
              child: Container(
                height: 80,
                width: width / 4.5,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade900,

                  border: Border(right: BorderSide(color: Colors.black)),
                ),
                child: CachedNetworkImage(
                  imageUrl: model.imageLink,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  placeholder:
                      (context, url) => Shimmer.fromColors(
                        baseColor: Colors.blueGrey.shade900,
                        highlightColor: Colors.white,
                        child: SizedBox(height: 80 / 2.75, width: width),
                      ),
                  errorWidget:
                      (context, url, error) => const Center(
                        child: Icon(Icons.error, size: 50, color: Colors.red),
                      ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    model.title,
                    maxLines: 3,
                    style: GoogleFonts.merriweather(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    formatTime(model.publishedAt),
                    maxLines: 3,
                    style: GoogleFonts.merriweather(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
