import 'dart:async';
import 'dart:io'; // สำหรับ File
import 'package:path/path.dart'; // สำหรับ join path
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ch13_example/models/note.dart';

class DatabaseHelper {
  // ตั้งชื่อฐานข้อมูลและเวอร์ชัน
  static const _databaseName = "MyDatabase.db";
  static const _databaseVersion = 1;

  static const String tableNotes = 'notes';
  static const String columnId = 'id';
  static const String columnTitle = 'title';
  static const String columnContent = 'content';
  static const String columnCreatedAt = 'createdAt';

  Future<int> insertNote(Note note) async {
    Database db = await instance.database;
    // toMap() จะแปลง Note เป็น Map ที่เหมาะสม
    // ไม่ต้องใส่ id ใน map ถ้าเป็น AUTOINCREMENT, sqflite จัดการให้
    Map<String, dynamic> row = {
       columnTitle: note.title,
       columnContent: note.content,
       columnCreatedAt: note.createdAt ?? DateTime.now().toIso8601String()
    };
    int id = await db.insert(tableNotes, row);
    print('Inserted note with id: $id');
    return id; // ส่งคืน ID ที่สร้างขึ้นใหม่
  }


  // ทำให้คลาสนี้เป็น singleton
  DatabaseHelper._privateConstructor(); // Constructor ส่วนตัว
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor(); // อินสแตนซ์เดียว

  // มีการอ้างอิงฐานข้อมูลเพียงอินสแตนซ์เดียว
  static Database? _database; // ใช้ ? เพื่อให้เป็น nullable ในตอนแรก

  // Getter สำหรับฐานข้อมูล (เปิดถ้ายังไม่ได้เปิด)
  Future<Database> get database async {
    if (_database != null) return _database!; // ถ้าเปิดแล้ว ส่งคืนเลย
    // ถ้ายังไม่ได้เปิด ให้เปิดฐานข้อมูล
    _database = await _initDatabase();
    return _database!;
  }

  // เมธอดสำหรับเปิด (หรือสร้าง) ฐานข้อมูลบนดิสก์
  Future<Database> _initDatabase() async {
    // 1. หาพาธที่เหมาะสมสำหรับเก็บฐานข้อมูล (ใช้ path_provider)
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    print('Database path: $path'); // สำหรับดีบัก

    // 2. เปิดฐานข้อมูลที่พาธนั้น
    // onCreate จะถูกเรียกเฉพาะครั้งแรกที่ฐานข้อมูลถูกสร้างขึ้น
    // onUpgrade จะถูกเรียกเมื่อ _databaseVersion เพิ่มขึ้น
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate, // ฟังก์ชันที่จะเรียกเมื่อสร้าง DB ครั้งแรก
      // onUpgrade: _onUpgrade, // (ทางเลือก) ฟังก์ชันสำหรับจัดการการอัปเกรด schema
    );
  }

  // เมธอดที่เรียกเมื่อฐานข้อมูลถูกสร้างขึ้นครั้งแรก
  // ใช้สำหรับสร้างตารางเริ่มต้น
  Future _onCreate(Database db, int version) async {
    print('Creating database tables...');
    // ใช้ db.execute เพื่อรันคำสั่ง SQL CREATE TABLE
    // (รายละเอียดการสร้างตารางจะอยู่ในหัวข้อถัดไป)
     await db.execute('''
    CREATE TABLE notes (
      id INTEGER PRIMARY KEY AUTOINCREMENT, -- คีย์หลัก, สร้าง ID อัตโนมัติ
      title TEXT NOT NULL,                 -- หัวข้อ, ต้องไม่เป็น null
      content TEXT NOT NULL,               -- เนื้อหา, ต้องไม่เป็น null
      createdAt TEXT                       -- วันที่สร้าง (เก็บเป็น TEXT หรือ INTEGER ก็ได้)
    )
     ''');
    print('Tables created.');
  }

  // --- เมธอด CRUD จะถูกเพิ่มที่นี่ ---

  // เมธอด Delete
  Future<int> deleteNote(int id) async {
    Database db = await instance.database;
    return await db.delete(
      tableNotes,
      where: '$columnId = ?', // ระบุแถวที่จะลบด้วย ID
      whereArgs: [id],
    );
  }


}

