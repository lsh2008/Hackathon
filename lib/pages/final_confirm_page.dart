import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FinalConfirmPage extends StatefulWidget {
  final String reservationId;
  final String reservationDate;
  final String menu;
  final String productPrice;
  final String paymentPrice;
  final String paymentMethod;

  const FinalConfirmPage({
    super.key,
    required this.reservationId,
    required this.reservationDate,
    required this.menu,
    required this.productPrice,
    required this.paymentPrice,
    required this.paymentMethod,
  });

  @override
  State<FinalConfirmPage> createState() => _FinalConfirmPageState();
}

class _FinalConfirmPageState extends State<FinalConfirmPage> {
  bool isConfirmed = false;
  bool isReceived = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122375),
      appBar: AppBar(
        backgroundColor: const Color(0xFF122375),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Text(
              "${widget.reservationDate}\n고객님의 예약 정보입니다.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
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
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border.all(color: Colors.white, width: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow("예약 일시", widget.reservationDate),
                  _infoRow("예약 번호", widget.reservationId),
                  _infoRow("상품금액", widget.productPrice),
                  _infoRow("결제금액", widget.paymentPrice),
                  _infoRow("결제수단", widget.paymentMethod),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "가맹점의 멤버십 적립 정책에 따라\n멤버십 포인트가 적립되지 않을 수 있습니다.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                    child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await FirebaseFirestore.instance
                          .collection('reservations')
                          .doc(widget.reservationId)
                          .update({'isReceived': true});

                      setState(() {
                        isReceived = true;
                      });
                    } catch (e) {
                      print("수령 확인 실패: $e");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("수령 처리 중 오류가 발생했습니다.")),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isReceived ? Colors.green : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    isReceived ? "수령 완료" : "수령확인",
                    style: TextStyle(
                      color:
                          isReceived ? Colors.white : const Color(0xFF122375),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Color(0xFF122375), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text(
                      "결제취소",
                      style: TextStyle(
                        color: Color(0xFF122375),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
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
