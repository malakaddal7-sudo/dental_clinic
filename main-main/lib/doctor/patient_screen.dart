 
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'doctor_colors.dart';
import 'add_patient_screen.dart';
import 'patient_detail_screen.dart';
 
class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});
  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}
 
class _PatientListScreenState extends State<PatientListScreen> {
  bool _isLoading = true;
  String _search = '';
 
  List<Map<String, dynamic>> _patients = [];
 
  static const List<Color> _avatarColors = [
    Color(0xFF4ADE80),
    Color(0xFF60A5FA),
    Color(0xFFF472B6),
    Color(0xFFFBBF24),
    Color(0xFFA78BFA),
    Color(0xFF34D399),
    Color(0xFFFB923C),
  ];
 
  List<Map<String, dynamic>> get _filtered => _patients
      .where((p) => (p['name'] as String)
          .toLowerCase()
          .contains(_search.toLowerCase()))
      .toList();
 
  @override
  void initState() {
    super.initState();
    _loadPatients();
  }
 
  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        setState(() => _isLoading = false);
        return;
      }
 
      // Load all accepted appointments for this doctor
      final snap = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: uid)
          .where('status', isEqualTo: 'accepted')
          .get();
 
      // Deduplicate patients by patientId
      final Map<String, Map<String, dynamic>> seen = {};
      int colorIndex = 0;
 
      for (final doc in snap.docs) {
        final data = doc.data();
        final patientId = data['patientId'] as String? ?? doc.id;
        if (!seen.containsKey(patientId)) {
          final name = data['patientName'] ?? 'Patient';
          final initials = (name as String)
              .trim()
              .split(' ')
              .where((s) => s.isNotEmpty)
              .map((s) => s[0])
              .take(2)
              .join()
              .toUpperCase();
 
          // Try to get next appointment date
          final ts = data['date'] as Timestamp?;
          String nextVisit = '';
          if (ts != null) {
            final dt = ts.toDate();
            nextVisit = '${dt.day} ${_monthName(dt.month)} ${dt.year}';
          }
 
          seen[patientId] = {
            'id': patientId,
            'name': name,
            'init': initials.isNotEmpty ? initials : '?',
            'color': _avatarColors[colorIndex % _avatarColors.length],
            'nextVisit': nextVisit,
            'phone': '',
            'age': '',
          };
          colorIndex++;
        }
      }
 
      // Try to enrich with patient profile data
      for (final entry in seen.entries) {
        try {
          final patDoc = await FirebaseFirestore.instance
              .collection('patients')
              .doc(entry.key)
              .get();
          if (patDoc.exists) {
            final pd = patDoc.data()!;
            seen[entry.key]!['phone'] = pd['phone'] ?? '';
            seen[entry.key]!['age'] = pd['age']?.toString() ?? '';
          }
        } catch (_) {}
      }
 
      _patients = seen.values.toList();
    } catch (e) {
      debugPrint('Error loading patients: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }
 
  String _monthName(int m) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[m - 1];
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('My Patients',
            style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: DC.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: DC.green),
            onPressed: _loadPatients,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.person_add_rounded, color: DC.green),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddPatientScreen())),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DC.green))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    style: const TextStyle(color: DC.text),
                    decoration: InputDecoration(
                      hintText: 'Search patients...',
                      hintStyle: const TextStyle(color: DC.textMuted),
                      prefixIcon: const Icon(Icons.search, color: DC.green, size: 20),
                      filled: true,
                      fillColor: DC.card,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.green, width: 1.5),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        '${_filtered.length} patient${_filtered.length == 1 ? '' : 's'}',
                        style: const TextStyle(color: DC.textSub, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _patients.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.people_outline_rounded,
                                  color: DC.textMuted, size: 56),
                              SizedBox(height: 12),
                              Text('No patients yet',
                                  style: TextStyle(
                                      color: DC.text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 6),
                              Text(
                                'Patients will appear here once you\naccept their appointment requests.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: DC.textSub, fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : _filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.search_off_rounded,
                                      color: DC.textMuted, size: 48),
                                  SizedBox(height: 12),
                                  Text('No patients found',
                                      style: TextStyle(color: DC.textSub)),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              physics: const BouncingScrollPhysics(),
                              itemCount: _filtered.length,
                              itemBuilder: (context, i) =>
                                  _buildCard(context, _filtered[i]),
                            ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: DC.green,
        foregroundColor: Colors.black,
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AddPatientScreen())),
        child: const Icon(Icons.person_add_rounded),
      ),
    );
  }
 
  Widget _buildCard(BuildContext context, Map<String, dynamic> p) {
    final color = p['color'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: DC.cardDecoration,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Hero(
          tag: 'patient_${p['name']}',
          child: CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(0.15),
            child: Text(p['init'] as String,
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
        ),
        title: Text(p['name'] as String,
            style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            if ((p['phone'] as String).isNotEmpty)
              Text(p['phone'] as String,
                  style: const TextStyle(color: DC.textSub, fontSize: 11)),
            if ((p['nextVisit'] as String).isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, color: DC.green, size: 11),
                  const SizedBox(width: 4),
                  Text('Next: ${p['nextVisit']}',
                      style: const TextStyle(color: DC.green, fontSize: 11)),
                ],
              ),
            ],
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded,
            color: DC.textMuted, size: 18),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => PatientDetailScreen(
            name: p['name'] as String,
            initials: p['init'] as String,
            avatarColor: color,
          ),
        )),
      ),
    );
  }
}