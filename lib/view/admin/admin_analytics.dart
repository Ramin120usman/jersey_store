import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:halamadrid/view/order_data.dart';

enum _ViewMode { day, month, year }

class AdminAnalytics extends StatefulWidget {
  const AdminAnalytics({super.key});

  @override
  State<AdminAnalytics> createState() => _AdminAnalyticsState();
}

class _AdminAnalyticsState extends State<AdminAnalytics> {
  _ViewMode viewMode     = _ViewMode.month;
  int       selYear      = DateTime.now().year;
  int       selMonth     = DateTime.now().month;
  int       selDay       = DateTime.now().day;

  Map<int, double>  chartData    = {};   
  Map<String, int>  trending     = {};
  double totalRevenue = 0;
  int    totalOrders  = 0;
  bool   isLoading    = true;
  int?   tappedBar;

  static const _months = ["","Jan","Feb","Mar","Apr","May","Jun",
                           "Jul","Aug","Sep","Oct","Nov","Dec"];
  static const _monthsFull = ["","January","February","March","April","May",
                               "June","July","August","September","October",
                               "November","December"];

  static const Color gold   = Color(0xFFD4AF37);
  static const Color cardBg = Color(0xFF1C1C1E);

  @override
  void initState() {
    super.initState();
    _load();
  }


