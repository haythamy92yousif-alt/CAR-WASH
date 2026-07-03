import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> service;
  final Map<String, dynamic> vehicle;
  final String date; // Display string only, e.g. "2026-07-01, 09:30 AM"
  final DateTime bookingDateTime; // Actual slot used for the Firestore write

  const CheckoutScreen({
    super.key,
    required this.service,
    required this.vehicle,
    required this.date,
    required this.bookingDateTime,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;
  bool _payWithPoints = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 24.0),
          child: Center(
            child: Text(
              "CarWash",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ),
        leadingWidth: 150,
        actions: [
          if (MediaQuery.of(context).size.width > 600)
            Container(
              width: 300,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Search orders...",
                  hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color(0xFF94A3B8),
                    size: 18,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF0F172A),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFF0F172A),
            child: Text(
              "JD",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width > 600 ? 48.0 : 16.0,
                vertical: 32.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Secure Checkout",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "HydroStream Enterprise Priority Service #INV-88219",
                    style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 32),
                  if (MediaQuery.of(context).size.width > 800)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildPaymentForm()),
                        const SizedBox(width: 48),
                        Expanded(flex: 1, child: _buildOrderSummary(context)),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildPaymentForm(),
                        const SizedBox(height: 32),
                        _buildOrderSummary(context),
                      ],
                    ),
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentForm() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              const Text(
                "Payment Method",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 16,
                    color: Color(0xFF0E7490),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    "SECURE ENCRYPTION",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0E7490),
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text(
                    "Apple Pay",
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text(
                    "Touch' N GO",
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "OR PAY WITH CARD",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
            ],
          ),
          const SizedBox(height: 32),
          _buildTextField("CARDHOLDER NAME", "Johnathan Doe"),
          const SizedBox(height: 24),
          _buildTextField(
            "CARD NUMBER",
            "0000 0000 0000 0000",
            suffixIcon: Icons.credit_card,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildTextField("EXPIRY DATE", "MM / YY")),
              const SizedBox(width: 16),
              Expanded(child: _buildTextField("CVV", "• • •")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {IconData? suffixIcon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF64748B),
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, color: const Color(0xFF64748B))
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Color(0xFF38BDF8)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    double basePrice = double.tryParse(widget.service['price']?.toString() ?? '0') ?? 0.0;
    double addonFee = 24.00;
    double facilityFee = 5.50;
    double total = basePrice + addonFee + facilityFee;

    return Container(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width > 600 ? 32 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE), // Light blue background
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Order Summary",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(4),
                        image: widget.vehicle['photoUrl'] != null 
                          ? DecorationImage(image: NetworkImage(widget.vehicle['photoUrl']), fit: BoxFit.cover) 
                          : null,
                      ),
                      child: widget.vehicle['photoUrl'] == null 
                          ? const Center(
                              child: Text(
                                "CAR",
                                style: TextStyle(color: Colors.white38, fontSize: 10),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (widget.service['serviceName'] ?? "SERVICE").toString().toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0E7490),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.vehicle['vehicleName'] ?? "Your Vehicle",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${widget.vehicle['color'] ?? 'Unknown color'} • Plate: ${widget.vehicle['plateNumber'] ?? 'NO-PLATE'}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE2E8F0)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.date,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildPriceRow("Base Service Fee", "\$${basePrice.toStringAsFixed(2)}"),
          const SizedBox(height: 12),
          _buildPriceRow("Ceramic Infusion Add-on", "\$${addonFee.toStringAsFixed(2)}"),
          const SizedBox(height: 12),
          _buildPriceRow("Enterprise Facility Fee", "\$${facilityFee.toStringAsFixed(2)}"),
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid ?? '').snapshots(),
            builder: (context, snap) {
              int userPoints = 0;
              if (snap.hasData && snap.data!.exists) {
                final uData = snap.data!.data() as Map<String, dynamic>?;
                userPoints = (uData?['loyaltyPoints'] ?? uData?['points'] as num?)?.toInt() ?? 0;
              }
              int ptsEarned = (widget.service['pointsEarned'] as num?)?.toInt() ?? 25;
              int ptsPrice = (widget.service['pointsPrice'] as num?)?.toInt() ?? 200;
              final canPayWithPoints = userPoints >= ptsPrice;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE047), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.stars, color: Color(0xFFEAB308), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "Loyalty Points Balance: $userPoints Pts",
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9C3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "+$ptsEarned Pts on wash",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF854D0E), fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: _payWithPoints,
                          activeColor: const Color(0xFFEAB308),
                          onChanged: canPayWithPoints ? (val) {
                            setState(() => _payWithPoints = val ?? false);
                          } : null,
                        ),
                        Expanded(
                          child: Text(
                            canPayWithPoints
                                ? "Redeem $ptsPrice Points for FREE wash (\$0.00)"
                                : "Need $ptsPrice Points for free wash (You have $userPoints)",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: canPayWithPoints ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFFCBD5E1)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Amount",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                _payWithPoints ? "\$0.00 (Points Paid)" : "\$${total.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _payWithPoints ? const Color(0xFF16A34A) : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () async {
                setState(() => _isLoading = true);
                final messenger = ScaffoldMessenger.of(context);

                try {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) return;

                  final db = FirebaseFirestore.instance;
                  final userDoc = await db.collection('users').doc(user.uid).get();
                  String centerId = (widget.service['centerId'] ?? userDoc.data()?['centerId'] ?? '').toString();
                  if (centerId == 'none' || centerId.isEmpty) {
                    final centersSnap = await db.collection('car_wash_centers').limit(1).get();
                    if (centersSnap.docs.isNotEmpty) {
                      centerId = centersSnap.docs.first.id;
                    }
                  }
                  final vehicleId = (widget.vehicle['id'] ?? '').toString();
                  final serviceId = (widget.service['id'] ?? '').toString();

                  final slotIso = widget.bookingDateTime.toIso8601String();
                  final lockId = '${centerId}_${slotIso.replaceAll(RegExp(r'[:.]'), '-')}';
                  final lockRef = db.collection('slot_locks').doc(lockId);
                  final bookingRef = db.collection('bookings').doc();
                  final transactionRef = db.collection('transactions').doc();
                  final userRef = db.collection('users').doc(user.uid);

                  // 1. Calculate duration
                  int durMins = 30;
                  try {
                    final sDoc = await db.collection('services').doc(serviceId).get();
                    final sData = sDoc.data();
                    if (sData != null) {
                      durMins = (sData['estimatedDuration'] as num?)?.toInt() ?? 30;
                      if (sData.containsKey('durationsBySize') && sData['durationsBySize'] is Map) {
                        final durMap = sData['durationsBySize'] as Map;
                        final vType = (widget.vehicle['vehicleType'] ?? widget.vehicle['make'] ?? 'Sedan').toString();
                        for (var k in durMap.keys) {
                          if (k.toString().toLowerCase() == vType.toLowerCase() && durMap[k] != null) {
                            final val = (durMap[k] as num).toInt();
                            if (val > 0) { durMins = val; break; }
                          }
                        }
                      }
                    }
                  } catch (_) {}

                  // Strict Capacity Check before booking creation (best-effort
                  // pre-check; the transaction below re-verifies the
                  // authoritative slot_locks count fresh before writing).
                  final centerSnap = await db.collection('car_wash_centers').doc(centerId).get();
                  final totalBays = (centerSnap.data()?['parkingSlots'] ?? centerSnap.data()?['totalBays'] as int?) ?? 4;

                  int activeAtSlot = 0;
                  try {
                    final dateIsoPrefix = slotIso.split('T')[0];
                    final bookingsSnap = await db.collection('bookings')
                        .where('centerId', isEqualTo: centerId)
                        .get();
                    final candidateStart = widget.bookingDateTime;

                    for (var doc in bookingsSnap.docs) {
                      final d = doc.data();
                      final st = d['status']?.toString().toLowerCase() ?? '';
                      if (st != 'cancelled' && st != 'completed') {
                        final bd = d['bookingDate']?.toString() ?? '';
                        if (bd.startsWith(dateIsoPrefix)) {
                          final bStart = DateTime.tryParse(bd);
                          if (bStart != null) {
                            int bDur = (d['durationMinutes'] as num?)?.toInt() ?? 30;
                            final bEnd = bStart.add(Duration(minutes: bDur));
                            if (!bStart.isAfter(candidateStart) && bEnd.isAfter(candidateStart)) {
                              activeAtSlot++;
                            }
                          }
                        }
                      }
                    }
                  } catch (e) {
                    debugPrint("Notice: could not scan bookings due to rules ($e), relying on slot lock count.");
                  }

                  if (activeAtSlot >= totalBays) {
                    throw Exception('SLOT_FULL');
                  }

                  // Calculate loyalty points
                  int ptsEarned = (widget.service['pointsEarned'] as num?)?.toInt() ?? 25;
                  int ptsPrice = (widget.service['pointsPrice'] as num?)?.toInt() ?? 200;
                  String finalPaymentMethod = _payWithPoints ? 'Points ($ptsPrice Pts)' : 'Card';
                  double finalTotal = _payWithPoints ? 0.01 : total;

                  // Atomically re-verify capacity/balance and write the slot
                  // lock, loyalty points, and booking together, so a crash or
                  // a race with another booking can't leave points adjusted
                  // with no booking created (or vice versa).
                  await db.runTransaction((tx) async {
                    final freshUserSnap = await tx.get(userRef);
                    final currentPoints = ((freshUserSnap.data()?['loyaltyPoints'] ?? freshUserSnap.data()?['points']) as num?)?.toInt() ?? 0;
                    if (_payWithPoints && currentPoints < ptsPrice) {
                      throw Exception('INSUFFICIENT_POINTS');
                    }

                    final freshLockSnap = await tx.get(lockRef);
                    final freshCount = freshLockSnap.exists ? (freshLockSnap.data()?['count'] as int? ?? 0) : 0;
                    if (freshCount >= totalBays) {
                      throw Exception('SLOT_FULL');
                    }

                    final newPoints = currentPoints + (_payWithPoints ? -ptsPrice : ptsEarned);
                    tx.set(userRef, {'loyaltyPoints': newPoints}, SetOptions(merge: true));

                    if (freshLockSnap.exists) {
                      tx.update(lockRef, {'count': freshCount + 1});
                    } else {
                      tx.set(lockRef, {
                        'centerId': centerId,
                        'bookingDate': slotIso,
                        'count': 1,
                      });
                    }

                    tx.set(bookingRef, {
                      'userId': user.uid,
                      'customerId': user.uid,
                      'customerName': user.displayName ?? 'Customer',
                      'customerEmail': user.email ?? '',
                      'customerPhone': userDoc.data()?['phone'] ?? '',
                      'serviceId': serviceId,
                      'serviceName': widget.service['serviceName'] ?? 'Unknown',
                      'vehicleName': widget.vehicle['vehicleName'] ?? 'Vehicle',
                      'durationMinutes': durMins,
                      'totalAmount': finalTotal,
                      'status': 'pending',
                      'paymentMethod': finalPaymentMethod,
                      'isPaidWithPoints': _payWithPoints,
                      'pointsEarned': _payWithPoints ? 0 : ptsEarned,
                      'pointsRedeemed': _payWithPoints ? ptsPrice : 0,
                      'isWalkIn': false,
                      'centerId': centerId,
                      'bookingDate': slotIso,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  });

                  // Save Transaction record (best effort)
                  try {
                    await transactionRef.set({
                      'userId': user.uid,
                      'amount': finalTotal,
                      'bookingId': bookingRef.id,
                      'centerId': centerId,
                      'paymentMethod': _payWithPoints ? 'points' : 'card',
                      'paymentStatus': 'completed',
                      'transactionDate': DateTime.now().toIso8601String(),
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } catch (_) {}

                  try {
                    await db.collection('notifications').add({
                      'userId': user.uid,
                      'title': 'Booking Confirmed! 🎉',
                      'message': 'Your appointment for ${widget.service['serviceName'] ?? 'Wash'} on ${widget.vehicle['vehicleName'] ?? 'Vehicle'} has been scheduled.',
                      'notificationType': 'booking',
                      'readStatus': false,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } catch (_) {}

                  if (mounted) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text("Payment Successful! Booking Confirmed.")),
                    );
                  }
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  debugPrint("Checkout Error: $e");
                  final message = e.toString().contains('SLOT_FULL')
                      ? 'This time slot is fully booked at the selected center. Please choose another time.'
                      : e.toString().contains('INSUFFICIENT_POINTS')
                          ? 'You don\'t have enough loyalty points for this redemption.'
                          : e.toString().contains('SERVICE_UNAVAILABLE')
                              ? 'This service is no longer available. Please choose another service.'
                              : e.toString().contains('CENTER_UNAVAILABLE')
                                  ? 'This car wash center is currently unavailable. Please try another time.'
                                  : e.toString().contains('VEHICLE_DELETED')
                                      ? 'This vehicle is no longer available. Please select another vehicle.'
                                      : e.toString().contains('permission-denied')
                                          ? 'Permission denied by Firestore security rules. Please re-login.'
                                          : 'Could not complete booking: ${e.toString().replaceAll('Exception: ', '')}';
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(message), backgroundColor: Colors.red),
                    );
                  }
                } finally {
                  if (mounted) {
                    setState(() => _isLoading = false);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0E7490),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: _isLoading 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Complete Payment",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                "Cancel Payment",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              "By clicking 'Complete Payment', you agree to our\nTerms of Service",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    String amount, {
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDiscount
                ? const Color(0xFF0284C7)
                : const Color(0xFF475569),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDiscount
                ? const Color(0xFF0284C7)
                : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      color: const Color(0xFFF1F5F9), // Very light gray footer
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 32,
            children: [
              Container(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "HydroStream Enterprise",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "The gold standard in fleet and enterprise vehicle\nmaintenance management. Real-time precision,\nexceptional care.",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "SUPPORT",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFooterLink("Help Center"),
                    _buildFooterLink("Enterprise Support"),
                    _buildFooterLink("API Status"),
                  ],
                ),
              ),
              Container(
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "LEGAL",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFooterLink("Privacy Policy"),
                    _buildFooterLink("Service Terms"),
                    _buildFooterLink("Refund Policy"),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          const Divider(color: Color(0xFFCBD5E1)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "© 2024 WashFlow Enterprise Systems Inc.",
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const Row(
                children: [
                  Icon(
                    Icons.language,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "EN (US)",
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
      ),
    );
  }
}
