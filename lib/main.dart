
// lib/main.dart
import 'package:flutter/material.dart';
import 'helpers/database_helper.dart'; // Import helper
import 'models/note.dart';         // Import model
import 'package:sqflite/sqflite.dart';

// ฟังก์ชันทดสอบ Database
Future<void> _testDatabase() async {
  print('\n--- เริ่มต้นการทดสอบ Database ---');
  final dbHelper = DatabaseHelper.instance;
  final db = await dbHelper.database; //เปิดฐานข้อมูล
}

void main(){
  runApp(const MaterialApp(
    home: MyDatabase()
  )
  );
  //_testDatabase();
}

class MyDatabase extends StatefulWidget {
  const MyDatabase({super.key});

  @override
  State<MyDatabase> createState() => _MyDatabaseState();
}

class _MyDatabaseState extends State<MyDatabase> {
  DatabaseHelper dbHelper = DatabaseHelper.instance;
  Database? db;
  Note myNote = Note(title: 'Note ทดสอบ 1', content: 'นี่คือเนื้อหาแรก');

  @override
  void initState(){
    super.initState();
    _initDatabase();
  }


  Future<void> _initDatabase() async{
    db = await dbHelper.database;
  }



  @override
  Widget build(BuildContext context) {
    dbHelper.insertNote(myNote);
    dbHelper.deleteNote(1);
    return const Placeholder();
  }
}