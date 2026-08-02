import 'package:flutter/foundation.dart';

@immutable
class Mandal {
  const Mandal({
    required this.id,
    required this.name,
    this.nameTe,
    this.nameHi,
    required this.districtId,
  });

  final String id;
  final String name;
  final String? nameTe;
  final String? nameHi;
  final String districtId;

  factory Mandal.fromJson(Map<String, dynamic> json) => Mandal(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        nameTe: json['nameTe']?.toString(),
        nameHi: json['nameHi']?.toString(),
        districtId: json['districtId']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameTe': nameTe,
        'nameHi': nameHi,
        'districtId': districtId,
      };
}

@immutable
class Locality {
  const Locality({
    required this.id,
    required this.name,
    this.nameTe,
    this.nameHi,
    required this.mandalId,
  });

  final String id;
  final String name;
  final String? nameTe;
  final String? nameHi;
  final String mandalId;

  factory Locality.fromJson(Map<String, dynamic> json) => Locality(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        nameTe: json['nameTe']?.toString(),
        nameHi: json['nameHi']?.toString(),
        mandalId: json['mandalId']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameTe': nameTe,
        'nameHi': nameHi,
        'mandalId': mandalId,
      };
}
