import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';

class WindChart extends StatelessWidget {
  final List<DateTime> timestamps;
  final List<double?> values;

  const WindChart({
    super.key,
    required this.timestamps,
    required this.values,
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
      height: 200,
      child: Padding(
        padding: const EdgeInsets.only(right: 8.0, left: 4.0, bottom: 4.0),
        child: BarChart(_buildBarData()),
      ),
    );
  }

  BarChartData _buildBarData() {
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < timestamps.length; i++) {
      final v = values[i] ?? 0.0;
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: v,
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
