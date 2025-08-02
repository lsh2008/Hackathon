import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_method_page.dart';
import 'reservation_list_page.dart';

class GuestPaymentPage extends StatefulWidget {
  final String reservationId;
  const GuestPaymentPage({super.key, required this.reservationId});

  @override
  State<GuestPaymentPage> createState() => _GuestPaymentPageState();
}

class _GuestPaymentPageState extends State<GuestPaymentPage> {
  final bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('reservations')
          .doc(widget.reservationId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text('예약 정보를 찾을 수 없습니다.')));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        if (data == null) {
          return const Scaffold(body: Center(child: Text("예약 정보를 찾을 수 없습니다.")));
        }

        final date = data['date'] ?? '';
        final name = data['name'] ?? '';
        final phone = data['phone'] ?? '';
        final priceStr = data['price'] ?? '';
        final price = double.tryParse(priceStr.replaceAll(",", "")) ?? 0;
        final depositRateRaw = data['depositRate'];
        final depositRate = depositRateRaw is int
            ? depositRateRaw.toDouble()
            : (depositRateRaw ?? 1.0) as double;
        final menu = data['menu'] ?? '';
        final calculatedPrice = (price * depositRate).round();

        return Scaffold(
          backgroundColor: const Color(0xFF122375),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 50,
            title: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ReservationListPage()),
                );
              },
              child: const Text("PreServe",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            backgroundColor: const Color(0xFF122375),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Text(
                  "$date\n고객님의 예약 정보입니다.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  "메가MGC커피(대전 도마점)",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white, width: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow("예약 일시", date),
                      _infoRow("예약자", name),
                      _infoRow("전화번호", phone),
                      _infoRow("메뉴", menu),
                      _infoRow("상품금액", "$price원"),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 13),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white, width: 0.5),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _infoRow("선결제금액", "$calculatedPrice원"),
                ),
                const SizedBox(height: 60),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentMethodPage(
                            reservationId: widget.reservationId,
                            reservationDate: date,
                            menu: menu,
                            productPrice: "$price원",
                            paymentPrice: "$calculatedPrice원",
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(
                        color: Color(0xFF122375),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "결제수단 추가",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
