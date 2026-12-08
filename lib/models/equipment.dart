import 'lab_type.dart';

enum EquipmentCondition {
  baik('Baik'),
  perluKalibrasi('Perlu Kalibrasi'),
  rusakRingan('Rusak Ringan');

  final String label;
  const EquipmentCondition(this.label);
}

class Equipment {
  final String id;
  final String code;
  final String name;
  final LabCategory labCategory;
  final int totalStock;
  int availableStock;
  EquipmentCondition condition;
  final Map<String, String> specs;

  Equipment({
    required this.id,
    required this.code,
    required this.name,
    required this.labCategory,
    required this.totalStock,
    required this.availableStock,
    this.condition = EquipmentCondition.baik,
    this.specs = const {},
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'labCategory': labCategory.name,
        'totalStock': totalStock,
        'availableStock': availableStock,
        'condition': condition.name,
        'specs': Map<String, String>.from(specs),
      };

  factory Equipment.fromJson(Map<String, dynamic> json) {
    final categoryName = json['labCategory'] as String?;
    final conditionName = json['condition'] as String?;
    final rawSpecs = (json['specs'] as Map<String, dynamic>?) ?? {};

    return Equipment(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      labCategory: LabCategory.values.firstWhere(
        (e) => e.name == categoryName,
        orElse: () => LabCategory.kimia,
      ),
      totalStock: (json['totalStock'] as num?)?.toInt() ?? 0,
      availableStock: (json['availableStock'] as num?)?.toInt() ?? 0,
      condition: EquipmentCondition.values.firstWhere(
        (e) => e.name == conditionName,
        orElse: () => EquipmentCondition.baik,
      ),
      specs: rawSpecs.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      ),
    );
  }
}