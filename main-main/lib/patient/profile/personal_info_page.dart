// lib/patient/profile/personal_info_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bar_widget.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});
  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  bool _editing = false;
  bool _loading = true;

  String _fullName = '';
  String _firstName = '';
  String _lastName = '';
  String _dob = '';
  String _gender = '';
  String _bloodType = '';
  String _email = '';
  String _phone = '';
  String _wilaya = '';
  String _city = '';
  String _address = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          setState(() {
            _firstName = data['firstName'] ?? '';
            _lastName = data['lastName'] ?? '';
            _fullName = '$_firstName $_lastName'.trim().toUpperCase();
            _dob = data['dateOfBirth'] ?? '';
            _gender = data['gender'] ?? '';
            _bloodType = data['bloodType'] ?? '';
            _email = data['email'] ?? '';
            _phone = data['phone'] ?? '';
            _wilaya = data['wilaya'] ?? '';
            _city = data['city'] ?? '';
            _address = data['address'] ?? data['streetAddress'] ?? '';
          });
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Column(children: [
            CustomAppBar(
              title: 'Personal Info',
              action: GestureDetector(
                onTap: () => setState(() => _editing = !_editing),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _editing
                        ? AppColors.neonTeal
                        : AppColors.neonTeal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_editing ? 'Save' : 'Edit',
                      style: TextStyle(
                          color: _editing
                              ? Colors.black
                              : AppColors.neonTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.neonTeal))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        // Avatar
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: AppColors.cardDecoration,
                          child: Column(children: [
                            Stack(children: [
                              Container(
                                width: 80, height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.neonTeal.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.neonTeal, width: 2),
                                ),
                                child: const Icon(Icons.person_rounded,
                                    size: 44, color: AppColors.neonTeal),
                              ),
                              if (_editing)
                                Positioned(bottom: 0, right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                        color: AppColors.neonTeal,
                                        shape: BoxShape.circle),
                                    child: const Icon(Icons.camera_alt_rounded,
                                        size: 14, color: Colors.black),
                                  ),
                                ),
                            ]),
                            const SizedBox(height: 8),
                            Text(_fullName.isNotEmpty ? _fullName : 'PATIENT',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.text, fontSize: 16)),
                          ]),
                        ),
                        const SizedBox(height: 16),
                        _infoSection('Basic Info', [
                          _field('First Name', _firstName,
                              Icons.person_rounded, _editing),
                          _field('Last Name', _lastName,
                              Icons.person_rounded, _editing),
                          _field('Date of Birth', _dob,
                              Icons.cake_rounded, _editing),
                          _field('Gender', _gender,
                              Icons.wc_rounded, false),
                          _field('Blood Type', _bloodType.isNotEmpty ? _bloodType : '—',
                              Icons.bloodtype_rounded, false),
                        ]),
                        const SizedBox(height: 16),
                        _infoSection('Contact', [
                          _field('Email', _email,
                              Icons.email_rounded, _editing),
                          _field('Phone', _phone.isNotEmpty ? '+213 $_phone' : '—',
                              Icons.phone_rounded, _editing),
                        ]),
                        const SizedBox(height: 16),
                        _infoSection('Address', [
                          _field('Wilaya', _wilaya,
                              Icons.map_rounded, _editing),
                          _field('City', _city,
                              Icons.location_city_rounded, _editing),
                          _field('Address', _address,
                              Icons.home_rounded, _editing),
                        ]),
                      ]),
                    ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _infoSection(String title, List<Widget> fields) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.bold,
            color: AppColors.neonTeal)),
      ),
      Container(
        decoration: AppColors.cardDecoration,
        child: Column(children: fields),
      ),
    ]);
  }

  Widget _field(String label, String value,
      IconData icon, bool editable) {
    if (editable) {
      return ListTile(
        leading: Icon(icon, color: AppColors.neonTeal, size: 20),
        title: TextFormField(
          initialValue: value,
          style: const TextStyle(color: AppColors.text, fontSize: 15),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(
                color: AppColors.textMuted, fontSize: 12),
            border: InputBorder.none,
          ),
        ),
      );
    }
    return ListTile(
      leading: Icon(icon, color: AppColors.neonTeal, size: 20),
      title: Text(label, style: const TextStyle(
          color: AppColors.textMuted, fontSize: 12)),
      subtitle: Text(value.isNotEmpty ? value : '—', style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w500, fontSize: 15)),
    );
  }
}