import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/Shared_data.dart';

class AdminProducts extends StatefulWidget {
  const AdminProducts({super.key});

  @override
  State<AdminProducts> createState() => _AdminProductsState();
}

class _AdminProductsState extends State<AdminProducts> {
  String searchQuery = "";

  List<Map<String, dynamic>> get _filteredProducts {
    final box = Hive.box('productsBox');

    final all = box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (searchQuery.isEmpty) return all;

    final q = searchQuery.toLowerCase();

    return all.where((p) {
      return (p["title"]
              ?.toString()
              .toLowerCase()
              .contains(q) ??
          false);
    }).toList();
  }

  // PRODUCT NAME NORMALIZER
  String normalizeProductName(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '')
        .trim();
  }

  void _showAddDialog() {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final oldPriceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: "10");

    String selectedImage = "assets/images/jersey.webp";

    final List<String> availableImages = [
      "assets/images/jersey.webp",
      "assets/images/away.webp",
      "assets/images/third.webp",
      "assets/images/classic.webp",
      "assets/images/brazil.webp",
      "assets/images/unique.webp",
      "assets/images/trent.webp",
      "assets/images/suiiii.webp",
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1C1C1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.add_box_rounded,
                  color: Color(0xFFD4AF37),
                ),
                SizedBox(width: 10),
                Text(
                  "Add New Product",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField("Product Title *", titleCtrl),

                  const SizedBox(height: 12),

                  _formField(
                    "Sale Price ₹ *",
                    priceCtrl,
                    isNumber: true,
                  ),

                  const SizedBox(height: 12),

                  _formField(
                    "Original Price ₹",
                    oldPriceCtrl,
                    isNumber: true,
                  ),

                  const SizedBox(height: 12),

                  _formField(
                    "Description",
                    descCtrl,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    "Select Jersey Image",
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: availableImages.map((imgPath) {
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            selectedImage = imgPath;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selectedImage == imgPath
                                  ? const Color(0xFFD4AF37)
                                  : Colors.white24,
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              imgPath,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  _formField(
                    "Stock Quantity",
                    stockCtrl,
                    isNumber: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.white54),
                ),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                ),

                onPressed: () async {
                  if (titleCtrl.text.isEmpty ||
                      priceCtrl.text.isEmpty) {
                    return;
                  }

                  final box = Hive.box('productsBox');

                  final newTitle =
                      normalizeProductName(
                    titleCtrl.text.trim(),
                  );

                  bool productExists = box.values.any((product) {
                    final existingTitle =
                        normalizeProductName(
                      product['title']
                              ?.toString() ??
                          '',
                    );

                    return existingTitle == newTitle;
                  });

                  if (productExists) {
                    showDialog(
                      context: context,
                      builder: (duplicateCtx) => AlertDialog(
                        backgroundColor:
                            const Color(0xFF1C1C1E),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        title: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orange,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Duplicate Product",
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        content: const Text(
                          "A product with the same or similar name already exists.\nPlease use a different product name.",
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(
                                    duplicateCtx),
                            child: const Text(
                              "OK",
                              style: TextStyle(
                                color:
                                    Color(0xFFD4AF37),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

                    return;
                  }

                  Navigator.pop(ctx);

                  await SharedDataService.addProduct({
                    "title": titleCtrl.text.trim(),
                    "price": priceCtrl.text.trim(),
                    "oldPrice": oldPriceCtrl
                            .text
                            .trim()
                            .isEmpty
                        ? priceCtrl.text.trim()
                        : oldPriceCtrl.text.trim(),
                    "desc": descCtrl.text
                            .trim()
                            .isEmpty
                        ? "Official Real Madrid merchandise."
                        : descCtrl.text.trim(),
                    "image": selectedImage,
                    "stock":
                        int.tryParse(
                              stockCtrl.text.trim(),
                            ) ??
                            10,
                    "status": "Active",
                  });

                  if (mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Product added successfully!",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },

                child: const Text(
                  "Add Product",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _formField(
    String label,
    TextEditingController ctrl, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber
          ? TextInputType.number
          : TextInputType.text,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: Colors.white54,
          fontSize: 13,
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(
            color: Colors.white24,
          ),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(
            color: Color(0xFFD4AF37),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    Map<String, dynamic> product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.red,
            ),
            SizedBox(width: 10),
            Text(
              "Delete Product",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          "Delete \"${product['title']}\"? This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () =>
                Navigator.pop(ctx, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await SharedDataService.deleteProduct(
        product["id"],
      );

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text("Product deleted"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "All Products",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    ValueListenableBuilder<Box>(
                      valueListenable:
                          Hive.box('productsBox')
                              .listenable(),
                      builder: (context, box, _) {
                        return Text(
                          "${box.length} total",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showAddDialog,
                icon: const Icon(
                  Icons.add,
                  color: Colors.black,
                  size: 18,
                ),
                label: const Text(
                  "Add Product",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            12,
            16,
            4,
          ),
          child: TextField(
            style: const TextStyle(
              color: Colors.white,
            ),
            onChanged: (v) {
              setState(() {
                searchQuery = v;
              });
            },
            decoration: InputDecoration(
              hintText: "Search products…",
              hintStyle: const TextStyle(
                color: Colors.white38,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: Color(0xFFD4AF37),
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: Colors.white38,
                      ),
                      onPressed: () {
                        setState(() {
                          searchQuery = "";
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF1C1C1E),
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        Expanded(
          child: ValueListenableBuilder<Box>(
            valueListenable:
                Hive.box('productsBox').listenable(),
            builder: (context, box, _) {
              final filtered = _filteredProducts;

              if (filtered.isEmpty) {
                return const Center(
                  child: Text(
                    "No products yet.\nAdd some from here!",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  24,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final p = filtered[index];

                  final isActive =
                      (p["status"] ?? "Active") ==
                          "Active";

                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: const Icon(
                      Icons.sports_soccer,
                      color: Color(0xFFD4AF37),
                    ),
                    title: Text(
                      p["title"] ?? "",
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      "₹${p["price"]} | Stock: ${p["stock"] ?? 'N/A'}",
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            isActive
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: isActive
                                ? Colors.green
                                : Colors.orange,
                          ),
                          onPressed: () async {
                            final updated =
                                Map<String, dynamic>.from(
                                    p);

                            updated["status"] = isActive
                                ? "Inactive"
                                : "Active";

                            await SharedDataService
                                .updateProduct(
                              p["id"],
                              updated,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              _confirmDelete(p),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

