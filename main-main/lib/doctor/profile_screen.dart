import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'doctor_colors.dart';
 
// ──────────────────────────────────────────────────────────────────────────────
//  PROFILE SCREEN (with sub-pages)
// ──────────────────────────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
 
class _ProfileScreenState extends State<ProfileScreen> {
  String _doctorName = 'Doctor';
  String _specialty = '';
  String _city = '';
 
  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }
 
  Future<void> _loadDoctorData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('doctors')
            .doc(uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          final first = data['firstName'] ?? '';
          final last = data['lastName'] ?? '';
          setState(() {
            _doctorName = 'Dr. $first $last'.trim();
            _specialty = data['specialty'] ?? '';
            _city = data['city'] ?? '';
          });
        }
      }
    } catch (_) {}
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('My Profile',
            style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, DC.green, Colors.transparent],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildAvatar(context),
            const SizedBox(height: 24),
            _buildStatsRow(),
            const SizedBox(height: 24),
            _buildSection('Account', [
              _tile(context, Icons.person_outline_rounded, 'Personal Information',
                  DC.green, () => _push(context, _PersonalInfoPage(doctorName: _doctorName, specialty: _specialty, city: _city))),
              _tile(context, Icons.cases_outlined, 'My Cases',
                  DC.warning, () => _push(context, const _CasesPage())),
            ]),
            const SizedBox(height: 16),
            _buildSection('Preferences', [
              _tile(context, Icons.notifications_outlined, 'Notifications',
                  DC.green, () => _push(context, const _NotificationsPage())),
              _tile(context, Icons.language_outlined, 'Language',
                  DC.info, () => _push(context, const _LanguagePage())),
              // ✅ Replaced Appearance with Schedule & Hours
              _tile(context, Icons.schedule_outlined, 'Schedule & Hours',
                  DC.textSub, () => _push(context, const _SchedulePage())),
            ]),
            const SizedBox(height: 16),
            _buildSection('Support', [
              _tile(context, Icons.help_outline_rounded, 'Help & Support',
                  DC.green, () => _push(context, const _HelpPage())),
              _tile(context, Icons.privacy_tip_outlined, 'Privacy Policy',
                  DC.info, () => _push(context, const _PrivacyPage())),
              // ✅ Now navigates to real Rate App page
              _tile(context, Icons.star_outline_rounded, 'Rate the App',
                  DC.warning, () => _push(context, const _RateAppPage())),
            ]),
            const SizedBox(height: 24),
            _buildLogout(context),
            const SizedBox(height: 12),
            const Text('DocLine v2.0.0 · Dental Care Made Easy',
                style: TextStyle(color: DC.textMuted, fontSize: 11)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
 
  void _push(BuildContext ctx, Widget page) =>
      Navigator.push(ctx, MaterialPageRoute(builder: (_) => page));
 
  Widget _buildAvatar(BuildContext context) {
    final subtitle = [_specialty, _city].where((s) => s.isNotEmpty).join(' · ');
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            // 🟢 Beautiful glow border ring
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(
                  colors: [DC.green, Color(0xFF003D3A), DC.green],
                ),
                boxShadow: [
                  BoxShadow(color: DC.green.withOpacity(0.45), blurRadius: 28, spreadRadius: 2),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: DC.greenGlow,
                  ),
                  child: const CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.person_rounded, size: 55, color: DC.green),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: DC.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: DC.bg, width: 2.5),
                  boxShadow: [
                    BoxShadow(color: DC.green.withOpacity(0.5), blurRadius: 8),
                  ],
                ),
                child: const Icon(Icons.camera_alt_rounded, size: 13, color: Colors.black),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(_doctorName,
            style: const TextStyle(color: DC.text, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: DC.greenGlow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DC.green.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(color: DC.green.withOpacity(0.15), blurRadius: 10, spreadRadius: 1),
            ],
          ),
          child: Text(
            subtitle.isNotEmpty ? subtitle : 'Doctor',
            style: const TextStyle(color: DC.green, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
 
  Widget _buildStatsRow() {
    return _glowCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('128', 'Patients'),
          _divider(),
          _stat('24', 'Cases'),
          _divider(),
          _stat('4.9', 'Rating'),
          _divider(),
          _stat('6yr', 'Experience'),
        ],
      ),
    );
  }
 
  Widget _stat(String v, String l) => Column(
    children: [
      Text(v,
          style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 2),
      Text(l, style: const TextStyle(color: DC.textSub, fontSize: 10)),
    ],
  );
 
  Widget _divider() => Container(width: 1, height: 30, color: DC.border);
 
  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Container(width: 3, height: 13,
                  decoration: BoxDecoration(
                    color: DC.green,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [BoxShadow(color: DC.green.withOpacity(0.6), blurRadius: 6)],
                  )),
              const SizedBox(width: 8),
              Text(title.toUpperCase(),
                  style: const TextStyle(color: DC.green, fontSize: 11,
                      fontWeight: FontWeight.bold, letterSpacing: 1.4)),
            ],
          ),
        ),
        _glowCard(child: Column(children: items)),
      ],
    );
  }
 
  // 🟢 Reusable green-border glow card
  Widget _glowCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DC.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DC.green.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(color: DC.green.withOpacity(0.08), blurRadius: 16, spreadRadius: 1),
          BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
 
  Widget _tile(BuildContext ctx, IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.13),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          title: Text(label, style: const TextStyle(color: DC.text, fontSize: 14)),
          trailing: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: DC.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.arrow_forward_ios_rounded, color: DC.green, size: 11),
          ),
          onTap: onTap,
        ),
        Divider(color: DC.green.withOpacity(0.08), height: 1, indent: 52),
      ],
    );
  }
 
  Widget _buildLogout(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: DC.danger.withOpacity(0.15), blurRadius: 12, spreadRadius: 1),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: DC.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: DC.danger.withOpacity(0.5)),
              ),
              title: const Text('Log Out', style: TextStyle(color: DC.text)),
              content: const Text('Are you sure you want to log out?',
                  style: TextStyle(color: DC.textSub)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: DC.textSub)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: DC.danger, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('Log Out'),
                ),
              ],
            ),
          ),
          icon: const Icon(Icons.logout_rounded, color: DC.danger),
          label: const Text('Log Out',
              style: TextStyle(color: DC.danger, fontWeight: FontWeight.bold)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: DC.danger.withOpacity(0.7)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  RATE THE APP PAGE  ⭐  (NEW)
// ──────────────────────────────────────────────────────────────────────────────
class _RateAppPage extends StatefulWidget {
  const _RateAppPage();
  @override
  State<_RateAppPage> createState() => _RateAppPageState();
}
 
class _RateAppPageState extends State<_RateAppPage> {
  int _stars = 0;
  int _hoveredStar = 0;
  final _feedbackController = TextEditingController();
  bool _submitted = false;
 
  final List<String> _quickTags = [
    '🏥 Easy patient management',
    '📅 Great scheduling',
    '💬 Smooth messaging',
    '⚡ Fast & responsive',
    '🎨 Beautiful design',
    '🔒 Feels secure',
  ];
  final Set<String> _selectedTags = {};
 
  String get _ratingLabel {
    switch (_stars) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Great';
      case 5: return 'Excellent!';
      default: return 'Tap a star to rate';
    }
  }
 
  Color get _ratingColor {
    switch (_stars) {
      case 1: return DC.danger;
      case 2: return Colors.orange;
      case 3: return DC.warning;
      case 4: return DC.info;
      case 5: return DC.green;
      default: return DC.textMuted;
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Rate the App'),
      body: _submitted ? _buildThankYou() : _buildForm(),
    );
  }
 
  Widget _buildForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: DC.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: DC.green.withOpacity(0.3), width: 1.2),
              boxShadow: [
                BoxShadow(color: DC.green.withOpacity(0.1), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: DC.greenGlow,
                    border: Border.all(color: DC.green.withOpacity(0.4)),
                    boxShadow: [
                      BoxShadow(color: DC.green.withOpacity(0.3), blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.local_hospital_rounded, color: DC.green, size: 34),
                ),
                const SizedBox(height: 14),
                const Text('DocLine', style: TextStyle(
                    color: DC.text, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Dental Care Made Easy',
                    style: TextStyle(color: DC.textSub, fontSize: 13)),
                const SizedBox(height: 20),
 
                // ⭐ Star selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final starNum = i + 1;
                    final filled = starNum <= (_hoveredStar > 0 ? _hoveredStar : _stars);
                    return GestureDetector(
                      onTap: () => setState(() => _stars = starNum),
                      onPanUpdate: (_) {},
                      child: MouseRegion(
                        onEnter: (_) => setState(() => _hoveredStar = starNum),
                        onExit: (_) => setState(() => _hoveredStar = 0),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: AnimatedScale(
                            scale: filled ? 1.2 : 1.0,
                            duration: const Duration(milliseconds: 150),
                            child: Icon(
                              filled ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: filled ? DC.warning : DC.textMuted,
                              size: 42,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    color: _ratingColor,
                    fontSize: _stars > 0 ? 16 : 13,
                    fontWeight: _stars > 0 ? FontWeight.bold : FontWeight.normal,
                  ),
                  child: Text(_ratingLabel),
                ),
              ],
            ),
          ),
 
          const SizedBox(height: 20),
 
          // Quick tags
          if (_stars > 0) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text('WHAT DID YOU LIKE?',
                  style: TextStyle(color: DC.green.withOpacity(0.8), fontSize: 11,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) _selectedTags.remove(tag);
                    else _selectedTags.add(tag);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? DC.greenGlow : DC.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? DC.green : DC.green.withOpacity(0.2),
                        width: selected ? 1.5 : 1,
                      ),
                      boxShadow: selected
                          ? [BoxShadow(color: DC.green.withOpacity(0.2), blurRadius: 8)]
                          : [],
                    ),
                    child: Text(tag,
                        style: TextStyle(
                          color: selected ? DC.green : DC.textSub,
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
 
            // Feedback text box
            Align(
              alignment: Alignment.centerLeft,
              child: Text('ADDITIONAL FEEDBACK',
                  style: TextStyle(color: DC.green.withOpacity(0.8), fontSize: 11,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: DC.green.withOpacity(0.08), blurRadius: 12),
                ],
              ),
              child: TextField(
                controller: _feedbackController,
                maxLines: 4,
                style: const TextStyle(color: DC.text, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Tell us what you think or suggest improvements...',
                  hintStyle: const TextStyle(color: DC.textMuted, fontSize: 13),
                  filled: true,
                  fillColor: DC.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: DC.green.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: DC.green.withOpacity(0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: DC.green, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
 
            // Submit button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: DC.green.withOpacity(0.35), blurRadius: 16, spreadRadius: 1),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _stars == 0
                      ? null
                      : () => setState(() => _submitted = true),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Submit Review',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DC.green,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: DC.border,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ],
 
          // Prompt to pick a star first
          if (_stars == 0) ...[
            const SizedBox(height: 12),
            const Text('Please select a star rating to continue',
                style: TextStyle(color: DC.textMuted, fontSize: 12)),
          ],
 
          const SizedBox(height: 24),
        ],
      ),
    );
  }
 
  Widget _buildThankYou() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: DC.greenGlow,
                border: Border.all(color: DC.green.withOpacity(0.5), width: 2),
                boxShadow: [
                  BoxShadow(color: DC.green.withOpacity(0.4), blurRadius: 30, spreadRadius: 4),
                ],
              ),
              child: const Icon(Icons.check_rounded, color: DC.green, size: 50),
            ),
            const SizedBox(height: 24),
            const Text('Thank You!',
                style: TextStyle(color: DC.text, fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              'Your feedback helps us improve\nDocLine for everyone.',
              textAlign: TextAlign.center,
              style: TextStyle(color: DC.textSub, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Icons.star_rounded,
                    color: i < _stars ? DC.warning : DC.border, size: 28),
              )),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DC.green,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Back to Profile',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  SCHEDULE & HOURS PAGE  🕐  (NEW — replaces Appearance)
