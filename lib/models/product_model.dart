

class Product {
  int? id;
  int? price;
  String? title;
  String? description;
  String? slug;


  Product({
    this.id,
    this.price,
    this.title,
    this.description,
    this.slug,

  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    price: json['price'],
    title: json['title'],
    description: json['description'],
    slug: json['slug'],

  );
}

