import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'login_screen.dart'; 
import 'profile_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  
  DateTime _selectedDate = DateTime.now();
  String _selectedFilter = 'All'; 
  late AnimationController _avatarController;

  String _currentAvatarUrl = 'https://api.dicebear.com/7.x/avataaars/png?seed=Aneka';

  @override
  void initState() {
    super.initState();
    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E3A8A), 
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B), 
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Color _getCardColor(String? colorHex) {
    if (colorHex == null || colorHex.isEmpty) return const Color(0xFFF1F5F9);
    try {
      return Color(int.parse(colorHex));
    } catch (e) {
      return const Color(0xFFF1F5F9);
    }
  }

  String _getSubtitleText(int totalTasks) {
    if (totalTasks == 0) {
      return "🎉 All clear! Time to relax or add a new goal.";
    } else if (totalTasks == 1) {
      return "✨ Just 1 task pending. You've got this!";
    } else {
      return "🚀 Let's crush your $totalTasks pending tasks today!";
    }
  }

  void _handleSignOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayName = _currentUser?.displayName ?? 
        (_currentUser?.email != null ? _currentUser!.email!.split('@')[0] : 'User');

    displayName = displayName.toUpperCase();

    return Scaffold(
      backgroundColor: Colors.white, 
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('userId', isEqualTo: _currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          var docs = snapshot.data?.docs ?? [];
          int totalPendingTasks = docs.where((doc) => (doc.data() as Map<String, dynamic>)['isDone'] != true).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- TOP BLUE HEADER CONTAINER ---
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E3A8A), 
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Welcome back,', 
                                        style: TextStyle(fontSize: 16, color: Colors.blue.shade200, fontWeight: FontWeight.w400, letterSpacing: 0.5)
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: _handleSignOut,
                                        icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 18),
                                        tooltip: 'Logout',
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    displayName,
                                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 500),
                                    child: Text(
                                      _getSubtitleText(totalPendingTasks),
                                      key: ValueKey<int>(totalPendingTasks),
                                      style: TextStyle(
                                        fontSize: 14, 
                                        color: Colors.blue.shade100, 
                                        fontWeight: FontWeight.w400,
                                        fontStyle: FontStyle.italic
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () async {
                                final selectedAvatar = await Navigator.push<String>(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                                );
                                if (selectedAvatar != null) {
                                  setState(() {
                                    _currentAvatarUrl = selectedAvatar;
                                  });
                                }
                              },
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                                  CurvedAnimation(parent: _avatarController, curve: Curves.easeInOut),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withOpacity(0.25), width: 3),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
                                  ),
                                  child: CircleAvatar(
                                    radius: 46, 
                                    backgroundColor: Colors.white,
                                    child: ClipOval(
                                      child: Image.network(
                                        _currentAvatarUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.person, color: Color(0xFF1E3A8A), size: 46);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        
                        InkWell(
                          onTap: () => _selectDate(context), 
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15), 
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month_outlined, size: 18, color: Colors.white),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('EEE, dd MMMM yyyy').format(_selectedDate),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- HORIZONTAL FILTERS SECTION ---
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: ['All', 'Urgent', 'Incomplete', 'Done'].map((filter) {
                    bool isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        selectedColor: const Color(0xFF1E3A8A),
                        backgroundColor: const Color(0xFFF1F5F9),
                        elevation: isSelected ? 2 : 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // --- TASK LIST SECTION ---
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'An error occurred loading tasks.\n${snapshot.error}', 
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)));
                    }

                    var filteredDocs = docs;

                    if (_selectedFilter != 'All') {
                      filteredDocs = filteredDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        if (_selectedFilter == 'Urgent') return data['isUrgent'] == true;
                        if (_selectedFilter == 'Done') return data['isDone'] == true;
                        if (_selectedFilter == 'Incomplete') return data['isDone'] != true;
                        return true;
                      }).toList();
                    }

                    if (filteredDocs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center, 
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text('No tasks available here', style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredDocs.length,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      itemBuilder: (context, index) {
                        final data = filteredDocs[index].data() as Map<String, dynamic>;
                        final docId = filteredDocs[index].id;
                        Color cardColor = _getCardColor(data['color']);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: data['isUrgent'] == true ? Colors.red : const Color(0xFF1E3A8A).withOpacity(0.5), 
                                    width: 6
                                  )
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(20),
                                title: Text(
                                  data['title'] ?? '',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B)),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 6),
                                    Text(data['description'] ?? '', style: const TextStyle(color: Color(0xFF475569), height: 1.4)),
                                    if (data['isUrgent'] == true)
                                      Container(
                                        margin: const EdgeInsets.only(top: 12),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                                        child: const Text(
                                          'URGENT', 
                                          style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w900),
                                        ),
                                      )
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.mode_edit_outline_outlined, color: Color(0xFF1E3A8A)),
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditTaskScreen(
                                            taskId: docId,
                                            currentTitle: data['title'] ?? '',
                                            currentDesc: data['description'] ?? '',
                                            initialIsUrgent: data['isUrgent'] == true,
                                            initialIsDone: data['isDone'] == true,
                                            initialColorHex: data['color'],
                                          ),
                                        ),
                                      ),
                                    ),
                                    
                                    // --- BUTANG TONG SAMPAH DENGAN CONFIRMATION DIALOG DI SINI ---
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              title: const Row(
                                                children: [
                                                  Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                                                  SizedBox(width: 10),
                                                  Text('Confirm Delete', style: TextStyle(fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                              content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(context).pop(),
                                                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF475569))),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    _firebaseService.deleteTask(docId);
                                                    Navigator.of(context).pop();
                                                    
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(
                                                        content: Text('Task deleted successfully'),
                                                        backgroundColor: Colors.redAccent,
                                                        behavior: SnackBarBehavior.floating,
                                                      ),
                                                    );
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.redAccent,
                                                    foregroundColor: Colors.white,
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                  ),
                                                  child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('New Task', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
      ),
    );
  }
}