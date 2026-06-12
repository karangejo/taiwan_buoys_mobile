import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/location.dart';
import '../models/location_chart_data.dart';
import '../providers/chart_data_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/load_state.dart';
import '../services/api_service.dart';
import '../widgets/app_header.dart';
import '../widgets/day_color_legend.dart';
import '../widgets/wave_chart.dart';
import '../widgets/wind_chart.dart';
import '../widgets/tide_chart.dart';
import '../config/theme.dart';

class ChartScreen extends StatelessWidget {
  final Location location;

  const ChartScreen({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final strings = context.read<LocaleProvider>().strings;
    return ChangeNotifierProvider(
      create: (_) =>
          ChartDataProvider(context.read<ApiService>())..load(location.name),
      child: _ChartView(
        location: location,
        title: strings.locationDisplayName(location.name, location.chineseName),
      ),
    );
  }
}

class _ChartView extends StatelessWidget {
  final Location location;
  final String title;

  const _ChartView({required this.location, required this.title});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChartDataProvider>();
    final strings = context.watch<LocaleProvider>().strings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(subtitle: title),
          Expanded(
            child: switch (provider.state) {
              LoadState.loading || LoadState.idle => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(strings.loading),
                    ],
                  ),
                ),
              LoadState.error => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(strings.errorLoading),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => provider.load(location.name),
                        child: Text(strings.retry),
                      ),
                    ],
                  ),
                ),
              LoadState.loaded => _ChartBody(data: provider.data!),
            },
          ),
        ],
      ),
    );
  }
}

class _ChartBody extends StatelessWidget {
  final LocationChartData data;

  const _ChartBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LocaleProvider>().strings;
    final loc = data.location;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Text(
              '${strings.latitude}: ${loc.latitude.toStringAsFixed(4)}  '
              '${strings.longitude}: ${loc.longitude.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          const DayColorLegend(),
          _sectionHeading(context, strings.waveData48),
          WaveChart(
            timestamps: data.buoy.map((e) => e.dateTime).toList(),
            heights: data.buoy.map((e) => e.waveHeight).toList(),
            periods: data.buoy.map((e) => e.wavePeriod).toList(),
          ),
          _sectionHeading(context, strings.windData48),
          WindChart(
            timestamps: data.buoy.map((e) => e.dateTime).toList(),
            values: data.buoy.map((e) => e.windSpeedKnots).toList(),
          ),
          _sectionHeading(context, strings.tideData),
          TideChart(
            timestamps: data.tide.map((e) => e.time).toList(),
            heights: data.tide.map((e) => e.height).toList(),
          ),
          _sectionHeading(context, strings.waveForecast),
          WaveChart(
            timestamps: data.forecast.map((e) => e.dateTime).toList(),
            heights: data.forecast.map((e) => e.waveHeight).toList(),
            periods: data.forecast.map((e) => e.wavePeriod).toList(),
          ),
          _sectionHeading(context, strings.windForecast),
          WindChart(
            timestamps: data.forecast.map((e) => e.dateTime).toList(),
            values: data.forecast.map((e) => e.windSpeed).toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
