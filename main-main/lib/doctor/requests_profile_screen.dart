import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'doctor_colors.dart';
 
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}
 
class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _isLoading = true;
 
  List<Map<String, dynamic>> _pending = [];
  List<Map<String, dynamic>> _accepted = [];
  List<Map<String, dynamic>> _refused = [];
 
  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _loadRequests();
  }
 
  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
 
  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        setState(() => _isLoading = false);
        return;
      }
 
      final snap = await FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();
 
      final all = snap.docs.map((d) {
        final data = d.data();
        final ts = data['date'] as Timestamp?;
        String dateStr = '';
        String timeStr = data['time'] ?? '';
        if (ts != null) {
          final dt = ts.toDate();
          dateStr = '${dt.day} ${_monthName(dt.month)} ${dt.year}';
          if (timeStr.isEmpty) {
            timeStr = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          }
        }
        final name = data['patientName'] ?? 'Patient';
        final initials = name.isNotEmpty
            ? name.trim().split(' ').where((s) => s.isNotEmpty).map((s) => s[0]).take(2).join()
            : '?';
        return {
          'id': d.id,
          'patient': name,
          'initials': initials.toUpperCase(),
          'date': dateStr,
          'time': timeStr,
          'type': data['service'] ?? 'Appointment',
          'reason': data['reason'] ?? '',
          'status': data['status'] ?? 'pending',
        };
      }).toList();
 
      _pending = all.where((r) => r['status'] == 'pending').toList();
      _accepted = all.where((r) => r['status'] == 'accepted').toList();
      _refused = all.where((r) => r['status'] == 'refused').toList();
    } catch (e) {
      debugPrint('Error loading requests: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }
 
  String _monthName(int m) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[m - 1];
  }
 
  Future<void> _accept(Map<String, dynamic> r) async {
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(r['id'] as String)
          .update({'status': 'accepted'});
 
      setState(() {
        _pending.removeWhere((x) => x['id'] == r['id']);
        _accepted.insert(0, {...r, 'status': 'accepted'});
      });
 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle, color: DC.green),
            const SizedBox(width: 8),
            Text('${r['patient']}\'s appointment accepted',
                style: const TextStyle(color: DC.text)),
          ]),
          backgroundColor: DC.card,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: DC.border),
          ),
        ));
      }
    } catch (e) {
      debugPrint('Error accepting: $e');
    }
  }
 
  void _refuse(Map<String, dynamic> r) {
    showDialog(
      context: context,
      builder: (_) {
        final reasonCtrl = TextEditingController();
        return AlertDialog(
          backgroundColor: DC.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: DC.border),
          ),
          title: const Text('Refuse Appointment', style: TextStyle(color: DC.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Refusing ${r['patient']}\'s request for ${r['type']}.',
                  style: const TextStyle(color: DC.textSub, fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                style: const TextStyle(color: DC.text),
                decoration: InputDecoration(
                  hintText: 'Reason (optional)',
                  hintStyle: const TextStyle(color: DC.textMuted),
                  filled: true,
                  fillColor: DC.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: DC.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: DC.border),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: DC.textSub)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: DC.danger, foregroundColor: Colors.white),
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(r['id'] as String)
                      .update({
                    'status': 'refused',
                    'refuseReason': reasonCtrl.text.trim(),
                  });
                  setState(() {
                    _pending.removeWhere((x) => x['id'] == r['id']);
                    _refused.insert(0, {...r, 'status': 'refused'});
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('${r['patient']}\'s request refused',
                          style: const TextStyle(color: DC.text)),
                      backgroundColor: DC.card,
                      behavior: SnackBarBehavior.floating,
                    ));
                  }
                } catch (e) {
                  debugPrint('Error refusing: $e');
                }
              },
              child: const Text('Refuse'),
            ),
          ],
        );
      },
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('Appointment Requests',
            style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: DC.green),
            onPressed: _loadRequests,
            tooltip: 'Refresh',
          ),
        ],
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
                labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                tabs: [
                  Tab(text: 'Pending (${_pending.length})'),
                  Tab(text: 'Accepted (${_accepted.length})'),
                  Tab(text: 'Refused (${_refused.length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DC.green))
          : TabBarView(
              controller: _tabs,
              children: [
                _buildList(_pending, showActions: true),
                _buildList(_accepted, statusColor: DC.green),
                _buildList(_refused, statusColor: DC.danger),
              ],
            ),
    );
  }
 
  Widget _buildList(List<Map<String, dynamic>> items,
      {bool showActions = false, Color? statusColor}) {
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            showActions ? Icons.pending_actions_outlined : Icons.check_circle_outline,
            color: DC.textMuted, size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            showActions ? 'No pending requests' : 'Nothing here yet',
            style: const TextStyle(color: DC.textSub),
          ),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildCard(items[i], showActions, statusColor),
    );
  }
 
  Widget _buildCard(Map<String, dynamic> r, bool showActions, Color? statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: DC.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: DC.warning.withOpacity(0.15),
                child: Text(r['initials'] as String,
                    style: const TextStyle(color: DC.warning, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r['patient'] as String,
                        style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
                    Text(
                      [r['date'], r['time']].where((s) => (s as String).isNotEmpty).join(' · '),
                      style: const TextStyle(color: DC.textSub, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DC.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DC.info.withOpacity(0.3)),
                ),
                child: Text(r['type'] as String,
                    style: const TextStyle(color: DC.info, fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if ((r['reason'] as String).isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DC.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: DC.textSub, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(r['reason'] as String,
                        style: const TextStyle(color: DC.textSub, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refuse(r),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Refuse'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DC.danger,
                      side: const BorderSide(color: DC.danger),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _accept(r),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accept'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DC.green,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!showActions && statusColor != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  statusColor == DC.green
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: statusColor, size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  statusColor == DC.green
                      ? 'Appointment Confirmed'
                      : 'Request Declined',
                  style: TextStyle(color: statusColor, fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}