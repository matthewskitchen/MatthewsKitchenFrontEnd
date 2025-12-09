import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:barakah_bites_app/constants.dart'; // ✅ for AppConstants.baseUrl

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  // ✅ Use baseUrl instead of hardcoded localhost
  final String api = "${AppConstants.baseUrl}/admin/reports";

  DateTime selectedDay = DateTime.now();
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  double dailyRevenue = 0;
  double monthlyRevenue = 0;

  bool loadingDay = false;
  bool loadingMonth = false;

  List<double> dailyTrend = [];
  List<double> monthlyTrend = [];

  @override
  void initState() {
    super.initState();
    loadDailyReport();
    loadMonthlyReport();
  }

  // ---------------------------------------------------------------------------
  Future<void> loadDailyReport() async {
    setState(() => loadingDay = true);

    String dateStr = DateFormat("yyyy-MM-dd").format(selectedDay);

    try {
      final res = await http.get(Uri.parse("$api/day?date=$dateStr"));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        setState(() {
          dailyRevenue = (data["deliveredRevenue"] ?? 0).toDouble();
          dailyTrend = _buildTrendList(data["trend"]);
        });
      }
    } catch (e) {
      debugPrint("Daily report error: $e");
    } finally {
      setState(() => loadingDay = false);
    }
  }

  // ---------------------------------------------------------------------------
  Future<void> loadMonthlyReport() async {
    setState(() => loadingMonth = true);

    String monthStr =
        "${selectedMonth.year}-${selectedMonth.month.toString().padLeft(2, '0')}";

    try {
      final res = await http.get(Uri.parse("$api/month?month=$monthStr"));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        setState(() {
          monthlyRevenue = (data["deliveredRevenue"] ?? 0).toDouble();
          monthlyTrend = _buildTrendList(data["trend"]);
        });
      }
    } catch (e) {
      debugPrint("Monthly error: $e");
    } finally {
      setState(() => loadingMonth = false);
    }
  }

  // Build smooth chart values from backend list
  List<double> _buildTrendList(dynamic list) {
    if (list == null) return [];
    return List<double>.from(list.map((e) => e.toDouble()));
  }

  // ---------------------------------------------------------------------------
  String displayDay(DateTime d) => DateFormat("dd-MMM-yyyy").format(d);
  String displayMonth(DateTime d) => DateFormat("MMM yyyy").format(d);

  // ---------------------------------------------------------------------------
  void prevDay() {
    setState(() => selectedDay = selectedDay.subtract(const Duration(days: 1)));
    loadDailyReport();
  }

  void nextDay() {
    if (!selectedDay.isBefore(DateTime.now())) return;
    setState(() => selectedDay = selectedDay.add(const Duration(days: 1)));
    loadDailyReport();
  }

  void prevMonth() {
    setState(() =>
    selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1));
    loadMonthlyReport();
  }

  void nextMonth() {
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month);
    if (!selectedMonth.isBefore(today)) return;

    setState(() =>
    selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1));
    loadMonthlyReport();
  }

  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),
      appBar: AppBar(
        backgroundColor: const Color(0xff0fbcf9),
        title: const Text(
          "Reports Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle("Daily Report"),
          _dailyCard(),
          const SizedBox(height: 20),

          _sectionTitle("Daily Trend"),
          _trendChart(dailyTrend),
          const SizedBox(height: 30),

          _sectionTitle("Monthly Report"),
          _monthlyCard(),
          const SizedBox(height: 20),

          _sectionTitle("Monthly Trend"),
          _trendChart(monthlyTrend),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _sectionTitle(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        t,
        style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _dailyCard() {
    return _whiteCard(
      Column(
        children: [
          _arrowSelector(
            displayDay(selectedDay),
            prevDay,
            nextDay,
            canRight: selectedDay.isBefore(DateTime.now()),
          ),
          const SizedBox(height: 20),
          loadingDay
              ? const CircularProgressIndicator()
              : Text(
            "₹ ${dailyRevenue.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Color(0xff0fbcf9),
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _monthlyCard() {
    return _whiteCard(
      Column(
        children: [
          _arrowSelector(
            displayMonth(selectedMonth),
            prevMonth,
            nextMonth,
            canRight: selectedMonth.isBefore(
              DateTime(DateTime.now().year, DateTime.now().month),
            ),
          ),
          const SizedBox(height: 20),
          loadingMonth
              ? const CircularProgressIndicator()
              : Text(
            "₹ ${monthlyRevenue.toStringAsFixed(2)}",
            style: const TextStyle(
              color: Color(0xff0fbcf9),
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _arrowSelector(
      String text,
      VoidCallback left,
      VoidCallback right, {
        bool canRight = true,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
            onTap: left, child: const Icon(Icons.arrow_back_ios, size: 26)),
        const SizedBox(width: 20),
        Text(text, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 20),
        InkWell(
          onTap: canRight ? right : null,
          child: Icon(
            Icons.arrow_forward_ios,
            size: 26,
            color: canRight ? Colors.black : Colors.grey,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  Widget _whiteCard(Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: child,
    );
  }

  // ---------------------------------------------------------------------------
  Widget _trendChart(List<double> values) {
    if (values.isEmpty) return const SizedBox(height: 20);

    return SizedBox(
      height: 240,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: values.length.toDouble() - 1,
          minY: 0,
          maxY: values.reduce((a, b) => a > b ? a : b) + 15,
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              barWidth: 4,
              color: const Color(0xff0fbcf9),
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xff0fbcf9).withOpacity(0.2),
              ),
              spots: [
                for (int i = 0; i < values.length; i++)
                  FlSpot(i.toDouble(), values[i]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
