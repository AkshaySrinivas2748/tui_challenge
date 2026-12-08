import 'package:flutter/foundation.dart';

@immutable
class DestinationCity {
  const DestinationCity({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DestinationCity &&
        other.name == name &&
        other.imageUrl == imageUrl;
  }

  @override
  int get hashCode => Object.hash(name, imageUrl);
}
