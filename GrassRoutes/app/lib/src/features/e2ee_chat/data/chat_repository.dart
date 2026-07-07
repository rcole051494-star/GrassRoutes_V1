import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/data/auth_provider.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return ChatMessage(
      id: doc.id,
      senderId: data?['senderId'] ?? '',
      text: data?['text'] ?? '',
      timestamp: (data?['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class ChatPreview {
  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final Map<String, String> participantNames; // Added to easily show names

  ChatPreview({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    this.lastMessageAt,
    this.participantNames = const {},
  });

  factory ChatPreview.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return ChatPreview(
      chatId: doc.id,
      participants: List<String>.from(data?['participants'] ?? []),
      lastMessage: data?['lastMessage'] ?? '',
      lastMessageAt: (data?['lastMessageAt'] as Timestamp?)?.toDate(),
      participantNames: Map<String, String>.from(data?['participantNames'] ?? {}),
    );
  }
}

class ChatRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ChatRepository(this._firestore, this._auth);

  String _getChatId(String uid1, String uid2) {
    final uids = [uid1, uid2];
    uids.sort();
    return '${uids[0]}_${uids[1]}';
  }

  Stream<List<ChatPreview>> watchChats() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection('chats')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatPreview.fromFirestore(doc)).toList());
  }

  Stream<List<ChatMessage>> watchMessages(String otherUserId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);
    final chatId = _getChatId(uid, otherUserId);

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList());
  }

  Future<void> sendMessage(String otherUserId, String otherUserName, String text) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    
    // Attempt to fetch current user's name
    String myName = 'Anonymous';
    try {
      final doc = await _firestore.collection('users').doc(uid).collection('private').doc('profile').get();
      if (doc.exists) {
         myName = doc.data()?['legalName'] ?? myName;
      }
    } catch (_) {}

    final chatId = _getChatId(uid, otherUserId);

    final chatDoc = _firestore.collection('chats').doc(chatId);
    
    final messageData = {
      'senderId': uid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    };

    // Use a batch to write message and update parent chat
    final batch = _firestore.batch();
    
    batch.set(
      chatDoc, 
      {
        'participants': [uid, otherUserId],
        'participantNames': {
           uid: myName,
           otherUserId: otherUserName,
        },
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    
    final messageRef = chatDoc.collection('messages').doc();
    batch.set(messageRef, messageData);
    
    await batch.commit();
  }

  Future<void> reportUser(String reportedUserId, String reportedUserName) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('reports').add({
      'reporterId': uid,
      'reportedId': reportedUserId,
      'reportedName': reportedUserName,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  Future<void> blockUser(String blockedUserId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _firestore.collection('users').doc(uid).set({
      'blockedUsers': FieldValue.arrayUnion([blockedUserId])
    }, SetOptions(merge: true));
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(FirebaseFirestore.instance, FirebaseAuth.instance);
});

final chatsProvider = StreamProvider<List<ChatPreview>>((ref) async* {
  final repo = ref.watch(chatRepositoryProvider);
  final blockedUsers = ref.watch(blockedUsersProvider).value ?? [];
  final myUid = FirebaseAuth.instance.currentUser?.uid;
  
  final chatStream = repo.watchChats();
  await for (final chats in chatStream) {
    yield chats.where((chat) {
      if (myUid == null) return true;
      final otherUid = chat.participants.firstWhere((id) => id != myUid, orElse: () => '');
      return !blockedUsers.contains(otherUid);
    }).toList();
  }
});

final messagesProvider = StreamProvider.family<List<ChatMessage>, String>((ref, otherUserId) {
  return ref.watch(chatRepositoryProvider).watchMessages(otherUserId);
});
