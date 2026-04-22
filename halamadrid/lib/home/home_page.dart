import 'package:flutter/material.dart';
import 'widgets/category_widget.dart';
import 'widgets/product_grid.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        "image": "assets/images/jersey.webp",
        "title": "Real Madrid Home Jersey ",
        "price": "₹3599"
      },
      {
        "image": "assets/images/away.webp",
        "title": "Real Madrid Away Jersey ",
        "price": "₹4299"
      },
      {
        "image": "assets/images/third.webp",
        "title": "Real Madrid Third Jersey ",
        "price": "₹3299"
      },
      {
        "image": "assets/images/classic.webp",
        "title": "Real Madrid Classic White",
        "price": "₹3199"
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children:  [
                Text(
                  "REAL ",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
                Text(
                  "MADRID",
                  style: TextStyle(
                      color: Colors.amber, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Container(
              height: 35,
              width: 150,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              padding:  EdgeInsets.symmetric(horizontal: 10),
              child:  Row(
                children: [
                  Icon(Icons.search, size: 18),
                  SizedBox(width: 5),
                  Text(
                    "Search",
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      body: ListView(
        children: [
          Container(
            width: double.infinity,
            padding:  EdgeInsets.all(20),
            color:  Color(0xFF0B3D91),
            child: Column(
              children: [
                Text(
                  "Official Real Madrid\nJersey Store",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Discover the latest collection of authentic\nReal Madrid jerseys.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                )
              ],
            ),
          ),

           SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:  [
                CategoryWidget(text: "All", selected: true),
                CategoryWidget(text: "Home", selected: false),
                CategoryWidget(text: "Away", selected: false),
                CategoryWidget(text: "Third", selected: false),
              ],
            ),
          ),

           SizedBox(height: 15),

          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 15),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                image:  DecorationImage(
                  image: AssetImage("assets/images/banner.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

           SizedBox(height: 20),

           Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "Popular Jerseys",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

           SizedBox(height: 10),

          ProductGrid(items: items),

           SizedBox(height: 30),
        ],
      ),
    );
  }
}
