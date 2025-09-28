import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _dobController = TextEditingController(); // 생년월일

  Future<void> _register(BuildContext context) async {
    // 입력 확인
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _dobController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('입력되지 않은 항목이 있습니다.')),
      );
      return;
    }

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // 추가 정보 Firestore에 저장
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': _nameController.text,
        'dob': _dobController.text,
      });

      // 회원가입 완료 메시지
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원가입이 완료되었습니다.')),
      );

      // 로그인 페이지로 돌아가기
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // 로그인 화면으로 돌아감
      });
    } on FirebaseAuthException catch (e) {
      // 오류 처리
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = '비밀번호는 최소 6자 이상이어야 합니다.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = '이미 사용 중인 이메일입니다.';
      } else if (e.code == 'invalid-email') {
        errorMessage = '유효하지 않은 이메일 주소입니다.';
      } else {
        errorMessage = '회원가입에 실패했습니다. 다시 시도하세요.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      // 기타 오류
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원가입에 실패했습니다. 다시 시도하세요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Center(
      child: Container(
      width: screenWidth,
      height: screenHeight,
      decoration: BoxDecoration(
        color: Color.fromRGBO(217, 192, 163, 0.66),
      ),
      child: Stack(
          children: [
          // Rectangle 1
          Positioned(
          left: (screenWidth - 368) / 2,
      top: screenHeight * 0.1427,
      child: Container(
        width: 368,
        height: screenHeight * (0.8427), // Adjust height as needed
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(112, 67, 0, 0.25),
              offset: Offset(5, 5),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    ),
    // Frame 11 (회원가입)
    Positioned(
      left: (screenWidth - 264) / 2,
      top: screenHeight * 0.0569,
      child: Container(
        width: 264,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: Text(
            '회원가입',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              color: Colors.black,
            ),
          ),
        ),
      ),
    ),
    // 이름 입력 필드
    Positioned(
      left: (screenWidth - 332) / 2,
      top: screenHeight * 0.1848,
      child: Container(
        width: 332,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: '이름',
            border: InputBorder.none,
          ),
        ),
      ),
    ),
    // 이메일 입력 필드
    Positioned(
      left: (screenWidth - 332) / 2,
      top: screenHeight * 0.3015,
      child: Container(
        width: 332,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: TextField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: '이메일',
            border: InputBorder.none,
          ),
        ),
      ),
    ),
    // 비밀번호 입력 필드
    Positioned(
      left: (screenWidth - 332) / 2,
      top: screenHeight * 0.4152,
      child: Container(
        width: 332,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: TextField(
          controller: _passwordController,
          decoration: InputDecoration(
            labelText: '비밀번호',
            border: InputBorder.none,
          ),
          obscureText: true,
        ),
      ),
    ),
    // 생년월일 입력 필드
    Positioned(
      left: (screenWidth - 332) / 2,
      top: screenHeight * 0.529,
      child: Container(
        width: 332,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color(0xFFF1EAE2),
          border: Border.all(color: Color(0xFF70685F), width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: TextField(
          controller: _dobController,
          decoration: InputDecoration(
            labelText: '생년월일 (YYYY-MM-DD)',
            border: InputBorder.none,
          ),
        ),
      ),
    ),
            // 회원가입 버튼
            Positioned(
              left: (screenWidth - 160) / 2,
              top: screenHeight * 0.64,
              child: GestureDetector(
                onTap: () => _register(context), // 회원가입 메서드 호출
                child: Container(
                  width: 160,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Color(0xFFF1EAE2),
                    border: Border.all(color: Color(0xFF70685F), width: 5),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        offset: Offset(0, 4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '회원가입',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 24,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
      ),
      ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: SignUpPage(),
  ));
}
