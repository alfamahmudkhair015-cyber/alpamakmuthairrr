class CarouselItem {
  final String id;
  final String title;
  final String location;
  final String country;
  final String imageUrl;
  final double rating;
  final int reviews;
  final String price;
  final String currency;
  final bool isFavorite;
  final String? description;
  final String? category;

  CarouselItem({
    required this.id,
    required this.title,
    required this.location,
    required this.country,
    required this.imageUrl,
    required this.rating,
    required this.reviews,
    required this.price,
    this.currency = 'Rp',
    this.isFavorite = false,
    this.description,
    this.category,
  });

  CarouselItem copyWith({
    String? id,
    String? title,
    String? location,
    String? country,
    String? imageUrl,
    double? rating,
    int? reviews,
    String? price,
    String? currency,
    bool? isFavorite,
    String? description,
    String? category,
  }) {
    return CarouselItem(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      country: country ?? this.country,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
      category: category ?? this.category,
    );
  }
}
