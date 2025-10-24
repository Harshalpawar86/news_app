
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:news_app/controller/services/news_api_service.dart';
import 'package:news_app/model/news_model.dart';
import 'package:news_app/view/widgets/news_container.dart';
import 'package:shimmer/shimmer.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State createState() => _MainScreenState();
}

class _MainScreenState extends State {
  final NewsApiService _newsApiService = NewsApiService();
  List<NewsModel> newsList = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  String errorMsg = "";
  int currentPage = 1;

  List<String> categoryList = [
    "General",
    "World",
    "Nation",
    "Business",
    "Technology",
    "Entertainment",
    "Sports",
    "Science",
    "Health",
  ];
  int categorySelected = 0;

  Widget _getCategoryContainer({
    required String category,
    required bool selected,
  }) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Container(
        padding: const EdgeInsets.all(5.0),
        decoration: BoxDecoration(
          color: (selected) ? Colors.blueGrey.shade900 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blueGrey.shade900),
        ),
        child: Text(
          category,
          textAlign: TextAlign.center,
          style: GoogleFonts.merriweather(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: (selected) ? Colors.white : Colors.blueGrey.shade900,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchNews(categoryList[categorySelected]);
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _fetchNews(String category) async {
    setState(() {
      isLoading = true;
      errorMsg = "";
      currentPage = 1;
      newsList = [];
    });

    try {
      final fetchedNews = await _newsApiService.getNewsBycategory(
        category,
        page: currentPage,
      );

      setState(() {
        newsList = fetchedNews;
        isLoading = false;
      });
    } catch (e) {
      // log("Error fetching news: $e");
      setState(() {
        errorMsg = 'Failed to load news. Please try again later.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 50,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categoryList.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    categorySelected = index;
                  });
                  _fetchNews(categoryList[index]);
                },
                child: _getCategoryContainer(
                  category: categoryList[index],
                  selected: (categorySelected == index),
                ),
              );
            },
          ),
        ),
        Divider(thickness: 2, color: Colors.grey, indent: 5, endIndent: 5),
        Expanded(
          child:
              isLoading
                  ? Center(
                    child: CircularProgressIndicator(
                      color: Colors.blueGrey.shade900,
                    ),
                  )
                  : errorMsg.isNotEmpty
                  ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          errorMsg,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed:
                              () => _fetchNews(categoryList[categorySelected]),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                  : newsList.isEmpty
                  ? const Center(child: Text('No news available'))
                  : ListView.builder(
                    shrinkWrap: true,
                    itemCount: newsList.length + (isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < newsList.length) {
                        return NewsContainer(
                          model: newsList[index],
                          tag: index,
                          newsList: newsList,
                        );
                      } else {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Shimmer.fromColors(
                            baseColor: Colors.blueGrey.shade900,
                            highlightColor: Colors.white,
                            child: Container(
                              height: 300,
                              width: double.infinity,
                              color: Colors.blueGrey.shade900,
                            ),
                          ),
                        );
                      }
                    },
                  ),
        ),
      ],
    );
  }
}
