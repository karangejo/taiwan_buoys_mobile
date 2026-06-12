import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/locale_provider.dart';

class AppHeader extends StatelessWidget {
  final String? subtitle;
  final bool showBack;

  const AppHeader({super.key, this.subtitle, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final strings = localeProvider.strings;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.headerGreenTop,
            AppColors.headerBrownMid,
            AppColors.headerBlueBot,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 22),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  const Spacer(),
                  _LocaleButton(
                    label: 'English',
                    value: 'en',
                    provider: localeProvider,
                  ),
                  const Text('/', style: TextStyle(color: Colors.white54)),
                  _LocaleButton(
                    label: '中文',
                    value: 'zh-TW',
                    provider: localeProvider,
                  ),
                ],
              ),
            ),
            Image.asset(
              'assets/images/lighthouse-transparent.png',
              width: 72,
              height: 72,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle ?? strings.appTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 3,
              color: AppColors.headerBlueBot,
            ),
          ],
        ),
      ),
    );
  }
}

class _LocaleButton extends StatelessWidget {
  final String label;
  final String value;
  final LocaleProvider provider;

  const _LocaleButton({
    required this.label,
    required this.value,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final active = provider.locale == value;
    return TextButton(
      onPressed: () => provider.setLocale(value),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : Colors.white54,
          fontWeight: active ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
    );
  }
}
