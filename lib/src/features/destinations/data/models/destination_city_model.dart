import '../../../../core/app_config/app_config.dart';
import '../../domain/entities/destination_city.dart';

class DestinationCityModel {
  const DestinationCityModel({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  factory DestinationCityModel.fromJson(Map<String, dynamic> json) {
    final source = (json['imageUrl'] ?? json['image_url']) as String;
    final imgUrl =
        !source.startsWith('http://') && !source.startsWith('https://')
        ? "${ApiConfig.baseUrl}$source"
        : source;
    return DestinationCityModel(name: json['name'] as String, imageUrl: imgUrl);
  }

  DestinationCity toEntity() {
    return DestinationCity(name: name, imageUrl: imageUrl);
  }
}
