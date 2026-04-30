import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:halamadrid/view/home/widgets/home_jersey.dart';
import 'package:halamadrid/view/home/widgets/away_jersey.dart';
import 'package:halamadrid/view/home/widgets/third_jersey.dart';
import 'widgets/category_widget.dart';
import 'widgets/product_grid.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onCartChanged;

  const HomePage({super.key, this.onCartChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color bgBlack = Color(0xFF0D0D0D);
  static const Color accentRed = Color(0xFFC0001A);
  static const Color accentGold = Color(0xFFC8A84B);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color cardDark2 = Color(0xFF222222);

  final TextEditingController searchController = TextEditingController();
  
  late PageController _pageController;
  int _currentPage = 0;
  late Timer _timer;
  final List<String> bannerImages = [
    "assets/images/gem.png",
    "assets/images/bin.png",
    "assets/images/cur.png",
  ];

  String selectedSort = ""; 
  String selectedColor = ""; 
  RangeValues priceRange = const RangeValues(0, 6000);
  String selectedCategory = "All";

  final List<Map<String, dynamic>> allItems = [
    {"image":"assets/images/jersey.webp","title":"Home Jersey","price":2500,"oldPrice":"3000","color":"White","isLatest":true,"category":"Home"},
    {"image":"assets/images/away.webp","title":"Away Jersey","price":2300,"oldPrice":"2500","color":"Black","isLatest":false,"category":"Away"},
    {"image":"assets/images/third.webp","title":"Third Jersey","price":2200,"oldPrice":"2400","color":"Blue","isLatest":true,"category":"Third"},
    {"image":"assets/images/classic.webp","title":"Classic White","price":3000,"oldPrice":"3200","color":"White","isLatest":false,"category":"Home"},
  ];

  List<Map<String, dynamic>> filteredItems = [];

  @override
  void initState() {
    super.initState();
    filteredItems = allItems;
    _pageController = PageController(initialPage: 0);

    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < 2) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void applyFilters() {
    setState(() {
      filteredItems = allItems.where((item) {
        final bool matchesSearch = item["title"].toLowerCase().contains(searchController.text.toLowerCase());
        final bool matchesColor = selectedColor.isEmpty || item["color"] == selectedColor;
        final bool matchesPrice = item["price"] >= priceRange.start && item["price"] <= priceRange.end;
        bool matchesSort = true;
        if (selectedSort == "Latest") matchesSort = item["isLatest"] == true;
        if (selectedSort == "Old") matchesSort = item["isLatest"] == false;

        return matchesSearch && matchesColor && matchesPrice && matchesSort;
      }).toList();
    });
  }

  void openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Filters", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const Divider(color: Colors.white12),
                  const Text("Release", style: TextStyle(color: accentGold)),
                  Row(children: [
                    _chip("Latest", selectedSort, (v) => setModalState(() => selectedSort = v)),
                    _chip("Old", selectedSort, (v) => setModalState(() => selectedSort = v)),
                  ]),
                  const SizedBox(height: 15),
                  const Text("Color", style: TextStyle(color: accentGold)),
                  Row(children: ["White", "Black", "Blue"].map((c) => _chip(c, selectedColor, (v) => setModalState(() => selectedColor = v))).toList()),
                  const SizedBox(height: 15),
                  Text("Price Range: ₹${priceRange.start.round()} - ₹${priceRange.end.round()}", style: const TextStyle(color: accentGold)),
                  RangeSlider(
                    values: priceRange, min: 0, max: 6000,
                    activeColor: accentGold, inactiveColor: Colors.white12,
                    onChanged: (v) => setModalState(() => priceRange = v),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: accentRed, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: () { applyFilters(); Navigator.pop(context); },
                    child: const Text("Apply Filters", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _chip(String label, String group, Function(String) onSelect) {
    bool isSelected = label == group;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (s) => onSelect(s ? label : ""),
        selectedColor: accentGold,
        backgroundColor: cardDark2,
        labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white70),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: cardDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Text("REAL ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const Text("MADRID", style: TextStyle(color: accentGold, fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            Expanded(
              flex: 4,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: cardDark2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (v) => applyFilters(),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: "Search jerseys...",
                    hintStyle: TextStyle(color: Colors.white30),
                    prefixIcon: Icon(Icons.search, size: 18, color: accentGold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 8),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.tune, color: accentGold, size: 24),
              onPressed: openFilterSheet,
            ),
          ],
        ),
      ),
      body: ListView(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF1A0005), accentRed], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(
              children: [
                const Text("Official Real Madrid\nJersey Store", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(color: accentGold, borderRadius: BorderRadius.circular(20)),
                  child: const Text("Shop Now", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          
          Container(
            color: cardDark,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  CategoryWidget(text: "All", selected: selectedCategory == "All", onTap: () {
                    setState(() { selectedCategory = "All"; filteredItems = allItems; });
                  }),
                  CategoryWidget(text: "Home", selected: false, onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeJerseyScreen()));
                  }),
                  CategoryWidget(text: "Away", selected: false, onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AwayJerseyScreen()));
                  }),
                  CategoryWidget(text: "Third", selected: false, onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ThirdJerseyScreen()));
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: bannerImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          image: DecorationImage(
                            image: AssetImage(bannerImages[index]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(bannerImages.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage == index ? 20 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? accentGold : Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: const Text("Popular Jerseys", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),

          const SizedBox(height: 10),
          ProductGrid(
            items: filteredItems.map((item) => item.map((k, v) => MapEntry(k, v.toString()))).toList(),
            onCartChanged: widget.onCartChanged,
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}



