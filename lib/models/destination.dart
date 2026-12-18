class Destination {
  final int? id;
  final String name;
  final String category;
  final String description;
  final String location;
  final String hours;
  final String ticket;
  final String address;
  final int ticketPrice;
  final double rating;
  final String imagePath;

  const Destination({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.location,
    required this.hours,
    required this.ticket,
    required this.address,
    required this.ticketPrice,
    required this.rating,
    required this.imagePath,
  });

  // Mengubah objek Destination menjadi Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'description': description,
      'location': location,
      'hours': hours,
      'ticket': ticket,
      'address': address,
      'ticketPrice': ticketPrice,
      'rating': rating,
      'imagePath': imagePath,
    };
  }

  // Mengubah data Map menjadi objek Destination
  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      location: map['location'] as String,
      hours: map['hours'] as String,
      ticket: map['ticket'] as String,
      address: map['address'] as String,
      ticketPrice: map['ticketPrice'] as int,
      rating: (map['rating'] as num).toDouble(),
      imagePath: map['imagePath'] as String,
    );
  }
}
