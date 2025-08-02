import 'package:flutter/material.dart';
import 'final_payment_page.dart';

class PaymentMethodPage extends StatelessWidget {
  final String reservationId;
  final String reservationDate;
  final String menu;
  final String productPrice;
  final String paymentPrice;
  const PaymentMethodPage({
    super.key,
    required this.reservationId,
    required this.reservationDate,
    required this.menu,
    required this.productPrice,
    required this.paymentPrice,
  });

  void _goToFinalPayment(BuildContext context, String paymentMethod) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FinalPaymentPage(
          reservationId: reservationId,
          reservationDate: reservationDate,
          menu: menu,
          productPrice: productPrice,
          paymentPrice: paymentPrice,
          paymentMethod: paymentMethod,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122375),
      appBar: AppBar(
        title: const Text(
          "결제수단 선택",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF122375),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 100,
            ),
            const Text(
              "결제 방법",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 23,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _paymentButton(context, "신용카드/체크카드"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _paymentButtonWithIcon(
                        context, "카카오페이", "assets/kakaopay.png")),
                const SizedBox(width: 12),
                _paymentButtonWithIcon(context, "토스페이", "assets/tosspay.png"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _paymentButtonWithIcon(context, "PAYCO", "assets/payco.png"),
                const SizedBox(width: 12),
                _paymentButtonWithIcon(context, "네이버페이", "assets/naverpay.png"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _paymentButton(context, "무통장입금"),
                const SizedBox(width: 12),
                _paymentButton(context, "직접 결제하기"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 일반 텍스트 버튼
  Widget _paymentButton(BuildContext context, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _goToFinalPayment(context, label);
        },
        child: Container(
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black, fontSize: 15),
          ),
        ),
      ),
    );
  }

  /// 아이콘 + 텍스트 버튼
  Widget _paymentButtonWithIcon(
      BuildContext context, String label, String assetPath) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _goToFinalPayment(context, label);
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                assetPath,
                width: 60,
                height: 60,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
