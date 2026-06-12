import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';
import 'direction_arrow_painter.dart';

class WindChart extends StatelessWidget {
  final List<DateTime> timestamps;
  final List<double?> values;
  final List<String?> directions;

  const WindChart({
    super.key,
    required this.timestamps,
    required this.values,
    this.directions = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (timestamps.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data')),
      );
    }

    final yMax =
        values.whereType<double>().fold<double>(0.0, (a, b) => a > b ? a : b) *
            1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Wind Speed (kts)',
            style: TextStyle(fontSize: 9, color: Colors.black45),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 200,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const rightReserved = 32.0;
              final n = timestamps.length;
              final plotWidth = constraints.maxWidth - rightReserved;
              final barWidth = ((plotWidth / n) - 1.0).clamp(1.0, plotWidth);
              final xInterval = (45.0 / barWidth).ceil().clamp(1, n);
              return Stack(
                children: [
                  BarChart(_buildBarData(barWidth, yMax, xInterval)),
                  if (directions.isNotEmpty)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: DirectionArrowPainter(
                          directions: directions,
                          xInterval: xInterval,
                          leftReserved: 0,
                          rightReserved: 32.0,
                          bottomReserved: 32.0,
                          color: const Color(0xCC1A237E),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  BarChartData _buildBarData(double barWidth, double yMax, int xInterval) {
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < timestamps.length; i++) {
      final v = values[i] ?? 0.0;
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: v,
            color: AppColors.forDateTime(timestamps[i]),
            width: barWidth,
            borderRadius: BorderRadius.zero,
          ),
        ],
        showingTooltipIndicators: const [],
      ));
    }

    return BarChartData(
      barGroups: groups,
      alignment: BarChartAlignment.spaceEvenly,
      groupsSpace: 0,
      maxY: yMax,
      minY: 0,
      titlesData: FlTitlesData(
        leftTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            getTitlesWidget: (value, meta) {
              if (value == meta.min) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  value.toStringAsFixed(0),
                  style:
                      const TextStyle(fontSize: 9, color: Colors.black54),
                ),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            getTitlesWidget: (v, m) => _bottomTitle(v, m, xInterval),
          ),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: Colors.black12, strokeWidth: 0.5),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        enabled: true,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => Colors.black87,
          tooltipRoundedRadius: 6,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final i = group.x;
            if (i < 0 || i >= timestamps.length) return null;
            final dt = timestamps[i];
            final v = values[i];
            final dir = directions.isNotEmpty && i < directions.length
                ? directions[i]
                : null;
            final lines = [
              '${dt.month}/${dt.day}  ${_pad(dt.hour)}:${_pad(dt.minute)}',
              if (v != null)
                '${v.toStringAsFixed(0)} kts${dir != null ? '  $dir' : ''}',
            ];
            return BarTooltipItem(
              lines.join('\n'),
              const TextStyle(color: Colors.white, fontSize: 10, height: 1.5),
            );
          },
        ),
      ),
    );
  }

  Widget _bottomTitle(double value, TitleMeta meta, int xInterval) {
    final i = value.toInt();
    if (i < 0 || i >= timestamps.length) return const SizedBox.shrink();
    if (i % xInterval != 0) return const SizedBox.shrink();
    final dt = timestamps[i];
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Text(
        '${dt.month}/${dt.day}\n${_pad(dt.hour)}:00',
        style: const TextStyle(fontSize: 7),
        textAlign: TextAlign.center,
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
