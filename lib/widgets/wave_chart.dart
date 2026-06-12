import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';

class WaveChart extends StatelessWidget {
  final List<DateTime> timestamps;
  final List<double?> heights;
  final List<double?> periods;

  const WaveChart({
    super.key,
    required this.timestamps,
    required this.heights,
    required this.periods,
  });

  @override
  Widget build(BuildContext context) {
    if (timestamps.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data')),
      );
    }

    return SizedBox(
      height: 220,
      child: Padding(
        padding: const EdgeInsets.only(right: 8.0, left: 4.0, bottom: 4.0),
        child: Stack(
          children: [
            BarChart(_buildBarData()),
            LineChart(_buildLineData()),
          ],
        ),
      ),
    );
  }

  BarChartData _buildBarData() {
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < timestamps.length; i++) {
      final h = heights[i] ?? 0.0;
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: h,
            color: AppColors.forDateTime(timestamps[i]),
            width: _barWidth(),
            borderRadius: BorderRadius.zero,
          ),
        ],
        showingTooltipIndicators: const [],
      ));
    }

    return BarChartData(
      barGroups: groups,
      titlesData: _buildTitlesData(),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(enabled: false),
      groupsSpace: 0,
    );
  }

  LineChartData _buildLineData() {
    final spots = <FlSpot>[];
    for (var i = 0; i < timestamps.length; i++) {
      final p = periods[i];
      if (p != null) {
        spots.add(FlSpot(i.toDouble(), p));
      }
    }

    return LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          color: AppColors.chartBrown,
          barWidth: 2,
          isCurved: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
              radius: 2.5,
              color: AppColors.chartPurple,
              strokeWidth: 0,
              strokeColor: Colors.transparent,
            ),
          ),
          belowBarData: BarAreaData(show: false),
        ),
      ],
      titlesData: const FlTitlesData(show: false),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      backgroundColor: Colors.transparent,
      minX: 0,
      maxX: (timestamps.length - 1).toDouble(),
      lineTouchData: const LineTouchData(enabled: false),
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
            if (i % 8 != 0) return const SizedBox.shrink();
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

  double _barWidth() {
    if (timestamps.length > 60) return 3;
    if (timestamps.length > 30) return 5;
    return 8;
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
