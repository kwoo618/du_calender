import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gonghakjeje/settings_screen.dart';
import 'package:table_calendar/table_calendar.dart';
import 'home_page.dart';

class PersonalSchedulePage extends StatefulWidget {
  final String userId;
  const PersonalSchedulePage({required this.userId, super.key});

  @override
  _PersonalSchedulePageState createState() => _PersonalSchedulePageState();
}

class _PersonalSchedulePageState extends State<PersonalSchedulePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime? _selectedDate;
  final TextEditingController _eventNameController = TextEditingController();
  late Map<DateTime, List<Map<String, dynamic>>> _events;
  late List<Map<String, dynamic>> _selectedEvents;
  late DateTime _focusedDay;

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void initState() {
    super.initState();
    _events = {};
    _selectedEvents = [];
    _focusedDay = DateTime.now();
    _selectedDate = DateTime.now();
    _fetchPersonalEvents();

    // 사용자 로그인 상태에 따른 개인 일정 불러오기
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _fetchPersonalEvents(); // 로그인 시 개인 일정 불러오기
      } else {
        // 로그아웃 시 초기화
        _events.clear();
        _selectedEvents.clear();
        setState(() {});
      }
    });
  }

  Future<void> _fetchPersonalEvents() async {
    QuerySnapshot snapshot = await _firestore.collection('events')
        .where('uid', isEqualTo: widget.userId)
        .where('groupId', isEqualTo: null)
        .get();

    Map<DateTime, List<Map<String, dynamic>>> events = {};
    for (var doc in snapshot.docs) {
      DateTime eventDate = (doc['date'] as Timestamp).toDate();
      DateTime eventDateOnly = DateTime(
          eventDate.year, eventDate.month, eventDate.day); // 시간 부분 제거

      if (events[eventDateOnly] == null) {
        events[eventDateOnly] = [];
      }
      events[eventDateOnly]!.add({
        'title': doc['title'],
        'color': Colors.blue,
      });
    }

    setState(() {
      _events = events;
      // 초기 로딩 시 선택된 날짜의 이벤트를 불러오지 않음
      _selectedEvents = _events[_selectedDate!] ?? []; // 현재 날짜의 이벤트로 초기화할 수도 있음
    });
  }

  Future<void> _addEvent() async {
    if (_eventNameController.text.isNotEmpty && _selectedDate != null) {
      User? user = _auth.currentUser; // 현재 로그인한 사용자 가져오기
      if (user != null) { // 사용자가 로그인했을 경우
        await _firestore.collection('events').add({
          'title': _eventNameController.text,
          'date': Timestamp.fromDate(_selectedDate!),
          'uid': user.uid, // 사용자 ID 추가
          'groupId': null, // 개인 일정은 그룹 ID를 null로 설정
        });

        // 로컬 이벤트 목록에 추가
        if (_events[_selectedDate!] == null) {
          _events[_selectedDate!] = [];
        }
        _events[_selectedDate!]!.add({'title': _eventNameController.text, 'color': Colors.blue});

        // 선택된 날짜의 이벤트 업데이트
        setState(() {
          _selectedEvents = _events[_selectedDate!] ?? [];
          _eventNameController.clear();
        });
      }
    }
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDate = selectedDay; // 날짜 선택 시 상태 업데이트
      _focusedDay = focusedDay;
      _selectedEvents = _events[selectedDay] ?? [];
    });
  }

  void _showEventDialog(String title) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('일정 선택'),
          content: Text('일정: $title'),
          actions: [
            TextButton(
              onPressed: () {
                _removeEvent(title);
                Navigator.of(context).pop();
              },
              child: Text('삭제'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('취소'),
            ),
          ],
        );
      },
    );
  }

  void _removeEvent(String event) {
    setState(() {
      _events[_selectedDate]?.removeWhere((e) => e['title'] == event);
      _selectedEvents = _events[_selectedDate] ?? []; // 선택된 이벤트 업데이트
    });
    _removeEventFromFirestore(event);
  }

  Future<void> _removeEventFromFirestore(String event) async {
    User? user = _auth.currentUser;
    if (user != null) {
      QuerySnapshot snapshot = await _firestore.collection('events')
          .where('title', isEqualTo: event)
          .where('uid', isEqualTo: user.uid) // 사용자 ID로 필터링
          .where('groupId', isEqualTo: null) // 그룹 ID가 null인 개인 일정만 삭제
          .get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
  }

  Color _getDateColor(DateTime date) {
    return _events[date] != null && _events[date]!.isNotEmpty ? Colors.blue : Colors.transparent;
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
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            )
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
          // 전체 박스
          Positioned(
            left: (screenWidth - 368) / 2,
            top: screenHeight * 0.1027,
            child: Container(
              width: 368,
              height: screenHeight * 0.863,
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
                  // 제목 텍스트
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      '개인 일정',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // 캘린더
                  Expanded(
                    flex: 3,
                    child: TableCalendar(
                      firstDay: DateTime.now().subtract(Duration(days: 365)),
                      lastDay: DateTime.now().add(Duration(days: 365)),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(day, _selectedDate!),
                      onDaySelected: _onDaySelected,
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, date, events) {
                          return Stack(
                            alignment: Alignment.center,
                            children: _buildEventMarkers(date), // 날짜에 맞는 이벤트 마커 표시
                          );
                        },
                        defaultBuilder: (context, day, focusedDay) {
                          return GestureDetector(
                            onTap: () {
                              _onDaySelected(day, focusedDay); // 날짜 선택 시 이벤트 로드
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: _getDateColor(day),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Center(child: Text('${day.day}')),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // 일정 리스트
                  Expanded(
                    flex: 2,
                    child: ListView.builder(
                      itemCount: _selectedEvents.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(_selectedEvents[index]['title']),
                          onTap: () {
                            _showEventDialog(_selectedEvents[index]['title']);
                          },
                        );
                      },
                    ),
                  ),
                  // 일정 이름 입력 필드
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _eventNameController,
                      decoration: InputDecoration(labelText: '일정 이름'),
                    ),
                  ),
                  // 버튼
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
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
                      GestureDetector(
                        onTap: _addEvent,
                        child: Image.asset(
                          'assets/free-icon-add-icon-63747.png',
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                        ),
                      ),
                      GestureDetector(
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
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}