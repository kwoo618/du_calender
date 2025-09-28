import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:math';
import 'settings_screen.dart'; // 설정 화면
import 'home_page.dart'; // 홈 화면

class GroupDetailPage extends StatefulWidget {
  final String groupId; // 그룹 ID를 받기 위한 생성자 매개변수
  const GroupDetailPage({required this.groupId});

  @override
  GroupDetailPageState createState() => GroupDetailPageState();
}

class GroupDetailPageState extends State<GroupDetailPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Map<DateTime, List<Map<String, dynamic>>> _events; // 이벤트 저장
  late List<Map<String, dynamic>> _selectedEvents; // 선택된 이벤트
  late DateTime _focusedDay; // 현재 집중된 날짜
  late DateTime _selectedDay; // 선택된 날짜
  final Random _random = Random();
  late String _userId; // 사용자 ID

  @override
  void initState() {
    super.initState();
    _events = {};
    _selectedEvents = [];
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
    _fetchGroupEvents(); // 그룹 이벤트 가져오기
  }

  Future<void> _fetchGroupEvents() async {
    User? user = _auth.currentUser;
    if (user != null) {
      QuerySnapshot snapshot = await _firestore.collection('events')
          .where('groupId', isEqualTo: widget.groupId) // 그룹 ID로 필터링
          .where('uid', isEqualTo: user.uid) // 사용자 ID로 필터링
          .get();

      for (var doc in snapshot.docs) {
        DateTime eventDate = (doc['date'] as Timestamp).toDate();
        if (_events[eventDate] == null) {
          _events[eventDate] = [];
        }
        _events[eventDate]!.add({
          'title': doc['title'],
          'color': Colors.blue,
        });
      }
      setState(() {});
    }
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
      _selectedEvents = _events[selectedDay] ?? [];
    });
  }

  void _addEvent(String event) {
    if (_events[_selectedDay] == null) {
      _events[_selectedDay] = [];
    }
    setState(() {
      _events[_selectedDay]!.add({'title': event, 'color': _getRandomColor()});
      _selectedEvents = _events[_selectedDay]!;
    });
    _saveEventToFirestore(event);
  }

  Future<void> _saveEventToFirestore(String event) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('events').add({
        'title': event,
        'date': _selectedDay,
        'uid': user.uid,
        'groupId': widget.groupId, // 그룹 ID 추가
      });
    }
  }

  void _removeEvent(String event) {
    setState(() {
      _events[_selectedDay]?.removeWhere((e) => e['title'] == event);
      _selectedEvents = _events[_selectedDay]!;
    });
    _removeEventFromFirestore(event);
  }

  Future<void> _removeEventFromFirestore(String event) async {
    User? user = _auth.currentUser;
    if (user != null) {
      QuerySnapshot snapshot = await _firestore.collection('events')
          .where('title', isEqualTo: event)
          .where('uid', isEqualTo: user.uid)
          .where('groupId', isEqualTo: widget.groupId) // 그룹 ID 추가
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
  }

  Color _getRandomColor() {
    return Color.fromARGB(
      255,
      _random.nextInt(256),
      _random.nextInt(256),
      _random.nextInt(256),
    );
  }

  Future<void> _showAddEventDialog() async {
    String? eventTitle;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('일정 추가하기'),
          content: TextField(
            onChanged: (value) {
              eventTitle = value;
            },
            decoration: InputDecoration(hintText: "일정 제목"),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('취소'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('추가'),
              onPressed: () {
                if (eventTitle != null && eventTitle!.isNotEmpty) {
                  _addEvent(eventTitle!);
                  Navigator.of(context).pop(); // 대화 상자 닫기
                }
              },
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildEventMarkers(DateTime day) {
    if (_events[day] != null && _events[day]!.isNotEmpty) {
      return _events[day]!.map((event) {
        return Positioned(
          bottom: 5,
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: event['color'],
              shape: BoxShape.circle,
            ),
          ),
        );
      }).toList();
    }
    return [];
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
          // 일정 표시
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
                  // 달력
                  Expanded(
                    flex: 3,
                    child: TableCalendar(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: _onDaySelected,
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, date, events) {
                          return Stack(
                            alignment: Alignment.center,
                            children: _buildEventMarkers(date),
                          );
                        },
                      ),
                      headerStyle: HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                        leftChevronIcon: Icon(
                          Icons.arrow_left,
                          color: Colors.black,
                        ),
                        rightChevronIcon: Icon(
                          Icons.arrow_right,
                          color: Colors.black,
                        ),
                      ),
                      onPageChanged: (focusedDay) {
                        setState(() {
                          _focusedDay = focusedDay;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  // 일정 목록
                  Expanded(
                    flex: 2,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _selectedEvents.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(_selectedEvents[index]['title']),
                          trailing: IconButton(
                            icon: Icon(Icons.delete,),
                            onPressed: () {
                              _removeEvent(_selectedEvents[index]['title']);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 하단 아이콘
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
          // 홈 버튼 (왼쪽 아이콘)
          Positioned(
            left: screenWidth * 0.1578,
            bottom: screenHeight * 0.01,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomePage()),
                );
              },
              child: Image.asset(
                'assets/free-icon-friend-17701769.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 일정 추가 아이콘 (가운데)
          Positioned(
            left: (screenWidth - 30) / 2,
            bottom: screenHeight * 0.01,
            child: GestureDetector(
              onTap: _showAddEventDialog,
              child: Image.asset(
                'assets/free-icon-add-icon-63747.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 설정 아이콘 (오른쪽)
          Positioned(
            right: screenWidth * 0.1578,
            bottom: screenHeight * 0.01,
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