// ──────────────────────────────────────────────────────────────────────────────
class _SchedulePage extends StatefulWidget {
  const _SchedulePage();
  @override
  State<_SchedulePage> createState() => _SchedulePageState();
}
 
class _SchedulePageState extends State<_SchedulePage> {
  final Map<String, Map<String, dynamic>> _schedule = {
    'Monday':    {'open': true,  'from': '08:00', 'to': '17:00'},
    'Tuesday':   {'open': true,  'from': '08:00', 'to': '17:00'},
    'Wednesday': {'open': true,  'from': '08:00', 'to': '13:00'},
    'Thursday':  {'open': true,  'from': '08:00', 'to': '17:00'},
    'Friday':    {'open': false, 'from': '08:00', 'to': '12:00'},
    'Saturday':  {'open': true,  'from': '09:00', 'to': '13:00'},
    'Sunday':    {'open': false, 'from': '09:00', 'to': '12:00'},
  };
 
  @override
  Widget build(BuildContext context) {
    final openDays = _schedule.entries.where((e) => e.value['open'] as bool).length;
 
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Schedule & Hours'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // Summary card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DC.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DC.green.withOpacity(0.3), width: 1.2),
              boxShadow: [
                BoxShadow(color: DC.green.withOpacity(0.1), blurRadius: 16),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _schedStat('$openDays', 'Days Open'),
                Container(width: 1, height: 30, color: DC.border),
                _schedStat('8h', 'Avg Hours'),
                Container(width: 1, height: 30, color: DC.border),
                _schedStat('40h', 'Per Week'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Row(
              children: [
                Container(width: 3, height: 13,
                    decoration: BoxDecoration(
                      color: DC.green,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [BoxShadow(color: DC.green.withOpacity(0.6), blurRadius: 6)],
                    )),
                const SizedBox(width: 8),
                const Text('WEEKLY SCHEDULE', style: TextStyle(color: DC.green, fontSize: 11,
                    fontWeight: FontWeight.bold, letterSpacing: 1.4)),
              ],
            ),
          ),
          ..._schedule.entries.map((e) => _dayRow(e.key, e.value)),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: DC.green.withOpacity(0.3), blurRadius: 14, spreadRadius: 1),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Schedule saved successfully!',
                        style: TextStyle(color: DC.text)),
                    backgroundColor: DC.card,
                    behavior: SnackBarBehavior.floating,
                  ));
                },
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save Schedule',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DC.green,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
 
  Widget _schedStat(String v, String l) => Column(children: [
    Text(v, style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold, fontSize: 18)),
    const SizedBox(height: 2),
    Text(l, style: const TextStyle(color: DC.textSub, fontSize: 10)),
  ]);
 
  Widget _dayRow(String day, Map<String, dynamic> info) {
    final isOpen = info['open'] as bool;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOpen ? DC.green.withOpacity(0.3) : DC.border,
          width: isOpen ? 1.2 : 1,
        ),
        boxShadow: isOpen
            ? [BoxShadow(color: DC.green.withOpacity(0.07), blurRadius: 10)]
            : [],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(day,
                style: TextStyle(
                  color: isOpen ? DC.text : DC.textMuted,
                  fontWeight: isOpen ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                )),
          ),
          Switch(
            value: isOpen,
            onChanged: (v) => setState(() => _schedule[day]!['open'] = v),
            activeColor: DC.green,
            inactiveThumbColor: DC.textMuted,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const Spacer(),
          if (isOpen)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: DC.greenGlow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: DC.green.withOpacity(0.3)),
              ),
              child: Text('${info['from']} – ${info['to']}',
                  style: const TextStyle(
                      color: DC.green, fontSize: 11, fontWeight: FontWeight.bold)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: DC.bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: DC.border),
              ),
              child: const Text('Closed',
                  style: TextStyle(color: DC.textMuted, fontSize: 11)),
            ),
        ],
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  PERSONAL INFO PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _PersonalInfoPage extends StatefulWidget {
  final String doctorName;
  final String specialty;
  final String city;
  const _PersonalInfoPage({this.doctorName = '', this.specialty = '', this.city = ''});
  @override
  State<_PersonalInfoPage> createState() => _PersonalInfoPageState();
}
class _PersonalInfoPageState extends State<_PersonalInfoPage> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _clinic;
  bool _editing = false;
  bool _loading = true;
 
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.doctorName);
    _email = TextEditingController();
    _phone = TextEditingController();
    _clinic = TextEditingController(text: widget.city);
    _loadData();
  }
 
  Future<void> _loadData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('doctors')
            .doc(uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          final first = data['firstName'] ?? '';
          final last = data['lastName'] ?? '';
          _name.text = 'Dr. $first $last'.trim();
          _email.text = data['email'] ?? '';
          _phone.text = data['phone'] ?? '';
          _clinic.text = data['clinicName'] ?? data['city'] ?? '';
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Personal Information', action: IconButton(
        icon: Icon(_editing ? Icons.check_rounded : Icons.edit_rounded, color: DC.green),
        onPressed: () => setState(() => _editing = !_editing),
      )),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: DC.green))
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _field(_name, 'Full Name', Icons.person_outline, _editing),
          const SizedBox(height: 14),
          _field(_email, 'Email', Icons.email_outlined, _editing,
              type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _field(_phone, 'Phone', Icons.phone_outlined, _editing,
              type: TextInputType.phone),
          const SizedBox(height: 14),
          _field(_clinic, 'Clinic', Icons.local_hospital_outlined, _editing),
          if (_editing) ...[
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: DC.green.withOpacity(0.3), blurRadius: 14, spreadRadius: 1),
                ],
              ),
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _editing = false);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Profile updated', style: TextStyle(color: DC.text)),
                      backgroundColor: DC.card, behavior: SnackBarBehavior.floating,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DC.green,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Save Changes',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
 
  Widget _field(TextEditingController c, String label, IconData icon,
      bool enabled, {TextInputType? type}) {
    return TextField(
      controller: c, enabled: enabled, keyboardType: type,
      style: const TextStyle(color: DC.text),
      decoration: InputDecoration(
        labelText: label, labelStyle: const TextStyle(color: DC.textSub),
        prefixIcon: Icon(icon, color: DC.green, size: 18),
        filled: true, fillColor: DC.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: DC.green.withOpacity(0.2))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: DC.green.withOpacity(0.25))),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DC.borderFaint)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DC.green, width: 1.5)),
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  NOTIFICATIONS PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage();
  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}
