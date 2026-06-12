import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/location.dart';
import '../providers/locations_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/load_state.dart';
import '../services/api_service.dart';
import '../widgets/app_header.dart';
import '../config/theme.dart';
import 'chart_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LocationsProvider(context.read<ApiService>())..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationsProvider>();
    final strings = context.watch<LocaleProvider>().strings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(),
          Expanded(
            child: switch (provider.state) {
              LoadState.loading || LoadState.idle => Center(
                  child: Text(strings.loading),
                ),
              LoadState.error => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(strings.errorLoading),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => provider.load(),
                        child: Text(strings.retry),
                      ),
                    ],
                  ),
                ),
              LoadState.loaded => _LocationList(locations: provider.locations),
            },
          ),
        ],
      ),
    );
  }
}

class _LocationList extends StatelessWidget {
  final List<Location> locations;
  const _LocationList({required this.locations});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final strings = locale.strings;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: locations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, i) {
        final loc = locations[i];
        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Text(
                strings.locationDisplayName(loc.name, loc.chineseName)
                    .substring(0, 1)
                    .toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              strings.locationDisplayName(loc.name, loc.chineseName),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${strings.latitude}: ${loc.latitude.toStringAsFixed(4)}  '
              '${strings.longitude}: ${loc.longitude.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.primary,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChartScreen(location: loc),
              ),
            ),
          ),
        );
      },
    );
  }
}