  Future<void> _load() async {
    setState(() { isLoading = true; tappedBar = null; });

    Map<int, double>  chart    = {};
    Map<String, int>  trend    = {};
    double            revenue  = 0;
    int               orders   = 0;

    final allOrders = await OrderData.getAllOrders();

    if (viewMode == _ViewMode.day) {
      final Map<int, double> hourly = {};
      for (final o in allOrders) {
        try {
          final d = DateTime.parse(o["date"] ?? "");
          if (d.year == selYear && d.month == selMonth && d.day == selDay) {
            final amount = (num.tryParse(o["total"]?.toString() ?? "0") ?? 0).toDouble();
            hourly[d.hour] = (hourly[d.hour] ?? 0) + amount;
            revenue += amount;
            orders++;
          }
        } catch (_) {}
      }
      chart = hourly;
      trend = await SharedDataService.getTrendingProducts(selYear, selMonth);

    } else if (viewMode == _ViewMode.month) {
      chart = await SharedDataService.getRevenueByDay(selYear, selMonth);
      trend = await SharedDataService.getTrendingProducts(selYear, selMonth);
      for (final o in allOrders) {
        try {
          final d = DateTime.parse(o["date"] ?? "");
          if (d.year == selYear && d.month == selMonth) {
            revenue += (num.tryParse(o["total"]?.toString() ?? "0") ?? 0).toDouble();
            orders++;
          }
        } catch (_) {}
      }

    } else {
      chart = await SharedDataService.getRevenueByMonth(selYear);
      trend = await SharedDataService.getTrendingProductsForYear(selYear);
      for (final o in allOrders) {
        try {
          final d = DateTime.parse(o["date"] ?? "");
          if (d.year == selYear) {
            revenue += (num.tryParse(o["total"]?.toString() ?? "0") ?? 0).toDouble();
            orders++;
          }
        } catch (_) {}
      }
    }

    final sortedTrend = Map.fromEntries(
      trend.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    setState(() {
      chartData    = chart;
      trending     = sortedTrend;
      totalRevenue = revenue;
      totalOrders  = orders;
      isLoading    = false;
    });
  }


  String get _periodLabel {
    switch (viewMode) {
      case _ViewMode.day:
        return "$selDay ${_months[selMonth]} $selYear";
      case _ViewMode.month:
        return "${_monthsFull[selMonth]} $selYear";
      case _ViewMode.year:
        return "$selYear";
    }
  }

  String get _chartTitle {
    switch (viewMode) {
      case _ViewMode.day:
        return "Hourly Revenue — $_periodLabel";
      case _ViewMode.month:
        return "Daily Revenue — $_periodLabel";
      case _ViewMode.year:
        return "Monthly Revenue — $_periodLabel";
    }
  }


  Future<void> _openCalendar() async {
    final now = DateTime.now();
    int tmpYear  = selYear;
    int tmpMonth = selMonth;
    int tmpDay   = selDay;
    _ViewMode tmpMode = viewMode;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setInner) {

        Widget dayGrid() {
          final daysInMonth = DateUtils.getDaysInMonth(tmpYear, tmpMonth);
          final firstWeekday = DateTime(tmpYear, tmpMonth, 1).weekday % 7;

          return Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: ["Su","Mo","Tu","We","Th","Fr","Sa"]
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ),
                    ))
                .toList()),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.1,
              ),
              itemCount: firstWeekday + daysInMonth,
              itemBuilder: (_, i) {
                if (i < firstWeekday) return const SizedBox();
                final day = i - firstWeekday + 1;
                final isFuture = DateTime(tmpYear, tmpMonth, day)
                    .isAfter(now);
                final isSel = day == tmpDay &&
                    tmpMonth == selMonth &&
                    tmpYear == selYear &&
                    tmpMode == _ViewMode.day;
                final isToday = day == now.day &&
                    tmpMonth == now.month &&
                    tmpYear == now.year;

                return GestureDetector(
                  onTap: isFuture
                      ? null
                      : () => setInner(() {
                            tmpDay  = day;
                            tmpMode = _ViewMode.day;
                          }),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isSel
                          ? gold
                          : isToday
                              ? gold.withOpacity(0.2)
                              : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        "$day",
                        style: TextStyle(
                          color: isSel
                              ? Colors.black
                              : isFuture
                                  ? Colors.white24
                                  : Colors.white,
                          fontWeight: isSel || isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ]);
        }

        Widget monthGrid() => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.6,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 12,
              itemBuilder: (_, i) {
                final m         = i + 1;
                final isFuture  = tmpYear == now.year && m > now.month;
                final isSel     = m == tmpMonth &&
                    tmpYear == selYear &&
                    tmpMode == _ViewMode.month;
                final isNow     = m == now.month && tmpYear == now.year;

                return GestureDetector(
                  onTap: isFuture
                      ? null
                      : () => setInner(() {
                            tmpMonth = m;
                            tmpMode  = _ViewMode.month;
                          }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    decoration: BoxDecoration(
                      color: isSel
                          ? gold
                          : isNow
                              ? gold.withOpacity(0.15)
                              : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isNow && !isSel
                            ? gold.withOpacity(0.4)
                            : Colors.transparent,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _months[m],
                        style: TextStyle(
                          color: isSel
                              ? Colors.black
                              : isFuture
                                  ? Colors.white24
                                  : Colors.white,
                          fontWeight:
                              isSel || isNow ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );

        Widget yearList() {
          final years = List.generate(
              now.year - 2020 + 1, (i) => 2020 + i).reversed.toList();
          return SizedBox(
            height: 160,
            child: ListView.builder(
              itemCount: years.length,
              itemBuilder: (_, i) {
                final y     = years[i];
                final isSel = y == tmpYear && tmpMode == _ViewMode.year;
                return GestureDetector(
                  onTap: () => setInner(() {
                    tmpYear = y;
                    tmpMode = _ViewMode.year;
                  }),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSel ? gold : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "$y",
                      style: TextStyle(
                        color: isSel ? Colors.black : Colors.white,
                        fontWeight:
                            isSel ? FontWeight.bold : FontWeight.normal,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
          );
        }

        Widget tabBar() {
          final tabs = ["Day", "Month", "Year"];
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: tabs.asMap().entries.map((e) {
                final modes = [_ViewMode.day, _ViewMode.month, _ViewMode.year];
                final isSelected = modes[e.key] == tmpMode;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setInner(() => tmpMode = modes[e.key]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? gold : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        e.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white70,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }

        Widget navRow() {
          if (tmpMode == _ViewMode.year) return const SizedBox();
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: gold),
                onPressed: () => setInner(() {
                  if (tmpMonth == 1) {
                    tmpMonth = 12;
                    tmpYear--;
                  } else {
                    tmpMonth--;
                  }
                }),
              ),
              GestureDetector(
                onTap: () => setInner(() => tmpMode = _ViewMode.year),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: gold.withOpacity(0.3)),
                  ),
                  child: Text(
                    "${_months[tmpMonth]} $tmpYear",
                    style: const TextStyle(
                        color: gold, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right,
                    color: DateTime(tmpYear, tmpMonth + 1)
                            .isAfter(now)
                        ? Colors.white24
                        : gold),
                onPressed: DateTime(tmpYear, tmpMonth + 1).isAfter(now)
                    ? null
                    : () => setInner(() {
                          if (tmpMonth == 12) {
                            tmpMonth = 1;
                            tmpYear++;
                          } else {
                            tmpMonth++;
                          }
                        }),
              ),
            ],
          );
        }

        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text("Select Period",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 300,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              tabBar(),
              const SizedBox(height: 12),
              navRow(),
              const SizedBox(height: 8),
              if (tmpMode == _ViewMode.day)   dayGrid()
              else if (tmpMode == _ViewMode.month) monthGrid()
              else yearList(),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel",
                  style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                setState(() {
                  viewMode = tmpMode;
                  selYear  = tmpYear;
                  selMonth = tmpMonth;
                  selDay   = tmpDay;
                });
                Navigator.pop(ctx);
                _load();
              },
              child: const Text("Apply",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }),
    );
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text("Analytics",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const Spacer(),
          GestureDetector(
            onTap: _openCalendar,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold.withOpacity(0.6), width: 1.5),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.calendar_month, color: gold, size: 16),
                const SizedBox(width: 6),
                Text(_periodLabel,
                    style: const TextStyle(
                        color: gold, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, color: gold, size: 18),
              ]),
            ),
          ),
        ]),

        const SizedBox(height: 12),
        Row(children: [
          _modeChip("Day",   _ViewMode.day),
          const SizedBox(width: 8),
          _modeChip("Month", _ViewMode.month),
          const SizedBox(width: 8),
          _modeChip("Year",  _ViewMode.year),
        ]),
        const SizedBox(height: 20),

        if (isLoading)
          const Center(
              child: Padding(
            padding: EdgeInsets.all(48),
            child: CircularProgressIndicator(color: gold),
          ))
        else ...[
          Row(children: [
            _metricCard("Revenue",
                "₹${totalRevenue.toStringAsFixed(0)}", Colors.green,
                Icons.currency_rupee),
            const SizedBox(width: 12),
            _metricCard("Orders", "$totalOrders", Colors.blue,
                Icons.receipt_long),
          ]),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(_chartTitle,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const SizedBox(height: 4),
              Text(
                chartData.isEmpty
                    ? "No data for this period"
                    : "Tap any bar to see the amount",
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const SizedBox(height: 16),
              chartData.isEmpty ? _emptyChart() : _buildChart(),
            ]),
          ),
          const SizedBox(height: 20),

          const Text("Trending Products",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 12),
          trending.isEmpty ? _emptyTrending() : _trendingList(),
        ],
      ]),
    );
  }


  Widget _buildChart() {
    final maxVal = chartData.values.fold(0.0, (m, v) => v > m ? v : m);
    if (maxVal == 0) return _emptyChart();

    int barCount;
    String Function(int) labelFn;

    if (viewMode == _ViewMode.day) {
      barCount = 24;
      labelFn  = (k) => "${k}h";
    } else if (viewMode == _ViewMode.month) {
      barCount = DateUtils.getDaysInMonth(selYear, selMonth);
      labelFn  = (k) => "$k";
    } else {
      barCount = 12;
      labelFn  = (k) => _months[k];
    }

    final now = DateTime.now();

    return Column(children: [
      if (tappedBar != null)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
              color: gold, borderRadius: BorderRadius.circular(10)),
          child: Text(
            "${labelFn(tappedBar!)}: ₹${(chartData[tappedBar!] ?? 0).toStringAsFixed(0)}",
            style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 13),
          ),
        ),

      SizedBox(
        height: 160,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(barCount * 28.0, 300),
            child: CustomPaint(
              painter: _BarPainter(
                data      : chartData,
                maxVal    : maxVal,
                barCount  : barCount,
                highlight : tappedBar,
                todayKey  : viewMode == _ViewMode.month
                    ? (selYear == now.year && selMonth == now.month
                        ? now.day
                        : null)
                    : viewMode == _ViewMode.year
                        ? (selYear == now.year ? now.month : null)
                        : (selYear == now.year &&
                                selMonth == now.month &&
                                selDay == now.day
                            ? now.hour
                            : null),
              ),
              child: GestureDetector(
                onTapDown: (d) {
                  final w = math.max(barCount * 28.0, 300);
                  final barW = w / barCount;
                  final idx  = (d.localPosition.dx / barW).floor();
                  final key  = viewMode == _ViewMode.day
                      ? idx
                      : viewMode == _ViewMode.month
                          ? idx + 1
                          : idx + 1;
                  setState(() {
                    tappedBar = (key >= 1 && key <= barCount) || viewMode == _ViewMode.day
                        ? key
                        : null;
                  });
                },
              ),
            ),
          ),
        ),
      ),

      SizedBox(
        height: 20,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(barCount * 28.0, 300),
            child: Row(
              children: List.generate(barCount, (i) {
                final key = viewMode == _ViewMode.day ? i : i + 1;
                final shouldShow = viewMode == _ViewMode.year
                    ? true
                    : (key == 1 || key % 5 == 0 || key == barCount);
                return SizedBox(
                  width: math.max(barCount * 28.0, 300) / barCount,
                  child: shouldShow
                      ? Center(
                          child: Text(
                            labelFn(key),
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 10),
                          ),
                        )
                      : const SizedBox(),
                );
              }),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _emptyChart() => Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.bar_chart, color: Colors.white24, size: 40),
            SizedBox(height: 8),
            Text("No revenue data for this period",
                style: TextStyle(color: Colors.white38, fontSize: 13)),
          ]),
        ),
      );

  Widget _emptyTrending() => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Column(children: [
            Icon(Icons.trending_up, color: Colors.white24, size: 40),
            SizedBox(height: 8),
            Text("No products sold in this period",
                style: TextStyle(color: Colors.white38)),
          ]),
        ),
      );

  Widget _trendingList() => Column(
        children: trending.entries
            .take(5)
            .toList()
            .asMap()
            .entries
            .map((e) => _trendingCard(e.key + 1, e.value.key, e.value.value))
            .toList(),
      );

  Widget _trendingCard(int rank, String title, int count) {
    const rankColors = [Colors.amber, Colors.grey, Colors.brown];
    const rankIcons  = [Icons.emoji_events, Icons.workspace_premium, Icons.military_tech];
    final rankColor  = rank <= 3 ? rankColors[rank - 1] : Colors.white38;
    final rankIcon   = rank <= 3 ? rankIcons[rank - 1] : Icons.circle;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: rank == 1
            ? Border.all(color: Colors.amber.withOpacity(0.3))
            : null,
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: rankColor.withOpacity(0.15), shape: BoxShape.circle),
          child: Icon(rankIcon, color: rankColor, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 12),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: gold.withOpacity(0.3)),
          ),
          child: Text("$count sold",
              style: const TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _modeChip(String label, _ViewMode mode) {
    final isActive = viewMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() => viewMode = mode);
        _load();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? gold : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: isActive ? Colors.black : Colors.white70,
                fontWeight:
                    isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: 13)),
      ),
    );
  }

  Widget _metricCard(
          String title, String value, Color color, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(title,
                  style: TextStyle(
                      color: color.withOpacity(0.8), fontSize: 12)),
            ]),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}

