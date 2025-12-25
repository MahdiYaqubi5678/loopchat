import 'package:flutter/material.dart';
import 'package:loopchat/services/chat/chat_service.dart';
import 'package:loopchat/themes/theme_provider.dart';
import 'package:provider/provider.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isCurrentUser;
  final String messageId;
  final String userId;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    required this.messageId,
    required this.userId,
  });

  // show options
  void _showOptions (BuildContext context, String messageId, String userId) {
    showModalBottomSheet(
      context: context, 
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              // report
              ListTile(
                leading: const Icon(Icons.flag),
                title: const Text("Report"),
                onTap: () {
                  Navigator.pop(context);
                  _reportMessage(context, messageId, userId);
                },
              ),

              // block
              ListTile(
                leading: const Icon(Icons.block),
                title: const Text("Block"),
                onTap: () {
                  Navigator.pop(context);
                  _blockUser(context, userId);
                },
              ),
              
              // cancel
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text("Cancel"),
                onTap: () => Navigator.pop(context),
              ),

            ],
          ), 
        );
      },
    );
  }

  // report user

  void _reportMessage(BuildContext context, String messageId, String userId) {
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text("Report Message"),
        content: const Text("Are you sure to report this message?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            }, 
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              ChatService().reportUser(messageId, userId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Message Reported!")),
              );
            }, 
            child: const Text("Report"),
          ),
        ],
      ),
    );
  }

  // block user

  void _blockUser(BuildContext context, String userId) {
    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text("Block User"),
        content: const Text("Are you sure to Block this User?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            }, 
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              ChatService().blockUser(userId);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("User Blocked!")),
              );
            }, 
            child: const Text("Block"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // light vs dark
    bool isDarkMode = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;

    return GestureDetector(
      onLongPress: () {
        if (!isCurrentUser) {
          // show options
          _showOptions(context, messageId, userId);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isCurrentUser 
          ? (isDarkMode ? Colors.green.shade600 : Colors.green.shade500)
          : (isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
        child: Text(
          message,
          style: TextStyle(
            color: isDarkMode 
            ? Colors.white 
            : (isDarkMode ? Colors.white : Colors.black)
          ),
        ),
      ),
    );
  }
}