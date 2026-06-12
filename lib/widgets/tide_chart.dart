import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';

class TideChart extends StatelessWidget {
  final List<DateTime> timestamps;
  final List<double?> heights;

  const TideChart({
    super.key,
    required this.timestamps,
    required this.heights,
  });

  @override
  Widget build(BuildContext context) {
    if (timestamps.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data')),
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < timestamps.length; i++) {
      final h = heights[i];
      if (h != null) {
        spots.add(FlSpot(i.toDouble(), h));
      }
    }

    return SizedBox(
      height: 200,
      child: Padding(
        padding: const EdgeInsets.only(right: 8.0, left: 4.0, bottom: 4.0),
        child: LineChart(
          LineChartData(
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                color: AppColors.primary,
                barWidth: 2,
                isCurved: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    final i = spots.indexOf(spot);
                    final dt = i >= 0 && i < timestamps.length
                        ? timestamps[i]
                        : timestamps[0];
                    return FlDotCirclePainter(
                      radius: 4,
                      color: AppColors.forDateTime(dt),
                      strokeWidth: 0,
                      strokeColor: Colors.transparent,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: AppColors.primary.withAlpha(40),
                ),
              ),
            ],
            titlesData: _buildTitlesData(),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
          ),
        ),
      ),
    );
  }

  FlTitlesData _buildTitlesData() {
    return FlTitlesData(
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 32,
          getTitlesWidget: (value, meta) {
            final i = value.toInt();
            if (i < 0 || i >= timestamps.length) return const SizedBox.shrink();
            if (i % 4 != 0) return const SizedBox.shrink();
            final dt = timestamps[i];
            return Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '${dt.month}/${dt.day}\n${_pad(dt.hour)}:00',
                style: const TextStyle(fontSize: 7),
                textAlign: TextAlign.center,
              ),
            );
          },
        ),
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
