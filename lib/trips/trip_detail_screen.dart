import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
void _inviteFriends(Map<String, dynamic> trip) {
  final tripDateTime =
      (trip['tripDateTime'] as Timestamp).toDate();

  final message = """
🚗 Join my trip!

📍 ${trip['source']} → ${trip['destination']}
📅 ${DateFormat('dd MMM yyyy').format(tripDateTime)}
⏰ ${DateFormat('hh:mm a').format(tripDateTime)}

Let’s travel together!
""";

  Share.share(message);
}
  Future<Map<String, dynamic>?> _getUserData(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (!doc.exists) return null;
    return doc.data();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('trips')
          .doc(widget.tripId)
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData || snapshot.data!.data() == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final trip =
            snapshot.data!.data() as Map<String, dynamic>;

        final user = FirebaseAuth.instance.currentUser;
        final creatorId = trip['createdBy'];

        final members =
            List<String>.from(trip['members'] ?? []);

        final maxMembers = trip['maxMembers'] ?? 1;
        final totalCost =
            (trip['totalCost'] ?? 0).toDouble();

        final costPerPerson =
            totalCost / maxMembers;

        final tripDateTime =
            (trip['tripDateTime'] as Timestamp).toDate();

        final now = DateTime.now();
        final isCompleted =
            tripDateTime.isBefore(now);

        final joined =
            members.contains(user?.uid);

        final full =
            members.length >= maxMembers;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FC),

          appBar: AppBar(
            elevation: 0,
            toolbarHeight: 70,
            systemOverlayStyle: SystemUiOverlayStyle.light,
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
            title: Text(
              "Trip Details",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            actions: [
              if (user?.uid == creatorId)
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('trips')
                        .doc(widget.tripId)
                        .delete();
                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                )
            ],
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// IMAGE
                // if (trip['imagePath'] != null &&
                //     trip['imagePath'] != "")
                //   ClipRRect(
                //     borderRadius: BorderRadius.circular(20),
                //     child: Image.file(
                //       File(trip['imagePath']),
                //       height: 200,
                //       width: double.infinity,
                //       fit: BoxFit.cover,
                //     ),
                //   ),

                const SizedBox(height: 20),

                /// TITLE
                Text(
                  trip['title'] ?? "",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                /// DATE + TIME
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('dd MMM yyyy')
                          .format(tripDateTime),
                    ),
                    const SizedBox(width: 20),
                    const Icon(Icons.access_time,
                        size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('hh:mm a')
                          .format(tripDateTime),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// HOST SECTION
                FutureBuilder<Map<String, dynamic>?>(
                  future: _getUserData(creatorId),
                  builder: (context, userSnap) {

                    if (!userSnap.hasData) return const SizedBox();

                    final host = userSnap.data!;
                    final photo = host['photoBase64'];

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _cardDecoration(),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                const Color(0xFF5955A0),
                            backgroundImage:
                                photo != null && photo != ""
                                    ? MemoryImage(
                                        base64Decode(photo))
                                    : null,
                            child: photo == null || photo == ""
                                ? const Icon(Icons.person,
                                    color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                host['name'] ?? "Host",
                                style: GoogleFonts.poppins(
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Trip Organizer",
                                style: GoogleFonts.inter(
                                    color: Colors.grey),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

               
                /// MEMBER LIST
/// MEMBER LIST
Container(
  padding: const EdgeInsets.all(16),
  decoration: _cardDecoration(),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Members",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
            ),
          ),

          /// INVITE BUTTON
          TextButton.icon(
            onPressed: () => _inviteFriends(trip),
            icon: const Icon(
              Icons.share,
              size: 18,
              color: Color(0xFF5955A0),
            ),
            label: Text(
              "Invite",
              style: GoogleFonts.poppins(
                color: const Color(0xFF5955A0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      /// NO ONE JOINED
      if (members.length <= 1)
        Center(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                const Icon(Icons.group_outlined,
                    size: 40,
                    color: Colors.grey),
                const SizedBox(height: 10),
                Text(
                  "No one joined yet",
                  style: GoogleFonts.inter(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),

                /// SECONDARY INVITE BUTTON
               
              ],
            ),
          ),
        )
      else
        ...members
            .where((uid) => uid != creatorId)
            .map((uid) {
          return FutureBuilder<
              Map<String, dynamic>?>(
            future: _getUserData(uid),
            builder: (context, snap) {

              if (!snap.hasData) {
                return const SizedBox();
              }

              final member = snap.data!;
              final photo =
                  member['photoBase64'];

              return Padding(
                padding:
                    const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor:
                          const Color(0xFF5955A0),
                      backgroundImage:
                          photo != null &&
                                  photo != ""
                              ? MemoryImage(
                                  base64Decode(
                                      photo))
                              : null,
                      child: photo == null ||
                              photo == ""
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Text(member['name'] ?? "User"),
                  ],
                ),
              );
            },
          );
        }).toList(),
    ],
  ),
),
                const SizedBox(height: 20),

                /// COST CARD
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: _cardDecoration(),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${members.length}/$maxMembers members",
                        style: GoogleFonts.poppins(
                         
                          
                        ),
                      ),
                      Text(
                        "₹${costPerPerson.toStringAsFixed(0)} / person",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF5955A0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// JOIN BUTTON
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isCompleted || joined || full
                          ? Colors.grey.shade400
                          : const Color(0xFF5955A0),
                ),
                onPressed: isCompleted
                    ? null
                    : () async {
                        final tripRef =
                            FirebaseFirestore.instance
                                .collection('trips')
                                .doc(widget.tripId);

                        if (joined) {
                          await tripRef.update({
                            'members':
                                FieldValue.arrayRemove(
                                    [user!.uid]),
                          });
                        } else {
                          await tripRef.update({
                            'members':
                                FieldValue.arrayUnion(
                                    [user!.uid]),
                          });
                        }
                      },
                child: Text(
                  isCompleted
                      ? "Trip Completed"
                      : joined
                          ? "Leave Trip"
                          : full
                              ? "Trip Full"
                              : "Join Trip",
                             style: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: Colors.white,
      ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 6),
        )
      ],
    );
  }
}