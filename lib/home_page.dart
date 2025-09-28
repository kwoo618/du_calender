import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:random_string/random_string.dart'; // 랜덤 문자열 생성
import 'group_detail_page.dart'; // 그룹 세부 페이지
import 'personalschedul_page.dart'; // 캘린더 화면
import 'settings_screen.dart'; // 설정 화면

class HomePage extends StatefulWidget {
  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _inviteCodeController = TextEditingController(); // 초대 코드 컨트롤러 추가
  User? user;

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser;
  }

  Future<void> _createGroup() async {
    if (_groupNameController.text.isNotEmpty) {
      String inviteCode = randomAlphaNumeric(6); // 랜덤 초대 코드 생성
      await _firestore.collection('groups').add({
        'name': _groupNameController.text,
        'members': [user!.uid],
        'inviteCode': inviteCode,
      });
      _groupNameController.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('그룹이 생성되었습니다!')));
    }
  }

  Future<void> _joinGroup() async {
    String inviteCode = _inviteCodeController.text; // 초대 코드 입력
    if (inviteCode.isNotEmpty) {
      QuerySnapshot snapshot = await _firestore
          .collection('groups')
          .where('inviteCode', isEqualTo: inviteCode)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot group = snapshot.docs.first;
        List<dynamic> members = group['members'];
        if (!members.contains(user!.uid)) {
          members.add(user!.uid); // 사용자 추가
          await _firestore.collection('groups').doc(group.id).update({
            'members': members,
          });
          _inviteCodeController.clear(); // 입력 필드 비우기
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('그룹에 참가했습니다!')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('이미 이 그룹의 회원입니다.')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('유효하지 않은 초대 코드입니다.')));
      }
    }
  }

  Future<void> _deleteGroup(String groupId) async {
    await _firestore.collection('groups').doc(groupId).delete();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('그룹이 삭제되었습니다!')));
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
          // 그룹 목록 표시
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
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    color: Color(0xFF70685F),
                    child: Center(
                      child: Text(
                        '그룹 목록',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _groupNameController,
                      decoration: InputDecoration(labelText: '그룹 이름'),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _createGroup,
                    child: Text('그룹 만들기'),
                  ),
                  // 초대 코드 입력 필드 추가
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _inviteCodeController,
                      decoration: InputDecoration(labelText: '초대 코드 입력'),
                    ),
                  ),
                  // 그룹 참가 버튼 추가
                  ElevatedButton(
                    onPressed: _joinGroup,
                    child: Text('그룹 참가하기'),
                  ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _firestore.collection('groups').where('members', arrayContains: user!.uid).snapshots(), // 참여한 그룹만 필터링
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }
                        final groups = snapshot.data!.docs;
                        return ListView.builder(
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            final group = groups[index];
                            return ListTile(
                              title: Text(group['name']),
                              subtitle: Text("초대 코드: ${group['inviteCode']}"),
                              onTap: () {
                                // 그룹 세부 페이지로 이동
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => GroupDetailPage(groupId: group.id), // 수정된 부분
                                  ),
                                );
                              },
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.black),
                                onPressed: () {
                                  _deleteGroup(group.id);
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 아이콘들
          Positioned(
            left: screenWidth * 0.1578,
            bottom: screenHeight * 0.02,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PersonalSchedulePage(userId:user!.uid,)), // 캘린더 화면으로 이동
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
            right: screenWidth * 0.1578,
            bottom: screenHeight * 0.02,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SettingsScreen()),
                );
              },
              child: Image.asset(
                'assets/free-icon-gear-1242494.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: HomePage(),
  ));
}
