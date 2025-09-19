import 'package:hive/hive.dart';
import 'package:secure_sms/core/model/chat_model.dart';
import 'package:secure_sms/core/model/partner_model.dart';

import '../../../common/global/global_para.dart';

class HivePartnerRepo {

  Future<void> initializeHivePartner() async {
    // Đăng ký adapter nếu chưa đăng ký
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(PartnerModelAdapter());
    }
    // Mở box
    await Hive.openBox<PartnerModel>(partnerBoxName);
  }

  Future<void> addPartner(String key, PartnerModel value) async {
    final box = Hive.box<PartnerModel>(partnerBoxName);
    await box.put(key, value); // key có thể là msisdn
  }

  PartnerModel? getPartner(String msisdn) {
    final box = Hive.box<PartnerModel>(partnerBoxName);
    return box.get(msisdn);
  }

  List<PartnerModel> getAllPartner() {
    final box = Hive.box<PartnerModel>(partnerBoxName);
    return box.values.toList();
  }

  Future<void> deletePartner(String msisdn) async {
    final box = Hive.box<PartnerModel>(partnerBoxName);
    await box.delete(msisdn);
  }

  Future<void> clearAll() async {
    final box = Hive.box<PartnerModel>(partnerBoxName);
    await box.clear();
  }
}
