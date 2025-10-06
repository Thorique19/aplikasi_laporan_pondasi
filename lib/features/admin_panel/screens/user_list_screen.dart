// lib/features/admin_panel/screens/user_list_screen.dart
import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../services/admin_service.dart';
import 'edit_user_screen.dart'; // Nanti kita buat file ini

class UserListScreen extends StatefulWidget {
  const UserListScreen({Key? key}) : super(key: key);

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final AdminService _adminService = AdminService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<UserModel>>(
        stream: _adminService.getGuruList(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data guru."));
          }

          final userList = snapshot.data!;
          return ListView.builder(
            itemCount: userList.length,
            itemBuilder: (context, index) {
              final user = userList[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text(user.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${user.username} - ${user.lokasiPondasi}"),
                  trailing: Chip(
                    label: Text(
                      user.status,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor:
                        user.status == 'Aktif' ? Colors.green : Colors.red,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditUserScreen(user: user),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
