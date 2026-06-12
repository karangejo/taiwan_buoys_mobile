import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';
import 'direction_arrow_painter.dart';

class WaveChart extends StatelessWidget {
  final List<DateTime> timestamps;
  final List<double?> heights;
  final List<double?> periods;
  final List<String?> directions;

  const WaveChart({
    super.key,
    required this.timestamps,
    required this.heights,
    required this.periods,
    this.directions = const [],
  });

  static const double _leftReserved = 32.0;
  static const double _rightReserved = 36.0;
  static const double _bottomReserved = 32.0;

  @override
  Widget build(BuildContext context) {
    if (timestamps.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data')),
      );
    }

    final maxH =
        heights.whereType<double>().fold<double>(0.0, (a, b) => a > b ? a : b);
    final maxP =
        periods.whereType<double>().fold<double>(0.0, (a, b) => a > b ? a : b);
    final yMaxH = maxH * 1.2;
    final yMaxP = maxP * 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Wave Height (m)',
              style: const TextStyle(fontSize: 9, color: Colors.black45),
            ),
            Text(
              'Wave Period (s)',
              style:
                  const TextStyle(fontSize: 9, color: AppColors.chartBrown),
            ),
          ],
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 220,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final n = timestamps.length;
              final plotWidth =
                  constraints.maxWidth - _leftReserved - _rightReserved;
              final barWidth = ((plotWidth / n) - 1.0).clamp(1.0, plotWidth);
              final xInterval = (45.0 / barWidth).ceil().clamp(1, n);
              return Stack(
                children: [
                  BarChart(_buildBarData(barWidth, yMaxH, xInterval)),
                  IgnorePointer(child: LineChart(_buildLineData(yMaxP, n))),
                  if (directions.isNotEmpty)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: DirectionArrowPainter(
                          directions: directions,
                          xInterval: xInterval,
                          leftReserved: _leftReserved,
                          rightReserved: _rightReserved,
                          bottomReserved: _bottomReserved,
                          color: const Color(0xCC004D40),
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

  BarChartData _buildBarData(double barWidth, double yMaxH, int xInterval) {
    final groups = <BarChartGroupData>[];
    for (var i = 0; i < timestamps.length; i++) {
      final h = heights[i] ?? 0.0;
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: h,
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
      maxY: yMaxH,
      minY: 0,
      titlesData: FlTitlesData(
        // Left: wave height labels (m) — black to match the coloured bars.
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _leftReserved,
            getTitlesWidget: (value, meta) {
              if (value == meta.min) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  value.toStringAsFixed(1),
                  style:
                      const TextStyle(fontSize: 9, color: Colors.black54),
                  textAlign: TextAlign.right,
                ),
              );
            },
          ),
        ),
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        // Right: reserved but blank — period labels come from the LineChart.
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _rightReserved,
            getTitlesWidget: (_, __) => const SizedBox.shrink(),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _bottomReserved,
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
            final h = heights[i];
            final p = periods[i];
            final lines = [
              '${dt.month}/${dt.day}  ${_pad(dt.hour)}:${_pad(dt.minute)}',
              if (h != null) 'Height: ${h.toStringAsFixed(1)} m',
              if (p != null) 'Period: ${p.toStringAsFixed(0)} s',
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

  LineChartData _buildLineData(double yMaxP, int n) {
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
      titlesData: FlTitlesData(
        // Left: reserved but blank — height labels come from the BarChart.
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _leftReserved,
            getTitlesWidget: (_, __) => const SizedBox.shrink(),
          ),
        ),
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        // Right: wave period labels (s) — brown to match the line.
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _rightReserved,
            getTitlesWidget: (value, meta) {
              if (value == meta.min) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  value.toStringAsFixed(0),
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.chartBrown),
                ),
              );
            },
          ),
        ),
        // Bottom: match reserved size with blank widgets (BarChart shows labels).
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _bottomReserved,
            getTitlesWidget: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      backgroundColor: Colors.transparent,
      // -0.5 / n-0.5 aligns spots with spaceEvenly bar centres.
      minX: -0.5,
      maxX: n - 0.5,
      minY: 0,
      maxY: yMaxP,
      lineTouchData: const LineTouchData(enabled: false),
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
