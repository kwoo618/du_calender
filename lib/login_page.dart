import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'personalschedul_page.dart'; // 개인 일정 화면
import 'signup_page.dart'; // 회원가입 화면

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _resetEmailController = TextEditingController(); // 비밀번호 찾기용 이메일 컨트롤러

  Future<void> _login(BuildContext context) async {
    try {
      // 이메일과 비밀번호로 로그인
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // 로그인한 사용자 정보 가져오기
      User? user = userCredential.user; // UserCredential에서 사용자 정보 가져오기
      if (user != null) {
        // 개인 일정 화면으로 이동하면서 사용자 ID 전달
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PersonalSchedulePage(userId: user.uid)), // 사용자 ID 전달
        );
      }
    } catch (e) {
      String errorMessage = "이메일 또는 비밀번호가 잘못되었습니다.";
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found' || e.code == 'wrong-password') {
          errorMessage = "이메일 또는 비밀번호가 잘못되었습니다.";
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    String email = _resetEmailController.text;
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('이메일을 입력하세요.')));
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('비밀번호 재설정 이메일이 발송되었습니다.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('이메일 전송 중 오류가 발생했습니다.')));
    }
  }

  void _showResetPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('비밀번호 재설정'),
          content: TextField(
            controller: _resetEmailController,
            decoration: InputDecoration(hintText: '이메일 주소 입력'),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('취소'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('전송'),
              onPressed: () {
                _resetPassword(context);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
              Positioned(
                left: (screenWidth - 368) / 2,
                top: screenHeight * 0.1427,
                child: Container(
                  width: 368,
                  height: screenHeight * (0.8427),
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
              // 로그인 제목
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
                      '로그인',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 32,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              // 이메일 입력 필드
              Positioned(
                left: (screenWidth - 332) / 2,
                top: screenHeight * 0.1835,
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
                top: screenHeight * 0.2929,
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
              // 로그인 버튼
              Positioned(
                left: (screenWidth - 160) / 2,
                top: screenHeight * 0.3873,
                child: GestureDetector(
                  onTap: () => _login(context),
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
                        '로그인',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          letterSpacing: 0.5,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // 회원가입 버튼
              Positioned(
                left: (screenWidth - 160) / 2,
                top: screenHeight * 0.4873,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpPage()),
                    );
                  },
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
                          letterSpacing: 0.5,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // 비밀번호 찾기 버튼
              Positioned(
                left: (screenWidth - 200) / 2,
                top: screenHeight * 0.5873,
                child: GestureDetector(
                  onTap: () => _showResetPasswordDialog(context), // 비밀번호 재설정 다이얼로그 호출
                  child: Container(
                    width: 200,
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
                        '비밀번호 찾기',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 24,
                          letterSpacing: 0.5,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Dudu Image
              Positioned(
                left: (screenWidth - 300) / 2,
                top: (screenHeight - 290), // 중앙에 배치 (700 높이)
                child: Container(
                  width: 300,
                  height: 250,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/dudu.png'), // 이미지 경로 설정
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.circular(65),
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
    home: LoginPage(), // 로그인 페이지로 시작
  ));
}

