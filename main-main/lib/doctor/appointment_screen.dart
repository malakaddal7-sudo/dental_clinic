import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'doctor_colors.dart';
import 'add_appointment_screen.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    print('🔥 Doctor UID: ${FirebaseAuth.instance.currentUser?.uid}');
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // ─── Update status in both collections ──────────────────────────────────────
  Future<void> _updateStatus(String appointmentId, String status) async {
    final batch = FirebaseFirestore.instance.batch();

    // 1. في appointments/ العام
    batch.update(
      FirebaseFirestore.instance.collection('appointments').doc(appointmentId),
      {'status': status},
    );

    // 2. في doctors/{uid}/appointments/
    batch.update(
      FirebaseFirestore.instance
          .collection('doctors')
          .doc(_uid)
          .collection('appointments')
          .doc(appointmentId),
      {'status': status},
    );

    await batch.commit();
  }

  // ─── Stream from Firestore ───────────────────────────────────────────────────
  Stream<QuerySnapshot> _stream(String status) {
    var query = FirebaseFirestore.instance
        .collection('doctors')
        .doc(_uid)
        .collection('appointments')
        .orderBy('date', descending: status == 'completed');

    if (status == 'pending') {
      return query.where('status', isEqualTo: 'pending').snapshots();
    } else if (status == 'confirmed') {
      return query.where('status', isEqualTo: 'confirmed').snapshots();
    } else {
      return query.where('status', isEqualTo: 'completed').snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text(
          'Schedule',
          style: TextStyle(color: DC.text, fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              Container(height: 1, color: DC.border),
              TabBar(
                controller: _tabs,
                indicatorColor: DC.green,
                labelColor: DC.green,
                unselectedLabelColor: DC.textSub,
                indicatorWeight: 2,
                tabs: const [
                  Tab(text: 'Pending'),
                  Tab(text: 'Confirmed'),
                  Tab(text: 'Past'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildStreamList('pending', showActions: true),
          _buildStreamList('confirmed', showActions: false),
          _buildStreamList('completed', showActions: false),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: DC.green,
        foregroundColor: Colors.black,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddAppointmentScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // ─── Stream list builder ─────────────────────────────────────────────────────
  Widget _buildStreamList(String status, {required bool showActions}) {
    return StreamBuilder<QuerySnapshot>(
      stream: _stream(status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: DC.green),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: DC.textMuted,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  status == 'pending'
                      ? 'No pending requests'
                      : status == 'confirmed'
                      ? 'No confirmed appointments'
                      : 'No past appointments',
                  style: const TextStyle(color: DC.textSub),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _buildCard(docs[i].id, data, showActions: showActions);
          },
        );
      },
    );
  }

  // ─── Card ────────────────────────────────────────────────────────────────────
  Widget _buildCard(
    String docId,
    Map<String, dynamic> data, {
    required bool showActions,
  }) {
    final status = data['status'] ?? 'pending';
    final col = _statusColor(status);

    DateTime? date;
    if (data['date'] != null) {
      date = (data['date'] as Timestamp).toDate();
    }

    final dateStr = date != null
        ? '${date.day}/${date.month}/${date.year}'
        : '—';
    final timeStr = data['time'] ?? '—';
    final patientName = data['patientName'] ?? 'Patient';
    final service = data['service'] ?? '—';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: DC.cardDecoration,
      child: Column(
        children: [
          Row(
            children: [
              // Date / time column
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    dateStr,
                    style: const TextStyle(color: DC.textSub, fontSize: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeStr,
                    style: const TextStyle(
                      color: DC.text,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                width: 1,
                height: 38,
                color: DC.border,
              ),
              // Avatar
              CircleAvatar(
                radius: 18,
                backgroundColor: col.withOpacity(0.12),
                child: Text(
                  patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P',
                  style: TextStyle(color: col, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              // Name + service
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: const TextStyle(
                        color: DC.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      service,
                      style: const TextStyle(color: DC.textSub, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: col.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: col.withOpacity(0.3)),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: col,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // ─── أزرار القبول / الرفض فقط للـ pending ─────────────────────────
          if (showActions) ...[
            const SizedBox(height: 10),
            Container(height: 1, color: DC.border),
            const SizedBox(height: 10),
            Row(
              children: [
                // زر القبول
                Expanded(
                  child: GestureDetector(
                    onTap: () => _updateStatus(docId, 'confirmed'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: DC.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: DC.green.withOpacity(0.4)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, color: DC.green, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Accept',
                            style: TextStyle(
                              color: DC.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // زر الرفض
                Expanded(
                  child: GestureDetector(
                    onTap: () => _updateStatus(docId, 'cancelled'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.close_rounded,
                            color: Colors.red,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Decline',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'confirmed':
        return DC.green;
      case 'pending':
        return DC.warning;
      case 'completed':
        return DC.textMuted;
      case 'cancelled':
        return Colors.red;
      default:
        return DC.info;
    }
  }
}
