class Stock {
  final int stockID;
  final String gradeType;
  final String gradeName;
  final double width;
  final double thickness;
  final double length;
  final double weight;
  final int quantity;

  Stock({
    required this.stockID,
    required this.gradeType,
    required this.gradeName,
    required this.width,
    required this.thickness,
    required this.length,
    required this.weight,
    required this.quantity,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      stockID: int.parse(json['stockID'].toString()),
      gradeType: json['GradeType'] ?? "",
      gradeName: json['GradeName'] ?? "",
      width: double.parse(json['Width'].toString()),
      thickness: double.parse(json['Thickness'].toString()),
      length: double.parse(json['Length'].toString()),
      weight: double.parse(json['Weight'].toString()),
      quantity: double.parse(json['Quantity'].toString()).toInt(),
      
    );
  }
}