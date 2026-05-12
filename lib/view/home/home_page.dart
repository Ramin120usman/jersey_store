import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/cart/cart_constants.dart' as HomeColors;
import 'package:halamadrid/view/home/filter_chip.dart';
import 'package:halamadrid/view/home/home_controller.dart';
import 'package:halamadrid/view/home/widgets/home_jersey.dart';
import 'package:halamadrid/view/home/widgets/away_jersey.dart';
import 'package:halamadrid/view/home/widgets/third_jersey.dart';
import 'widgets/category_widget.dart';
import 'widgets/product_grid.dart';
import 'package:halamadrid/view/order_tracking_screen.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onCartChanged;

  const HomePage({super.key, this.onCartChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeController _controller = HomeController();

  late PageController _pageController;
  int _currentPage = 0;
  late Timer _timer;

  final List<String> bannerImages = [
    "assets/images/gem.png",
    "assets/images/bin.png",
    "assets/images/cur.png",
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);

    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < bannerImages.length - 1) {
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
    _controller.dispose();
    super.dispose();
  }

  void applyFilters() {
    setState(() {});
  }

  void openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: HomeColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Filters",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white54),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12),

                  const Text("Release", style: TextStyle(color: HomeColors.accentGold)),
                  Row(
                    children: [
                      FilterChipWidget(
                        label: "Latest",
                        group: _controller.selectedSort,
                        onSelect: (v) => setModalState(() => _controller.selectedSort = v),
                      ),
                      FilterChipWidget(
                        label: "Old",
                        group: _controller.selectedSort,
                        onSelect: (v) => setModalState(() => _controller.selectedSort = v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  const Text("Color", style: TextStyle(color: HomeColors.accentGold)),
                  Row(
                    children: ["White", "Black", "Blue"]
                        .map(
                          (c) => FilterChipWidget(
                            label: c,
                            group: _controller.selectedColor,
                            onSelect: (v) => setModalState(() => _controller.selectedColor = v),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Price Range: ₹${_controller.priceRange.start.round()} - ₹${_controller.priceRange.end.round()}",
                    style: const TextStyle(color: HomeColors.accentGold),
                  ),
                  RangeSlider(
                    values: _controller.priceRange,
                    min: 0,
                    max: 6000,
                    activeColor: HomeColors.accentGold,
                    inactiveColor: Colors.white12,
                    onChanged: (v) => setModalState(() => _controller.priceRange = v),
                  ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeColors.accentRed,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      applyFilters();
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Apply Filters",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeColors.bgBlack,
      appBar: AppBar(
        backgroundColor: HomeColors.cardDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Text("REAL ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const Text("MADRID", style: TextStyle(color: HomeColors.accentGold, fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            Expanded(
              flex: 4,
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: HomeColors.cardDark2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: TextField(
                  controller: _controller.searchController,
                  onChanged: (v) => applyFilters(),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: "Search jerseys...",
                    hintStyle: TextStyle(color: Colors.white30),
                    prefixIcon: Icon(Icons.search, size: 18, color: HomeColors.accentGold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 8),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.local_shipping_outlined, color: HomeColors.accentGold, size: 26),
              tooltip: "Track Orders",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderTrackingScreen(orderedItems: [], deliveryAddress: {}, totalAmount: 0)),
                );
              },
            ),
            IconButton(icon: const Icon(Icons.tune, color: HomeColors.accentGold, size: 24), onPressed: openFilterSheet),
          ],
        ),
      ),
      body: ListView(
        children: [
          Container(
            color: HomeColors.cardDark,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  CategoryWidget(
                    text: "All",
                    selected: _controller.selectedCategory == "All",
                    onTap: () => setState(() => _controller.selectedCategory = "All"),
                  ),
                  CategoryWidget(
                    text: "Home",
                    selected: false,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeJerseyScreen())),
                  ),
                  CategoryWidget(
                    text: "Away",
                    selected: false,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AwayJerseyScreen())),
                  ),
                  CategoryWidget(
                    text: "Third",
                    selected: false,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ThirdJerseyScreen())),
                  ),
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
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemCount: bannerImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          image: DecorationImage(image: AssetImage(bannerImages[index]), fit: BoxFit.cover),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    bannerImages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: _currentPage == index ? 20 : 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? HomeColors.accentGold : Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "Popular Jerseys",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),

          const SizedBox(height: 10),

          // Updated ValueListenableBuilder using Controller
          ValueListenableBuilder<Box>(
            valueListenable: Hive.box('productsBox').listenable(),
            builder: (context, box, _) {
              final itemsForGrid = _controller.getFilteredItems()
                  .map<Map<String, String>>((item) {
                return item.map((key, value) => MapEntry(key, value.toString()));
              }).toList();

              return ProductGrid(
                items: itemsForGrid,
                onCartChanged: widget.onCartChanged,
              );
            },
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}