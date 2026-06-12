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
          if (provider.state != LoadState.loaded)
            AppHeader(subtitle: title, showBack: true),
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
              LoadState.loaded => _ChartBody(data: provider.data!, title: title),
            },
          ),
        ],
      ),
    );
  }
}

class _ChartBody extends StatelessWidget {
  final LocationChartData data;
  final String title;

  const _ChartBody({required this.data, required this.title});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LocaleProvider>().strings;
    final loc = data.location;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(subtitle: title, showBack: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Text(
              '${strings.latitude}: ${loc.latitude.toStringAsFixed(4)}  '
              '${strings.longitude}: ${loc.longitude.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          const DayColorLegend(),
          _chartSection(
            context,
            strings.waveData48,
            WaveChart(
              timestamps: data.buoy.map((e) => e.dateTime).toList(),
              heights: data.buoy.map((e) => e.waveHeight).toList(),
              periods: data.buoy.map((e) => e.wavePeriod).toList(),
              directions: data.buoy.map((e) => e.waveDirection).toList(),
            ),
          ),
          _chartSection(
            context,
            strings.windData48,
            WindChart(
              timestamps: data.buoy.map((e) => e.dateTime).toList(),
              values: data.buoy.map((e) => e.windSpeedKnots).toList(),
              directions: data.buoy.map((e) => e.windDirection).toList(),
            ),
          ),
          _chartSection(
            context,
            strings.tideData,
            TideChart(
              timestamps: data.tide.map((e) => e.time).toList(),
              heights: data.tide.map((e) => e.height).toList(),
            ),
          ),
          _chartSection(
            context,
            strings.waveForecast,
            WaveChart(
              timestamps: data.forecast.map((e) => e.dateTime).toList(),
              heights: data.forecast.map((e) => e.waveHeight).toList(),
              periods: data.forecast.map((e) => e.wavePeriod).toList(),
              directions: data.forecast.map((e) => e.waveDirection).toList(),
            ),
          ),
          _chartSection(
            context,
            strings.windForecast,
            WindChart(
              timestamps: data.forecast.map((e) => e.dateTime).toList(),
              values: data.forecast.map((e) => e.windSpeed).toList(),
              directions: data.forecast.map((e) => e.windDirection).toList(),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _chartSection(BuildContext context, String heading, Widget chart) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              heading,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: chart,
          ),
        ],
      ),
    );
  }
}
