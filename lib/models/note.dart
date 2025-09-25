class Note {
  final int? id; // id อาจเป็น null ก่อน insert
  final String title;
  final String content;
  final String? createdAt; // ทำให้เป็น nullable หรือใช้ DateTime

  Note({
    this.id,
    required this.title,
    required this.content,
    this.createdAt, // อาจจะตั้งค่าเมื่อสร้าง
  });

  // แปลง Note object เป็น Map object
  // keys ใน map ต้องตรงกับชื่อคอลัมน์ใน DB
  Map<String, dynamic> toMap() {
    return {
      'id': id, // id อาจถูกละเว้นตอน insert ถ้าเป็น AUTOINCREMENT
      'title': title,
      'content': content,
      'createdAt': createdAt ?? DateTime.now().toIso8601String(), // ตั้งค่า default ถ้า null
    };
  }

  // แปลง Map object (จาก DB) เป็น Note object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?, // ต้อง cast ประเภท
      title: map['title'] as String,
      content: map['content'] as String,
      createdAt: map['createdAt'] as String?,
    );
  }

  // (ทางเลือก) Override toString เพื่อการดีบักที่ง่ายขึ้น
  @override
  String toString() {
    return 'Note{id: $id, title: $title, content: $content, createdAt: $createdAt}';
  }
}
