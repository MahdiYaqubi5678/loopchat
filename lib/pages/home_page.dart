import 'package:flutter/material.dart';
import 'package:loopchat/components/my_drawer.dart';
import 'package:loopchat/components/user_tile.dart';
import 'package:loopchat/pages/chat_page.dart';
import 'package:loopchat/services/auth/auth_service.dart';
import 'package:loopchat/services/chat/chat_service.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  // chat & auth service
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey,
        title: const Center(
          child: Text(
            "U S E R S",
          ),
        ),
      ),
      drawer: const MyDrawer(),
      body: _buildUserList(),
    );
  }

  Widget _buildUserList() {
    return StreamBuilder(
      stream: _chatService.getUsersStreamExcludingBlocked(), 
      builder: (context, snapshot) {
        // errors
        if (snapshot.hasError) {
          return const Text("Error");
        }

        // loadings
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text("Loading...");
        }

        // return list view
        return ListView(
          children: snapshot.data!
              .map<Widget>((userData) => _buildUserListItem(userData, context))
              .toList(),
        );    
      },
    );
  }

  Widget _buildUserListItem (Map<String, dynamic> userData, BuildContext context) {
    // display all users except current user
    if (userData["Email"] != _authService.getCurrentUser()) {
      return UserTile(
        text: userData["email"], 
        onTap: () {
          // tapped in user => go to the users chat screen
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => ChatPage(
              reciverEmail: userData["email"],
              reciverID: userData["uid"],
            ),
            ),
          );
        },
      ); 
    } else {
      return Container();
    }
  }
}