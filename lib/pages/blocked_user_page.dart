import 'package:flutter/material.dart';
import 'package:loopchat/components/user_tile.dart';
import 'package:loopchat/services/auth/auth_service.dart';
import 'package:loopchat/services/chat/chat_service.dart';

class BlockedUsersPage extends StatelessWidget {
  BlockedUsersPage({super.key});

  // get chat & auth
  final ChatService chatService = ChatService();
  final AuthService authService = AuthService();

  // show unblocked users to confirm
  void _showUnblockedUsers(BuildContext context, String userId) {
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text("Unblocked User"),
        content: const Text("Are you sure to unblock this user?"),
        actions: [
          // cancel
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Cancel"),
          ),

          // unblock user
          TextButton(
            onPressed: () {
              chatService.unblockUser(userId);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User Blocked!")));
            }, 
            child: const Text("Unblock"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    String userId = authService.getCurrentUser()!.uid;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        title: const Center(
          child: Text("B L O C K E D   U S E R S"),
        ),
        actions: const [],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: chatService.getBlockedUsersStream(userId), 
        builder: (context, snapshot) {
          // errors
          if (snapshot.hasError) {
            return const Center(
              child: Text("Error Loading..."),
            );
          }
          
          // loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final blockedUsers = snapshot.data ?? [];

          // no users
          if (blockedUsers.isEmpty) {
            return const Center(
              child: Text("No blocked users yet"),
            );
          }

          // loaded complete
          return ListView.builder(
            itemCount: blockedUsers.length,
            itemBuilder: (context, index) {
              final user = blockedUsers[index];
              return UserTile(
                text: user["email"], 
                onTap: () => _showUnblockedUsers(context, user['uid']),
              );
            },
          );
        },
      ),
    );
  }
}