class _NotificationsPageState extends State<_NotificationsPage> {
  bool _newAppt = true, _aptReminder = true, _patientMsgs = true,
      _systemUpdates = false, _emailDigest = false;
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Notifications'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _notifSection('Appointments', [
            _toggle('New appointment requests', _newAppt, (v) => setState(() => _newAppt = v)),
            _toggle('Appointment reminders', _aptReminder, (v) => setState(() => _aptReminder = v)),
          ]),
          const SizedBox(height: 16),
          _notifSection('Messages', [
            _toggle('Patient messages', _patientMsgs, (v) => setState(() => _patientMsgs = v)),
          ]),
          const SizedBox(height: 16),
          _notifSection('General', [
            _toggle('System updates', _systemUpdates, (v) => setState(() => _systemUpdates = v)),
            _toggle('Email digest', _emailDigest, (v) => setState(() => _emailDigest = v)),
          ]),
        ],
      ),
    );
  }
 
  Widget _notifSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 3, height: 13,
                decoration: BoxDecoration(
                  color: DC.green,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [BoxShadow(color: DC.green.withOpacity(0.6), blurRadius: 6)],
                )),
            const SizedBox(width: 8),
            Text(title.toUpperCase(),
                style: const TextStyle(color: DC.green, fontSize: 11,
                    fontWeight: FontWeight.bold, letterSpacing: 1.4)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: DC.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DC.green.withOpacity(0.2), width: 1.2),
            boxShadow: [
              BoxShadow(color: DC.green.withOpacity(0.07), blurRadius: 12),
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
 
  Widget _toggle(String label, bool val, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(color: DC.text, fontSize: 14)),
      value: val,
      onChanged: onChanged,
      activeColor: DC.green,
      inactiveThumbColor: DC.textMuted,
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  CASES PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _CasesPage extends StatelessWidget {
  const _CasesPage();
 
  final List<Map<String, dynamic>> _cases = const [
    {'title': 'Full Mouth Reconstruction', 'patient': 'Amira Benali',
     'date': 'Mar 2026', 'status': 'Completed', 'difficulty': 'Complex'},
    {'title': 'Implant Placement (×3)', 'patient': 'Ahmed Toumi',
     'date': 'Jan 2026', 'status': 'Completed', 'difficulty': 'Advanced'},
    {'title': 'Pediatric Root Canal', 'patient': 'Youssef Khaldi',
     'date': 'Nov 2025', 'status': 'Completed', 'difficulty': 'Moderate'},
    {'title': 'Orthognathic Surgery', 'patient': 'Sara Meziane',
     'date': 'Aug 2025', 'status': 'Completed', 'difficulty': 'Complex'},
  ];
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'My Cases'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DC.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DC.green.withOpacity(0.3), width: 1.2),
              boxShadow: [
                BoxShadow(color: DC.green.withOpacity(0.1), blurRadius: 16),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _caseStat('24', 'Total'),
                Container(width: 1, height: 30, color: DC.border),
                _caseStat('18', 'Complex'),
                Container(width: 1, height: 30, color: DC.border),
                _caseStat('4.9★', 'Score'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Container(width: 3, height: 13,
                decoration: BoxDecoration(
                  color: DC.green,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [BoxShadow(color: DC.green.withOpacity(0.6), blurRadius: 6)],
                )),
            const SizedBox(width: 8),
            const Text('RECENT CASES', style: TextStyle(color: DC.green, fontSize: 11,
                fontWeight: FontWeight.bold, letterSpacing: 1.4)),
          ]),
          const SizedBox(height: 12),
          ..._cases.map((c) => _caseCard(c)),
        ],
      ),
    );
  }
 
  Widget _caseStat(String v, String l) => Column(children: [
    Text(v, style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold, fontSize: 18)),
    Text(l, style: const TextStyle(color: DC.textSub, fontSize: 10)),
  ]);
 
  Widget _caseCard(Map<String, dynamic> c) {
    final diffColor = c['difficulty'] == 'Complex'
        ? DC.danger : c['difficulty'] == 'Advanced' ? DC.warning : DC.info;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DC.green.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(color: DC.green.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4, height: 55,
            decoration: BoxDecoration(
              color: diffColor, borderRadius: BorderRadius.circular(4),
              boxShadow: [BoxShadow(color: diffColor.withOpacity(0.4), blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c['title'], style: const TextStyle(color: DC.text,
                    fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 3),
                Text(c['patient'], style: const TextStyle(color: DC.textSub, fontSize: 12)),
                const SizedBox(height: 3),
                Text(c['date'], style: const TextStyle(color: DC.textMuted, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: diffColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: diffColor.withOpacity(0.35)),
            ),
            child: Text(c['difficulty'],
                style: TextStyle(color: diffColor, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  QUALIFICATIONS PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _QualificationsPage extends StatelessWidget {
  const _QualificationsPage();
  @override
  Widget build(BuildContext context) {
    final quals = [
      {'degree': 'Doctor of Dental Surgery (DDS)', 'school': 'University of Sétif',
       'year': '2018', 'icon': Icons.school_rounded},
      {'degree': 'Specialization in Oral Surgery', 'school': 'Constantine Medical School',
       'year': '2020', 'icon': Icons.medical_services_rounded},
      {'degree': 'Certificate in Implantology', 'school': 'Paris Dental Institute',
       'year': '2022', 'icon': Icons.verified_rounded},
    ];
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Medical Qualifications'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: quals.map((q) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DC.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DC.green.withOpacity(0.25), width: 1.2),
            boxShadow: [
              BoxShadow(color: DC.green.withOpacity(0.08), blurRadius: 12),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: DC.greenGlow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: DC.green.withOpacity(0.3)),
                  boxShadow: [BoxShadow(color: DC.green.withOpacity(0.2), blurRadius: 8)],
                ),
                child: Icon(q['icon'] as IconData, color: DC.green, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q['degree'] as String, style: const TextStyle(
                        color: DC.text, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text(q['school'] as String,
                        style: const TextStyle(color: DC.textSub, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: DC.greenGlow,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: DC.green.withOpacity(0.3)),
                ),
                child: Text(q['year'] as String,
                    style: const TextStyle(color: DC.green, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  HELP & SUPPORT PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _HelpPage extends StatelessWidget {
  const _HelpPage();
  @override
  Widget build(BuildContext context) {
    final faqs = [
      {'q': 'How do I add a new patient?', 'a': 'Go to the Patients tab and tap the + button, or use the Quick Actions on the dashboard.'},
      {'q': 'How do I accept an appointment request?', 'a': 'Go to the Requests tab, find the pending request and tap Accept.'},
      {'q': 'Can I upload X-Ray images?', 'a': 'Yes! Open a patient\'s record, go to the X-Ray tab and tap Add X-Ray.'},
      {'q': 'How do I add a diagnosis?', 'a': 'Open a patient\'s record, go to the Diagnosis tab and tap Add Diagnosis.'},
    ];
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Help & Support'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DC.greenGlow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DC.green.withOpacity(0.4)),
              boxShadow: [
                BoxShadow(color: DC.green.withOpacity(0.15), blurRadius: 16),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: DC.green.withOpacity(0.15),
                    border: Border.all(color: DC.green.withOpacity(0.4)),
                  ),
                  child: const Icon(Icons.support_agent_rounded, color: DC.green, size: 28),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('24/7 Support', style: TextStyle(color: DC.text,
                        fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('support@docline.dz',
                        style: TextStyle(color: DC.green, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Container(width: 3, height: 13,
                decoration: BoxDecoration(
                  color: DC.green,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [BoxShadow(color: DC.green.withOpacity(0.6), blurRadius: 6)],
                )),
            const SizedBox(width: 8),
            const Text('FREQUENTLY ASKED QUESTIONS', style: TextStyle(color: DC.green,
                fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 12),
          ...faqs.map((f) => _faqItem(f['q']!, f['a']!)),
        ],
      ),
    );
  }
 
  Widget _faqItem(String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: DC.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DC.green.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(color: DC.green.withOpacity(0.06), blurRadius: 10),
        ],
      ),
      child: ExpansionTile(
        iconColor: DC.green,
        collapsedIconColor: DC.textSub,
        title: Text(q, style: const TextStyle(color: DC.text, fontSize: 13,
            fontWeight: FontWeight.w500)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(a, style: const TextStyle(color: DC.textSub, fontSize: 13, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  PRIVACY PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Privacy Policy'),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Text(
          'DocLine Dental Clinic Privacy Policy\n\n'
          'Last updated: April 2026\n\n'
          '1. DATA COLLECTION\n'
          'We collect personal health information to provide dental care services. All data is encrypted and stored securely on HIPAA-compliant servers.\n\n'
          '2. DATA USAGE\n'
          'Your data is used solely to manage patient records, appointments, and medical histories within the DocLine platform.\n\n'
          '3. DATA SHARING\n'
          'We do not share patient data with third parties without explicit consent, except as required by law.\n\n'
          '4. DATA RETENTION\n'
          'Patient records are retained for a minimum of 10 years in compliance with Algerian health regulations.\n\n'
          '5. YOUR RIGHTS\n'
          'Patients have the right to access, correct, or request deletion of their personal data. Contact your doctor or our support team.',
          style: TextStyle(color: DC.textSub, height: 1.7, fontSize: 13),
        ),
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  LANGUAGE PAGE
// ──────────────────────────────────────────────────────────────────────────────
class _LanguagePage extends StatefulWidget {
  const _LanguagePage();
  @override
  State<_LanguagePage> createState() => _LanguagePageState();
}
class _LanguagePageState extends State<_LanguagePage> {
  String _selected = 'English';
  final langs = ['English', 'French', 'Arabic'];
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: _appBar(context, 'Language'),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: langs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final l = langs[i];
          final selected = _selected == l;
          return GestureDetector(
            onTap: () => setState(() => _selected = l),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected ? DC.greenGlow : DC.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? DC.green : DC.green.withOpacity(0.15),
                  width: selected ? 1.5 : 1,
                ),
                boxShadow: selected
                    ? [BoxShadow(color: DC.green.withOpacity(0.2), blurRadius: 12)]
                    : [BoxShadow(color: DC.green.withOpacity(0.04), blurRadius: 6)],
              ),
              child: Row(
                children: [
                  Text(l, style: TextStyle(
                      color: selected ? DC.green : DC.text,
                      fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                  const Spacer(),
                  if (selected)
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DC.green,
                        boxShadow: [BoxShadow(color: DC.green.withOpacity(0.4), blurRadius: 6)],
                      ),
                      child: const Icon(Icons.check_rounded, color: Colors.black, size: 14),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
 
// ──────────────────────────────────────────────────────────────────────────────
//  Shared AppBar helper
// ──────────────────────────────────────────────────────────────────────────────
PreferredSizeWidget _appBar(BuildContext context, String title, {Widget? action}) {
  return AppBar(
    backgroundColor: DC.surface,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: DC.text, size: 18),
      onPressed: () => Navigator.pop(context),
    ),
    title: Text(title, style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
    actions: action != null ? [action] : null,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, DC.green, Colors.transparent],
          ),
        ),
      ),
    ),
  );
}