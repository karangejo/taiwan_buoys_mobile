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

  static const double _rightReserved = 36.0;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Tide Height (cm)',
            style: TextStyle(fontSize: 9, color: Colors.black45),
          ),
        ),
        const SizedBox(height: 2),
        LayoutBuilder(
          builder: (context, constraints) {
            final n = timestamps.length;
            final plotWidth = constraints.maxWidth - _rightReserved;
            final pixelsPerEntry = plotWidth / n.clamp(1, n);
            final xInterval = (45.0 / pixelsPerEntry).ceil().clamp(1, n);

            return SizedBox(
              height: 200,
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
                  titlesData: _buildTitlesData(xInterval),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) =>
                        const FlLine(color: Colors.black12, strokeWidth: 0.5),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => Colors.black87,
                      tooltipRoundedRadius: 6,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final i = spot.x.toInt();
                          if (i < 0 || i >= timestamps.length) return null;
                          final dt = timestamps[i];
                          final h = heights[i];
                          return LineTooltipItem(
                            '${dt.month}/${dt.day}  ${_pad(dt.hour)}:${_pad(dt.minute)}\n'
                            '${h?.toStringAsFixed(0) ?? '-'} cm',
                            const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                height: 1.5),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  FlTitlesData _buildTitlesData(int xInterval) {
    return FlTitlesData(
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
                style: const TextStyle(fontSize: 9, color: Colors.black54),
              ),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 32,
          getTitlesWidget: (value, meta) {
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
          },
        ),
      ),
    );
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
