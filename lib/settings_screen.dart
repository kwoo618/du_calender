import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'login_page.dart';
import 'personalschedul_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  String _name = "현재 이름"; // 기본 이름
  DateTime? _birthday; // 생일
  bool _notificationsEnabled = true; // 알림 기본값

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String userId = FirebaseAuth.instance.currentUser?.uid ?? ""; // 사용자 ID

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadUserData(); // 사용자 데이터 로드
  }

  Future<void> _loadUserData() async {
    if (userId.isNotEmpty) {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        setState(() {
          _name = userDoc['name'] ?? "현재 이름";
          _birthday = userDoc['birthday'] != null ? (userDoc['birthday'] as Timestamp).toDate() : null;
        });
      }
    }
  }

  Future<void> _saveUserData() async {
    await _firestore.collection('users').doc(userId).set({
      'name': _name,
      'birthday': _birthday != null ? Timestamp.fromDate(_birthday!) : null,
    });
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('app_icon');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  void _changeName() async {
    final String? newName = await _showInputDialog('이름 변경하기', _name);
    if (newName != null && newName.isNotEmpty) {
      setState(() {
        _name = newName;
      });
      await _saveUserData(); // 변경된 이름 저장
    }
  }

  void _changeBirthday() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null) {
      setState(() {
        _birthday = selectedDate;
      });
      await _saveUserData(); // 변경된 생일 저장
    }
  }

  Future<String?> _showInputDialog(String title, String initialValue) async {
    TextEditingController controller = TextEditingController(text: initialValue);
    return await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "새 값 입력"),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('취소'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('변경'),
              onPressed: () => Navigator.of(context).pop(controller.text),
            ),
          ],
        );
      },
    );
  }

  void _toggleNotifications(bool? value) {
    setState(() {
      _notificationsEnabled = value ?? false;
    });

    if (_notificationsEnabled) {
      _showNotification();
    } else {
      // 알림 해제 로직을 추가할 수 있음
    }
  }

  Future<void> _showNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'your_channel_id',
      'your_channel_name',
      channelDescription: '알림을 받을 수 있는 채널입니다.',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );

    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    await _flutterLocalNotificationsPlugin.show(
      0,
      '알림 제목',
      '알림 내용',
      platformChannelSpecifics,
      payload: 'item x',
    );
  }

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut(); // Firebase 로그아웃
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginPage()), // 홈 화면으로 이동
            (Route<dynamic> route) => false,
      );
    } catch (e) {
      print("로그아웃 실패: $e");
    }
  }

  void _showAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('계정 정보 수정', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Container(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text('이름', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(_name),
                  trailing: IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () => _changeName(),
                  ),
                ),
                Divider(), // 구분선
                ListTile(
                  title: Text('생일', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    _birthday != null ? "${_birthday!.year}-${_birthday!.month}-${_birthday!.day}" : "선택되지 않음",
                    style: TextStyle(color: _birthday == null ? Colors.grey : Colors.black),
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.calendar_today),
                    onPressed: () => _changeBirthday(),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('닫기'),
              onPressed: () => Navigator.of(context).pop(),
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
      body: Stack(
        children: [
          // 전체 배경
          Container(
            width: screenWidth,
            height: screenHeight,
            decoration: BoxDecoration(
              color: Color.fromRGBO(217, 192, 163, 0.66),
            ),
          ),
          // Rectangle 1 (환경설정 박스)
          Positioned(
            left: (screenWidth - 368) / 2,
            top: screenHeight * 0.1427,
            child: Container(
              width: 368,
              height: screenHeight * 0.763,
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
              child: Column(
                children: [
                  // 환경설정 제목
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      '환경설정',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // 알림 설정 박스
                  Container(
                    margin: EdgeInsets.all(10),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      title: Text('알림 설정'),
                      trailing: Switch(
                        value: _notificationsEnabled,
                        onChanged: _toggleNotifications,
                      ),
                    ),
                  ),
                  // 계정 정보 수정 박스
                  Container(
                    margin: EdgeInsets.all(10),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      title: Text('계정 정보 수정'),
                      trailing: IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: _showAccountDialog,
                      ),
                    ),
                  ),
                  // 로그아웃 박스
                  Container(
                    margin: EdgeInsets.all(10),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      title: Text('로그아웃'),
                      trailing: IconButton(
                        icon: Icon(Icons.logout),
                        onPressed: _logout,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 하단 여유 공간
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: screenHeight * 0.045,
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFDBC3A8),
                border: Border(
                  top: BorderSide(color: Color(0xFF70685F), width: 3),
                ),
              ),
            ),
          ),
          // 아이콘들
          Positioned(
            left: screenWidth * 0.1578,
            bottom: screenHeight * 0.01,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => PersonalSchedulePage(userId: userId,)),
                );
              },
              child: Image.asset(
                'assets/free-icon-calendar-5859234.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            left: (screenWidth - 30) / 2,
            bottom: screenHeight * 0.01,
            child: Image.asset(
              'assets/free-icon-add-icon-63747.png',
              width: 30,
              height: 30,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: screenWidth * 0.1578,
            bottom: screenHeight * 0.01,
            child: Image.asset(
              'assets/free-icon-friend-17701769.png',
              width: 30,
              height: 30,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
