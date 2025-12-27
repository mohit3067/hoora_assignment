import 'package:equatable/equatable.dart';

class ServiceModel extends Equatable {
  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;

  const ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      thumbnail: json['thumbnail'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'thumbnail': thumbnail,
    };
  }

  @override
  List<Object?> get props => [id, title, description, price, thumbnail];
}
