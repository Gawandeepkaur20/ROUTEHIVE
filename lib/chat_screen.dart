import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'dart:typed_data';

class ChatScreen extends StatefulWidget {
  final String rideId;

  const ChatScreen({super.key, required this.rideId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {

  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  String get userId =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  // ================= SEND MESSAGE =================
  Future<void> sendMessage({String? imageBase64}) async {
    if (imageBase64 != null &&
    imageBase64.length > 800000) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Image too large"),
    ),
  );
  return;
}

    

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.rideId)
        .collection('messages')
        .add({
      'senderId': userId,
      'message': controller.text.trim(),
      'imageBase64': imageBase64,
      'timestamp': FieldValue.serverTimestamp(),
      'seenBy': [userId],
    });

    controller.clear();

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.rideId)
        .set({'typing': null}, SetOptions(merge: true));
  }

  // ================= IMAGE PICK =================
 

Future<void> pickImage() async {
  final picker = ImagePicker();
  final picked =
      await picker.pickImage(source: ImageSource.gallery);

  if (picked == null) return;

  final compressedBytes =
      await FlutterImageCompress.compressWithFile(
    picked.path,
    quality: 40, // lower = smaller size
    minWidth: 600,
    minHeight: 600,
  );

  if (compressedBytes == null) return;

  final base64Image =
      base64Encode(compressedBytes);

  await sendMessage(imageBase64: base64Image);
}


  // ================= MARK AS SEEN =================
  Future<void> markAsSeen(String messageId) async {
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.rideId)
        .collection('messages')
        .doc(messageId)
        .update({
      'seenBy': FieldValue.arrayUnion([userId])
    });
  }

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.rideId)
          .snapshots(),
      builder: (context, chatSnapshot) {

        final chatData =
            chatSnapshot.data?.data()
                as Map<String, dynamic>?;

        final typingUser = chatData?['typing'];
        final driverName = chatData?['driverName'] ?? "Driver";
        final driverPhoto = chatData?['driverPhoto'];

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),

          // ================= APPBAR =================
          appBar: AppBar(
           flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color.fromARGB(255, 89, 85, 160),
          Color(0xFF22C1C3),
        ],
      ),
    ),
  ),
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
            title: Row(
              children: [
                CircleAvatar(
                  backgroundImage:
                      driverPhoto != null
                          ? NetworkImage(driverPhoto)
                          : null,
                  child: driverPhoto == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      driverName,
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.white
                          
                          ),
                    ),
                    if (typingUser != null &&
                        typingUser != userId)
                      Text(
                        "Typing...",
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white70),
                      ),
                  ],
                )
              ],
            ),
          ),

          // ================= BODY =================
          body: Column(
            children: [

              // MESSAGE LIST
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('chats')
                      .doc(widget.rideId)
                      .collection('messages')
                      .orderBy('timestamp')
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (!snapshot.hasData) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }

                    final messages =
                        snapshot.data!.docs;

                    if (messages.isEmpty) {
                      return const Center(
                          child: Text("No messages yet"));
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder:
                          (context, index) {

                        final doc = messages[index];
                        final data =
                            doc.data()
                                as Map<String, dynamic>;

                        final isMe =
                            data['senderId'] == userId;

                        final seenBy =
                            List<String>.from(
                                data['seenBy'] ?? []);

                        if (!isMe &&
                            !seenBy.contains(userId)) {
                          markAsSeen(doc.id);
                        }

                        final timestamp =
                            data['timestamp'] is Timestamp
                                ? DateFormat('hh:mm a')
                                    .format((data['timestamp']
                                            as Timestamp)
                                        .toDate())
                                : "";

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(12),
                            constraints:
                                const BoxConstraints(maxWidth: 260),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? const Color(0xFF5955A0)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.end,
                              children: [

                                // IMAGE DISPLAY (Base64)
                                if (data['imageBase64'] != null)
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    child: Image.memory(
                                      base64Decode(
                                          data['imageBase64']),
                                      height: 150,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                if (data['message'] != null &&
                                    data['message'] != "")
                                  Text(
                                    data['message'],
                                    style: GoogleFonts.inter(
                                      color: isMe
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),

                                const SizedBox(height: 4),

                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      timestamp,
                                      style: GoogleFonts.inter(
                                        fontSize: 10,
                                        color: isMe
                                            ? Colors.white70
                                            : Colors.grey,
                                      ),
                                    ),
                                    if (isMe)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 4),
                                        child: Icon(
                                          seenBy.length > 1
                                              ? Icons.done_all
                                              : Icons.done,
                                          size: 14,
                                          color: seenBy.length > 1
                                              ? Colors.lightBlueAccent
                                              : Colors.white70,
                                        ),
                                      )
                                  ],
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // ================= INPUT BAR =================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                color: Colors.white,
                child: Row(
                  children: [

                    IconButton(
                      icon: const Icon(Icons.image),
                      onPressed: pickImage,
                    ),

                    Expanded(
                      child: TextField(
                        controller: controller,
                        onChanged: (value) {
                          FirebaseFirestore.instance
                              .collection('chats')
                              .doc(widget.rideId)
                              .set({
                            'typing':
                                value.isEmpty
                                    ? null
                                    : userId
                          }, SetOptions(merge: true));
                        },
                        decoration: const InputDecoration(
                          hintText: "Type message...",
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () => sendMessage(),
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}