import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'reservation_complete_page.dart';
import 'reservation_list_page.dart';
import 'dart:math';

class ReservationFormPage extends StatefulWidget {
  const ReservationFormPage({super.key});

  @override
  State<ReservationFormPage> createState() => _ReservationFormPageState();
}

class _ReservationFormPageState extends State<ReservationFormPage> {
  final _formKey = GlobalKey<FormState>();

  bool isAgreed = false;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final dateController = TextEditingController();
  final menuController = TextEditingController();
  final priceController = TextEditingController();
  final peopleController = TextEditingController();

  Future<void> _submitReservation() async {
    final random = Random();
    final trust = double.parse((random.nextDouble()).toStringAsFixed(2));
    final depositRate = double.parse((1.0 - trust * 0.7).toStringAsFixed(2));
    final isPaid = random.nextBool();
    final isReceived = random.nextBool();

    if (_formKey.currentState!.validate()) {
      final data = {
        'name': nameController.text,
        'phone': phoneController.text,
        'date': dateController.text,
        'menu': menuController.text,
        'price': priceController.text,
        'people': peopleController.text,
        'createdAt': Timestamp.now(),
        'trust': trust,
        'depositRate': depositRate,
        'isPaid': isPaid,
        'isReceived': isReceived,
      };

      try {
        final docRef = await FirebaseFirestore.instance
            .collection('reservations')
            .add(data);

        // print("예약일시: ${dateController.text}");
        //print("이름: ${nameController.text}");

        //  예약 완료 페이지로 이동
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReservationCompletePage(
              name: nameController.text,
              date: dateController.text,
              reserveId: docRef.id, // 문서 ID = 예약 번호
              price: priceController.text,
              paymentUrl: "https://yourapp.com/pay/${docRef.id}",
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('오류 발생: $e')),
        );
      }
    }
  }

  // UI 구성
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122375),
      appBar: AppBar(
        toolbarHeight: 50,
        title: const Text("PreServe",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF122375),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.calendar_month, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReservationListPage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                const SizedBox(height: 13),
                _buildTextField("예약자 성함", "예약자 성함을 입력해 주세요.", nameController),
                _buildTextField("전화번호", "전화번호를 입력해 주세요.", phoneController),
                _buildTextField(
                    "예약 일시", "(예시: 2025. 08. 15 오후 2시)", dateController),
                _buildTextField("상세 메뉴", "(예시: 아이스 아메리카노 20잔)", menuController),
                _buildTextField("결제 금액", "(예시: 200,000)", priceController),
                _buildTextField("인원 수 (선택)", "인원을 입력해 주세요.", peopleController,
                    required: false),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '예약을 진행하기 전에 아래 내용을 확인해 주세요.',
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 2),
                      child: Text('•', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  "1. 본 예약은 예약금 선결제를 포함하여, 결제 완료 시 예약이 확정됩니다.",
                  style: TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 8),
                const Text(
                  "2. 예약 취소는 방문 24시간 전까지 가능하며, 이 경우 전액 환불됩니다.",
                  style: TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 8),
                const Text(
                  "3. 당일 취소 또는 미방문 시 예약금은 환불되지 않습니다.",
                  style: TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 8),
                const Text(
                  "4. 고객님의 전화번호, 예약 정보는 예약 및 결제 확인을 위한 목적으로만 사용됩니다.",
                  style: TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: isAgreed,
                      onChanged: (value) {
                        setState(() {
                          isAgreed = value!;
                        });
                      },
                    ),
                    const Expanded(
                      child: Text(
                        '위 내용을 모두 확인하였으며, 예약에 동의합니다.',
                        style: TextStyle(color: Colors.black, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isAgreed ? _submitReservation : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF122375),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("예약 확정 및 결제 링크 생성"),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController controller,
      {bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (required)
                const Padding(
                  padding: EdgeInsets.only(left: 2),
                  child: Text(
                    '•',
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            style: const TextStyle(color: Colors.black),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400]),
              filled: true,
              fillColor: Colors.white,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: required
                ? (value) {
                    if (value == null || value.isEmpty) {
                      return '$label 항목은 필수입니다.';
                    }
                    return null;
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
