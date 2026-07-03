import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TopProfileBar extends StatefulWidget {
  const TopProfileBar({super.key});

  @override
  State<TopProfileBar> createState() => _TopProfileBarState();
}

class _TopProfileBarState extends State<TopProfileBar> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _fetchAvatar();
  }

  Future<void> _fetchAvatar() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _db.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _avatarUrl = doc.data()?['photoUrl'] ?? doc.data()?['profileImageUrl'];
        });
      }
    }
  }

  void _showNotificationsModal(BuildContext context, List<QueryDocumentSnapshot> docs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.notifications_active, color: Color(0xFF0E7490), size: 22),
                        SizedBox(width: 8),
                        Text("Notifications", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      ],
                    ),
                    if (docs.isNotEmpty)
                      TextButton(
                        onPressed: () async {
                          for (var d in docs) {
                            if (d.data() != null && (d.data() as Map)['readStatus'] == false) {
                              _db.collection('notifications').doc(d.id).update({'readStatus': true});
                            }
                          }
                          Navigator.pop(context);
                        },
                        child: const Text("Mark All Read", style: TextStyle(color: Color(0xFF0E7490), fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: docs.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.notifications_off_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text("No notifications yet", style: TextStyle(color: Colors.grey, fontSize: 15)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          final notifId = docs[index].id;
                          final type = data['notificationType'] ?? 'booking';
                          final read = data['readStatus'] == true;

                          IconData iconData = Icons.bookmark_added;
                          Color iconColor = const Color(0xFF0E7490);
                          Color badgeBg = const Color(0xFFE0F2FE);

                          if (type == 'reminder') {
                            iconData = Icons.alarm;
                            iconColor = const Color(0xFFD97706);
                            badgeBg = const Color(0xFFFEF3C7);
                          } else if (type == 'completion') {
                            iconData = Icons.check_circle;
                            iconColor = const Color(0xFF16A34A);
                            badgeBg = const Color(0xFFDCFCE7);
                          } else if (type == 'promotion') {
                            iconData = Icons.local_offer;
                            iconColor = const Color(0xFF9333EA);
                            badgeBg = const Color(0xFFF3E8FF);
                          }

                          return InkWell(
                            onTap: () {
                              if (!read) {
                                _db.collection('notifications').doc(notifId).update({'readStatus': true});
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: read ? const Color(0xFFF8FAFC) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: read ? const Color(0xFFE2E8F0) : const Color(0xFF0E7490), width: read ? 1 : 1.5),
                                boxShadow: read ? null : [BoxShadow(color: const Color(0xFF0E7490).withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
                                    child: Icon(iconData, color: iconColor, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                data['title'] ?? 'Notification',
                                                style: TextStyle(fontSize: 14, fontWeight: read ? FontWeight.w600 : FontWeight.bold, color: const Color(0xFF0F172A)),
                                              ),
                                            ),
                                            if (!read)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          data['message'] ?? '',
                                          style: TextStyle(fontSize: 13, color: read ? const Color(0xFF64748B) : const Color(0xFF334155)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (user != null)
          StreamBuilder<QuerySnapshot>(
            stream: _db.collection('notifications').where('userId', isEqualTo: user.uid).snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];
              final unreadCount = docs.where((d) => (d.data() as Map)['readStatus'] == false).length;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Color(0xFF0F172A)),
                    onPressed: () => _showNotificationsModal(context, docs),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          )
        else
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Color(0xFF0F172A)),
            onPressed: () {},
          ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 16,
          backgroundColor: const Color(0xFFE2E8F0),
          backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty 
              ? (_avatarUrl!.startsWith('data:') 
                  ? MemoryImage(base64Decode(_avatarUrl!.split(',').last)) as ImageProvider
                  : NetworkImage(_avatarUrl!))
              : null,
          child: _avatarUrl == null || _avatarUrl!.isEmpty
              ? const Icon(Icons.person, color: Color(0xFF94A3B8), size: 20)
              : null,
        ),
        const SizedBox(width: 24),
      ],
    );
  }
}
