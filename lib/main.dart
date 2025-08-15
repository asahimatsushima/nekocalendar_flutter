import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ←追加
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const NekoCalendarApp());
}

class NekoCalendarApp extends StatelessWidget {
  const NekoCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ねこまるカレンダー',
      theme: ThemeData(
        fontFamily: 'KTEGAKI',
        primarySwatch: Colors.blue,
      ),
      home: const CalendarPage(),
    );
  }
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, List<String>> _events = {};

  final TextEditingController _eventController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEventsFromFirestore();
  }

  Future<void> _loadEventsFromFirestore() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('events').get();
    final data = <DateTime, List<String>>{};

    for (var doc in snapshot.docs) {
      final dateStr = doc['date'] as String;
      final event = doc['event'] as String;
      final date = DateTime.parse(dateStr);
      data[date] = [...(data[date] ?? []), event];
    }

    setState(() {
      _events = data;
    });
  }

  Future<void> _saveEventToFirestore(String event) async {
    await FirebaseFirestore.instance.collection('events').add({
      'date': _selectedDay.toIso8601String(),
      'event': event,
    });
  }

  void _addEvent(String event) {
    if (event.isEmpty) return;
    setState(() {
      _events[_selectedDay] = (_events[_selectedDay] ?? [])..add(event);
    });
    _saveEventToFirestore(event);
    _eventController.clear();
  }

  void _showAddEventDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('予定を追加'),
        content: TextField(
          controller: _eventController,
          decoration: const InputDecoration(hintText: '予定を入力'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () {
              _addEvent(_eventController.text);
              Navigator.pop(context);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ねこまるカレンダー'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _selectedDay,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            calendarFormat: _calendarFormat,
            onDaySelected: (selectedDay, _) {
              setState(() {
                _selectedDay = selectedDay;
              });
              _showAddEventDialog();
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            calendarStyle: const CalendarStyle(
              todayDecoration:
                  BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
              selectedDecoration:
                  BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: (_events[_selectedDay] ?? [])
                  .map((event) => ListTile(title: Text(event)))
                  .toList(),
            ),
          )
        ],
      ),
    );
  }
}
