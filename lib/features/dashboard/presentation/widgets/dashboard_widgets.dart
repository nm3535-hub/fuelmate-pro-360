import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/fuel_tank_model.dart';
import '../../../../data/models/product_model.dart';

// --- TANK MONITOR WIDGET ---
class TankMonitorWidget extends StatefulWidget {
  final FuelTankModel tank;
  final ProductModel product;

  const TankMonitorWidget({super.key, required this.tank, required this.product});

  @override
  State<TankMonitorWidget> createState() => _TankMonitorWidgetState();
}

class _TankMonitorWidgetState extends State<TankMonitorWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillPercentage = (widget.tank.currentStock / widget.tank.capacity).clamp(0.0, 1.0);
    final isLowStock = fillPercentage < 0.40;
    
    // Determine Color based on Product
    Color liquidColor;
    if (widget.product.name.contains("Petrol")) {
      liquidColor = AppTheme.petrolColor;
    } else if (widget.product.name.contains("Diesel")) liquidColor = AppTheme.dieselColor;
    else liquidColor = Colors.blue;

    return Container(
      width: 160,
      height: 100,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
      ),
      child: Stack(
        children: [
          // Tank Shape Border
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          
          // Liquid Animation
          Positioned(
            bottom: 2, left: 2, right: 2,
            height: 96 * fillPercentage, // Approximate height
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                 return Container(
                   decoration: BoxDecoration(
                     color: liquidColor.withOpacity(0.8),
                     borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                   ),
                 );
              },
            ),
          ),

          // Text Info
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.tank.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text("${(fillPercentage * 100).toStringAsFixed(1)}%", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text("${widget.tank.currentStock.toStringAsFixed(0)} L", style: const TextStyle(fontSize: 10, color: Colors.black54)),
              ],
            ),
          ),
          
          // Blinking Light
          Positioned(
            top: 8, right: 8,
            child: isLowStock ? _BlinkingLight() : const Icon(Icons.circle, color: Colors.green, size: 12),
          ),
        ],
      ),
    );
  }
}

class _BlinkingLight extends StatefulWidget {
  @override
  State<_BlinkingLight> createState() => _BlinkingLightState();
}

class _BlinkingLightState extends State<_BlinkingLight> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _controller, child: const Icon(Icons.circle, color: Colors.red, size: 12));
  }
}

// --- PAYMENT DONUT CHART ---
class PaymentDonutChart extends StatelessWidget {
  final Map<String, double> data; // e.g., {'Cash': 1000, 'Credit': 500}

  const PaymentDonutChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // If no data
    if (data.isEmpty || data.values.every((v) => v == 0)) {
       return const SizedBox(height: 200, child: Center(child: Text("No Sales Today")));
    }

    final sections = data.entries.map((e) {
      final color = _getColor(e.key);
      return PieChartSectionData(
        value: e.value,
        title: e.value.toStringAsFixed(0),
        color: color,
        radius: 40,
        titleStyle: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      );
    }).toList();

    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 30,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.entries.map((e) => _LegendItem(color: _getColor(e.key), text: e.key)).toList(),
          ),
        ],
      ),
    );
  }

  Color _getColor(String key) {
    switch (key) {
      case 'Cash': return Colors.green;
      case 'Credit': return Colors.red;
      case 'Digital': return Colors.blue;
      case 'Expense': return Colors.orange;
      default: return Colors.grey;
    }
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendItem({required this.color, required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(width: 10, height: 10, color: color),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

// --- SALES TREND CHART ---
class SalesTrendChart extends StatelessWidget {
  final List<double> salesData; // Last 30 days
  const SalesTrendChart({super.key, required this.salesData});

  @override
  Widget build(BuildContext context) {
    if (salesData.isEmpty) return const Center(child: Text("No Trend Data"));

    return SizedBox(
      height: 100,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: salesData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              color: AppTheme.primaryColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: AppTheme.primaryColor.withOpacity(0.1)),
            ),
          ],
        ),
      ),
    );
  }
}
