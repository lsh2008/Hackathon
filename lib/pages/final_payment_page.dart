import 'package:flutter/material.dart';
import 'final_confirm_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FinalPaymentPage extends StatelessWidget {
  final String reservationId;
  final String reservationDate;
  final String menu;
  final String productPrice;
  final String paymentPrice;
  final String paymentMethod;

  const FinalPaymentPage({
    super.key,
    required this.reservationId,
    required this.reservationDate,
    required this.menu,
    required this.productPrice,
    required this.paymentPrice,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122375),
      appBar: AppBar(
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white), // 흰색 아이콘
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: const Color(0xFF122375),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            Text(
              "$reservationDate\n고객님의 예약 정보입니다.",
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
                  _infoRow("예약 일시", reservationDate),
                  _infoRow("예약 번호", reservationId),
                  _infoRow("상세 메뉴 ", menu),
                  _infoRow("상품금액", productPrice),
                  _infoRow("선결제금액", paymentPrice),
                  _infoRow("결제수단", paymentMethod),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "가맹점의 멤버십 적립 정책에 따라\n멤버십 포인트가 적립되지 않을 수 있습니다.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "결제를 진행하기 전에 아래 내용을 확인해 주세요.",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "1. 본 예약은 아래의 선결제 후 확정되며, 결제 완료 시 예약이 확정됩니다.",
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    "2. 예약 취소는 24시간 전까지 전자적으로만 가능하며, 이 경우 전액 환불됩니다.",
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    "3. 당일 취소 또는 미이용 시 환불은 제공되지 않습니다.",
                    style: TextStyle(fontSize: 12),
                  ),
                  Text(
                    "4. 고객님의 정보는 안전하게 보호되며, 예약 및 맞춤 정보를 위해 사용됩니다.",
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Checkbox(value: true, onChanged: (_) {}),
                const Expanded(
                  child: Text(
                    "위 내용을 모두 확인하였으며, 결제에 동의합니다.",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    // ① Firestore에 isPaid: true 저장
                    await FirebaseFirestore.instance
                        .collection('reservations')
                        .doc(reservationId)
                        .update({'isPaid': true});

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FinalConfirmPage(
                          reservationId: reservationId,
                          reservationDate: reservationDate,
                          menu: menu,
                          productPrice: productPrice,
                          paymentPrice: paymentPrice,
                          paymentMethod: paymentMethod,
                        ),
                      ),
                    );
                  } catch (e) {
                    print('결제 오류: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("결제 처리 중 오류가 발생했습니다.")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "결제하기",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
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