class _BarPainter extends CustomPainter {
  final Map<int, double> data;
  final double maxVal;
  final int    barCount;
  final int?   highlight;
  final int?   todayKey;

  const _BarPainter({
    required this.data,
    required this.maxVal,
    required this.barCount,
    required this.highlight,
    required this.todayKey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final barW   = size.width / barCount;
    final pad    = barW * 0.18;
    final maxH   = size.height - 16;

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      final y = size.height - maxH * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (int i = 0; i < barCount; i++) {
      final val  = data[i] ?? data[i + 1] ?? 0.0;
      final frac = val > 0 ? (val / maxVal).clamp(0.0, 1.0) : 0.0;
      final barH = frac > 0 ? math.max(frac * maxH, 4.0) : 2.0;
      final x    = i * barW;

      final isHighlight = (highlight != null) &&
          (highlight == i || highlight == i + 1);
      final isToday = todayKey != null &&
          (todayKey == i || todayKey == i + 1);

      Color color = const Color(0xFFD4AF37);
      if (isToday)     color = const Color(0xFFE30613);
      if (isHighlight) color = Colors.white;
      if (val == 0)    color = Colors.white.withOpacity(0.07);

      final rect = Rect.fromLTWH(
        x + pad,
        size.height - barH,
        barW - pad * 2,
        math.max(barH, 2.0),
      );
      final rRect = RRect.fromRectAndCorners(rect,
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4));

      canvas.drawRRect(rRect, Paint()..color = color);

      if (isHighlight || isToday) {
        canvas.drawRRect(
          rRect,
          Paint()
            ..color = color.withOpacity(0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.data != data ||
      old.highlight != highlight ||
      old.maxVal != maxVal;
}