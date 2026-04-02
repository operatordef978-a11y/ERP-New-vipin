class InstitutionModel {
  final String id;
  final String name;
  final String? code; // college only
  final String type; // 'school' or 'college'

  InstitutionModel({
    required this.id,
    required this.name,
    this.code,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'code': code, 'type': type};
  }

  factory InstitutionModel.fromJson(Map<String, dynamic> json) {
    return InstitutionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String?,
      type: json['type'] as String,
    );
  }
}
