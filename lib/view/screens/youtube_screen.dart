
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:news_app/controller/services/youtube_api_service.dart';
import 'package:news_app/view/widgets/yt_container.dart';
import 'package:shimmer/shimmer.dart';

class YoutubeScreen extends StatefulWidget {
  const YoutubeScreen({super.key});

  @override
  State<YoutubeScreen> createState() => _YoutubeScreenState();
}

class _YoutubeScreenState extends State<YoutubeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool focusSearch = false;
  List<Map<String, String>> list = [];
  bool loading = true;
  final YoutubeApiService _ytService = YoutubeApiService();
  @override
  void initState() {
    super.initState();
    loadTrendingData();
  }

  void loadTrendingData() async {
    try {
      loading = true;
      setState(() {});
      list = await _ytService.getTrendingVideos();
      loading = false;
      setState(() {});
    } catch (e) {
      // log("Error : $e");
    }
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
              controller: _searchController,
              onTap: () {
                setState(() {
                  focusSearch = true;
                });
              },

              onFieldSubmitted: (value) async {
                if (value.isNotEmpty) {
                  list = [];
                  list = await _ytService.searchYoutube(value);
                } else {
                  list = [];
                  loadTrendingData();
                }
                setState(() {});
              },
              onChanged: (value) {
                if (value.isEmpty) {
                  loadTrendingData();
                }
              },
              onTapOutside: (event) {
                setState(() {
                  focusSearch = false;
                });
              },
              showCursor: focusSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Icon(FontAwesomeIcons.youtube, color: Colors.red),
                hintText: "Search Videos....",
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
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: (loading) ? 10 : list.length,
              itemBuilder: (context, index) {
                if (loading) {
                  // log("loading : $loading");
                  return Shimmer.fromColors(
                    baseColor: Colors.blueGrey.shade900,
                    highlightColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        color: Colors.blueGrey.shade900,
                        height: 200,
                        width: double.infinity,
                      ),
                    ),
                  );
                }

                return YtContainer(list: list, initialIndex: index);
              },
            ),
          ),
        ],
      ),
    );
  }
}
