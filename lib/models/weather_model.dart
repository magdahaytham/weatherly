class HourlyWeatherModel {
  final DateTime time;
  final double temperature;
  final int weatherCode;

  const HourlyWeatherModel({
    required this.time,
    required this.temperature,
    required this.weatherCode,
  });

  factory HourlyWeatherModel.fromJson(Map<String, dynamic> json) {
    return HourlyWeatherModel(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature_2m'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
    );
  }
}

class WeatherModel {
  final double temperature;
  final int humidity;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final List<HourlyWeatherModel> hourlyForecast;

  const WeatherModel({
    required this.temperature,
    required this.humidity,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    required this.hourlyForecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final hourlyData = json['hourly'] as Map<String, dynamic>;

    final times = hourlyData['time'] as List;
    final temperatures = hourlyData['temperature_2m'] as List;
    final weatherCodes = hourlyData['weather_code'] as List;

    final count = [
      times.length,
      temperatures.length,
      weatherCodes.length,
    ].reduce((a, b) => a < b ? a : b);

    final hourlyForecast = List.generate(count > 24 ? 24 : count, (index) {
      return HourlyWeatherModel.fromJson({
        'time': times[index],
        'temperature_2m': temperatures[index],
        'weather_code': weatherCodes[index],
      });
    });

    return WeatherModel(
      temperature: (json['current']['temperature_2m'] as num).toDouble(),
      humidity: (json['current']['relative_humidity_2m'] as num).toInt(),
      weatherCode: (json['current']['weather_code'] as num).toInt(),
      maxTemperature: (json['daily']['temperature_2m_max'][0] as num)
          .toDouble(),
      minTemperature: (json['daily']['temperature_2m_min'][0] as num)
          .toDouble(),
      hourlyForecast: hourlyForecast,
    );
  }
}
