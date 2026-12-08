import '../../../../core/app_config/app_config.dart';
import '../../domain/entities/destination_city.dart';

class DestinationCityModel {
  const DestinationCityModel({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  factory DestinationCityModel.fromJson(Map<String, dynamic> json) {
    final name = _readNonEmptyString(json, 'name');
    final rawSource = json.containsKey('imageUrl')
        ? json['imageUrl']
        : json['image_url'];

    if (rawSource is! String || rawSource.trim().isEmpty) {
      throw const FormatException(
        'Expected non-empty string for "imageUrl" or "image_url" in destination city.',
      );
    }

    final resolvedUrl = _resolveImageUrl(rawSource.trim());

    return DestinationCityModel(name: name, imageUrl: resolvedUrl);
  }

  DestinationCity toEntity() {
    return DestinationCity(name: name, imageUrl: imageUrl);
  }

  static String _readNonEmptyString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Expected non-empty string for "$key" in destination city.',
      );
    }
    return value.trim();
  }

  static String _resolveImageUrl(String source) {
    final parsedSource = Uri.tryParse(source);
    if (parsedSource != null && parsedSource.hasScheme) {
      return source;
    }

    final base = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl
        : '${ApiConfig.baseUrl}/';
    final normalizedPath = source.startsWith('/')
        ? source.substring(1)
        : source;
    return Uri.parse(base).resolve(normalizedPath).toString();
  }
}
