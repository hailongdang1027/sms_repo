import 'package:hive/hive.dart';

part 'partner_model.g.dart';

@HiveType(typeId: 1)
class PartnerModel extends HiveObject {
  @HiveField(0)
  final String msisdn;

  @HiveField(1)
  final String? keyDecrypt; // Optional field for avatar URL

  PartnerModel({
    required this.msisdn,
    required this.keyDecrypt,
  });
}
