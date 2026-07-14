import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Current User
  User? get currentUser => _auth.currentUser;

  // Get All Users
  Stream<QuerySnapshot> getUsers() {
    return _firestore
        .collection('users')
        .orderBy('name')
        .snapshots();
  }

  // Generate Chat Room ID
  String getChatRoomId(String user1, String user2) {
    List<String> ids = [user1, user2];
    ids.sort();
    return ids.join("_");
  }

  // Send Message
  Future<void> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    if (message.trim().isEmpty) return;

    final senderId = currentUser!.uid;

    final roomId = getChatRoomId(senderId, receiverId);

    MessageModel newMessage = MessageModel(
      senderId: senderId,
      receiverId: receiverId,
      message: message.trim(),
      timestamp: Timestamp.now(),
      isRead: false,
    );

    await _firestore
        .collection("chat_rooms")
        .doc(roomId)
        .collection("messages")
        .add(newMessage.toMap());

    // Update chat room info
    await _firestore.collection("chat_rooms").doc(roomId).set({
      "participants": [senderId, receiverId],
      "lastMessage": message.trim(),
      "lastMessageTime": Timestamp.now(),
    }, SetOptions(merge: true));
  }

  // Get Messages
  Stream<QuerySnapshot> getMessages(
      String senderId,
      String receiverId,
      ) {
    String roomId = getChatRoomId(senderId, receiverId);

    return _firestore
        .collection("chat_rooms")
        .doc(roomId)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }

  // Mark Message as Read
  Future<void> markAsRead(
      String roomId,
      String messageId,
      ) async {
    await _firestore
        .collection("chat_rooms")
        .doc(roomId)
        .collection("messages")
        .doc(messageId)
        .update({
      "isRead": true,
    });
  }

  // Delete Message
  Future<void> deleteMessage(
      String roomId,
      String messageId,
      ) async {
    await _firestore
        .collection("chat_rooms")
        .doc(roomId)
        .collection("messages")
        .doc(messageId)
        .delete();
  }

  // Update Online Status
  Future<void> updateOnlineStatus(bool status) async {
    if (currentUser == null) return;

    await _firestore
        .collection("users")
        .doc(currentUser!.uid)
        .update({
      "isOnline": status,
      "lastSeen": FieldValue.serverTimestamp(),
    });
  }
}