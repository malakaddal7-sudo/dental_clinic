import 'package:flutter/material.dart';
import 'doctor_colors.dart';
import 'dashboard_screen.dart';
import 'patient_screen.dart';
import 'appointment_screen.dart';
import 'requests_profile_screen.dart';
import 'profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoctorHome extends StatefulWidget {
  const DoctorHome({super.key});
  @override
  State<DoctorHome> createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<DoctorHome> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(), // 0
    PatientListScreen(), // 1
    AppointmentScreen(), // 2
    RequestsScreen(), // 3
    ProfileScreen(), // 4
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: DC.surface,
          border: Border(top: BorderSide(color: DC.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: DC.green,
          unselectedItemColor: DC.textMuted,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_rounded),
              label: 'Patients',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.mark_email_unread_rounded),
              label: 'Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // في DoctorHome، أضف هذا الـ widget لعرض الحجوزات
  Widget _buildAppointments() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('doctors')
          .doc(uid)
          .collection('appointments')
          .orderBy('date', descending: false)
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        final docs = snapshot.data?.docs ?? [];

        // طبيب جديد - ما عنده حجوزات
        if (docs.isEmpty) {
          return const Center(child: Text('لا توجد حجوزات بعد'));
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final date = (data['date'] as Timestamp).toDate();

            return ListTile(
              title: Text(data['patientName'] ?? 'مريض'),
              subtitle: Text('${date.day}/${date.month}/${date.year}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // قبول الحجز
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () => _updateAppointmentStatus(
                      docs[index].id,
                      uid,
                      'confirmed',
                    ),
                  ),
                  // رفض الحجز
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => _updateAppointmentStatus(
                      docs[index].id,
                      uid,
                      'cancelled',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // تحديث حالة الحجز
  Future<void> _updateAppointmentStatus(
    String appointmentId,
    String doctorId,
    String status,
  ) async {
    final batch = FirebaseFirestore.instance.batch();

    // نحدثوا في الكولكشن العام
    batch.update(
      FirebaseFirestore.instance.collection('appointments').doc(appointmentId),
      {'status': status},
    );

    // نحدثوا عند الطبيب
    batch.update(
      FirebaseFirestore.instance
          .collection('doctors')
          .doc(doctorId)
          .collection('appointments')
          .doc(appointmentId),
      {'status': status},
    );

    await batch.commit();
  }
}
