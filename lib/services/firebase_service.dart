import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- AUTHENTICATION ---
  // Google Sign-In untuk Platform Web
  Future<UserCredential?> signInWithGoogleWeb() async {
    // Cipta Google Auth Provider khusus untuk pelayar web
    GoogleAuthProvider googleProvider = GoogleAuthProvider();
    
    // Membuka tetingkap popup untuk memilih akaun Google
    return await _auth.signInWithPopup(googleProvider);
  }
  
  // Register (Daftar Pengguna)
  Future<UserCredential?> registerWithEmail(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  // Login (Log Masuk)
  Future<UserCredential?> loginWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Logout (Log Keluar)
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Dapatkan ID Pengguna Semasa (UID)
  String? get currentUserId => _auth.currentUser?.uid;

  // --- FIRESTORE CRUD ---

  // CREATE: Tambah Task Baru (Disimpan mengikut UID pengguna)
  Future<void> addTask({
    required String title,
    required String description,
    required bool isUrgent,
    required String colorHex,
    dynamic dueDate, // Menyokong objek Timestamp atau bernilai null
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('Pengguna tidak log masuk');

      // Disimpan ke dalam koleksi utama 'tasks'
      await _firestore.collection('tasks').add({
        'userId': userId,
        'title': title,
        'description': description,
        'isUrgent': isUrgent,
        'color': colorHex, 
        'dueDate': dueDate, 
        'isDone': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  // READ: Ambil Stream data tugasan milik pengguna semasa sahaja dari koleksi utama 'tasks'
  Stream<QuerySnapshot> getTasksStream() {
    String uid = currentUserId ?? '';
    return _firestore
        .collection('tasks') // ✅ Ditukar daripada sub-koleksi ke koleksi utama supaya selari dengan fungsi 'addTask'
        .where('userId', isEqualTo: uid) // Memastikan pengguna hanya membaca tugasan milik mereka sahaja
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // UPDATE: Mengemas kini data medan fleksibel menggunakan parameter Map (Sesuai untuk fungsi Edit Screen baharu)
  Future<void> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('tasks') // ✅ Ditukar ke koleksi utama 'tasks'
          .doc(taskId)
          .update(data); // Mengemas kini secara dinamik (isDone, title, description, color, isUrgent)
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  // DELETE: Padam Task dari koleksi 'tasks'
  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore
          .collection('tasks') // ✅ Ditukar ke koleksi utama 'tasks'
          .doc(taskId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }
}
