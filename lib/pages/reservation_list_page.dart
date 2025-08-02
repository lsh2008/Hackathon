import 'package:flutter/material.dart';
import 'reservation_form_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationListPage extends StatelessWidget {
  const ReservationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122375),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 50,
        title: const Text(
          'PreServe',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF122375),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.home, color: Colors.white),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReservationFormPage(),
                  ),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
                child:
                    Text("예약이 없습니다.", style: TextStyle(color: Colors.white)));
          }

          final reservations = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                child: Text(
                  '예약 목록',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              ...reservations.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildReservationCard(data);
              }),
            ],
          );
        },
      ),
    );
  }
}

Widget _buildReservationCard(Map<String, dynamic> data) {
  final name = data['name'] ?? '이름 없음';
  final phone = data['phone'] ?? '';
  final date = data['date'] ?? '';
  final menu = data['menu'] ?? '';
  final trust = (data['trust'] ?? 0.0) as double;
  final deposit = (data['depositRate'] ?? 0.0) as double;
  final isPaid = data['isPaid'] ?? false;
  final isReceived = data['isReceived'] ?? false;

  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(width: 12),
                      Text(phone, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 12),
                      Text(date, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '상세 메뉴: $menu',
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
      children: [
        Row(
          children: [
            const Text("신뢰도", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: trust,
                  minHeight: 8,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getTrustColor(trust),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text("${(trust * 100).round()}%"),
            const SizedBox(width: 8),
            Container(width: 1, height: 14, color: Colors.black26),
            const SizedBox(width: 8),
            Text("선입금 ${(deposit * 100).round()}%"),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: isPaid ? Colors.green : Colors.red,
                  side: BorderSide(color: isPaid ? Colors.green : Colors.red),
                ),
                child: Text(isPaid ? "결제 완료" : "결제 미완료"),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: isReceived ? Colors.green : Colors.red,
                  side:
                      BorderSide(color: isReceived ? Colors.green : Colors.red),
                ),
                child: Text(isReceived ? "수령 확인 완료" : "수령 미확인"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (!isPaid || !isReceived)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isPaid)
                  const Text("자동결제까지 24시간 남음", style: TextStyle(fontSize: 11)),
                if (!isReceived)
                  const Text("자동수령까지 64시간 남음", style: TextStyle(fontSize: 11)),
              ],
            ),
          ),
      ],
    ),
  );
}

Color _getTrustColor(double trust) {
  if (trust >= 0.8) return Colors.green;
  if (trust >= 0.5) return Colors.amber;
  if (trust >= 0.3) return Colors.orange;
  return Colors.red;
}
