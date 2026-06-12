class AppLocalizations {
  final String locale;
  const AppLocalizations(this.locale);

  bool get _zh => locale == 'zh-TW';

  String get appTitle => _zh ? '台灣浮標' : 'Taiwan Buoys';
  String get selectBuoy => _zh ? '請選擇一個浮標' : 'Please Select a Buoy';
  String get waveData48 => _zh ? '過去48小時波浪資料' : 'Wave Data for Last 48hrs';
  String get windData48 => _zh ? '過去48小時風速資料' : 'Wind Data for Last 48hrs';
  String get tideData => _zh ? '潮汐資料' : 'Tide Data';
  String get waveForecast => _zh ? '波浪預報' : 'Wave Forecast';
  String get windForecast => _zh ? '風速預報' : 'Wind Forecast';
  String get waveHeight => _zh ? '波高（米）' : 'Wave Height (m)';
  String get wavePeriod => _zh ? '波浪週期（秒）' : 'Wave Period (s)';
  String get windSpeed => _zh ? '風速（節）' : 'Wind Speed (kts)';
  String get tideCm => _zh ? '潮高（厘米）' : 'Tide (cm)';
  String get colorLegend => _zh ? '圖表顏色代表星期' : 'Colors represent days of the week';
  String get latitude => _zh ? '緯度' : 'Lat';
  String get longitude => _zh ? '經度' : 'Lng';
  String get loading => _zh ? '載入中...' : 'Loading...';
  String get errorLoading => _zh ? '載入失敗' : 'Failed to load data';
  String get retry => _zh ? '重試' : 'Retry';
  String get noData => _zh ? '無資料' : 'No data';

  List<String> get dayNames => _zh
      ? ['週一', '週二', '週三', '週四', '週五', '週六', '週日']
      : ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  String locationDisplayName(String name, String chineseName) =>
      _zh ? chineseName : name;
}
