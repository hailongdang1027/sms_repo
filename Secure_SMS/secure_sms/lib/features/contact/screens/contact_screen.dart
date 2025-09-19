import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../common/global/global_para.dart';
import '../../../components/my_appbar.dart';
import '../../../components/my_header.dart';
import '../../../components/svg_icon.dart';
import '../../../core/logic/logic_utils.dart';
import '../../chat/screens/chat_screen.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadContacts();

    // update last time login
    hiveUserRepo.updateLastLoginTime();

    searchController.addListener(() {
      filterContacts(searchController.text.trim());
    });
  }

  void loadContacts() async {
    final list = await getContacts();
    setState(() {
      contacts = list;
      filteredContacts = list;
    });
  }

  Future<bool> requestContactPermission() async {
    var status = await Permission.contacts.status;
    if (!status.isGranted) {
      status = await Permission.contacts.request();
    }
    return status.isGranted;
  }

  Future<List<Contact>> getContacts() async {
    if (!await requestContactPermission()) return [];

    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
    );

    final validContacts = contacts.where((c) => c.phones.isNotEmpty).toList();
    return validContacts;
  }

  void filterContacts(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    setState(() {
      if (!hasNonDigit(query)) {
        print("Lọc theo số điện thoại: $query");
        // Lọc theo số
        final digits = query.replaceAll(RegExp(r'\D'), '');
        filteredContacts = contacts.where((c) {
          final phone = c.phones.isNotEmpty
              ? c.phones.first.number.replaceAll(RegExp(r'\D'), '')
              : '';
          return phone.contains(digits);
        }).toList();
      } else {
        print("Lọc theo tên: $query");
        // Lọc theo tên
        final normalizedNameQuery = normalizeText(normalizedQuery);
        filteredContacts = contacts.where((c) {
          final name = normalizeText(c.displayName);
          return name.contains(normalizedNameQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppbar(
        header: MyHeader(
          hasBorderBottom: true,
          hasBackLeftPosition: true,
          hasBackRightPosition: false,
          name: "Liên hệ",
          size: 18,
        ),
      ),
      body: Column(
        children: [
          // Thanh search
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Tìm theo tên hoặc số điện thoại",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredContacts.isEmpty
                ? const Center(child: Text("Không có liên hệ"))
                : ListView.separated(
                    itemCount: filteredContacts.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final contact = filteredContacts[index];
                      final phone = contact.phones.isNotEmpty
                          ? contact.phones.first.number
                          : "";
                      return ListTile(
                        title: Text(contact.displayName),
                        subtitle: Text(phone),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ChatScreen(msisdn: normalizePhone(phone)),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
