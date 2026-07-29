class GradeSummary {
  final String gradeName;
  final double tons;

  GradeSummary({required this.gradeName, required this.tons});

  factory GradeSummary.fromJson(Map<String, dynamic> json) {
    return GradeSummary(
      gradeName: json['gradeName'],
      tons: double.parse(json['tons'].toString()),
    );
  }
}