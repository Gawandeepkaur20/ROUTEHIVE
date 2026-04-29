import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../chat_screen.dart';
import '../book_history.dart';
import 'dart:convert';

class RideDetailScreen extends StatefulWidget {
  final String rideId;

  const RideDetailScreen({
    super.key,
    required this.rideId,
  });

  @override
  State<RideDetailScreen> createState() =>
      _RideDetailScreenState();
}

class _RideDetailScreenState
    extends State<RideDetailScreen> {

  int selectedSeats = 1;

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rides')
          .doc(widget.rideId)
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData ||
            snapshot.data!.data() == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final ride =
            snapshot.data!.data()
                as Map<String, dynamic>;
                // ================= RIDE STATUS CHECK =================

final now = DateTime.now();
DateTime rideDateTime = now;

if (ride['createdAt'] != null &&
    ride['createdAt'] is Timestamp) {

  final date =
      (ride['createdAt'] as Timestamp).toDate();

  final timeString =
      ride['time'] ?? "12:00 AM";

  DateTime parsedTime;

  try {
    parsedTime =
        DateFormat('h:mm a').parse(timeString);
  } catch (e) {
    parsedTime = date;
  }

  rideDateTime = DateTime(
    date.year,
    date.month,
    date.day,
    parsedTime.hour,
    parsedTime.minute,
  );
}

bool isCompleted = rideDateTime.isBefore(now);

        final cost =
            (ride['costPerPerson'] ?? 0)
                .toDouble();

        final seats =
            ride['seats'] ?? 0;

        // ✅ Prevent overflow if seats reduce
        if (selectedSeats > seats && seats > 0) {
          selectedSeats = seats;
        }

        final joinedUsers =
            List<String>.from(
                ride['joinedUsers'] ?? []);

        final user =
            FirebaseAuth.instance.currentUser;

        final userId = user?.uid;

        final alreadyJoined =
            joinedUsers.contains(userId);

        String formattedDate = "";
        if (ride['date'] is Timestamp) {
          formattedDate =
              DateFormat('EEEE, dd MMM yyyy')
                  .format(
            (ride['date']
                    as Timestamp)
                .toDate(),
          );
        }

        double rating =
            (ride['averageRating'] ?? 0)
                .toDouble();

        return Scaffold(
          backgroundColor:
              const Color(0xFFF5F6FA),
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
  title: Text(
    "Ride Details",
    style: GoogleFonts.poppins(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      fontSize: 20,
    ),
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.chat),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChatScreen(rideId: widget.rideId),
          ),
        );
      },
    ),
    IconButton(
      icon: const Icon(Icons.history),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const BookingHistoryScreen(),
          ),
        );
      },
    ),
  ],
),

          body: SafeArea(
            child:
                SingleChildScrollView(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  
                  const SizedBox(height: 10),

                  _mapPreview(ride),

                  const SizedBox(height: 8),

                  if (formattedDate.isNotEmpty)
                    Text(
                      formattedDate,
                      style:
                          GoogleFonts.inter(
                              color:
                                  Colors.grey),
                    ),

                  const SizedBox(height: 20),

                  _routeCard(ride),

                  const SizedBox(height: 20),

                  // Container(
                  //   padding:
                  //       const EdgeInsets.all(16),
                  //   decoration:
                  //       _cardDecoration(),
                  //   child: Row(
                  //     children: [
                  //       const CircleAvatar(
                  //         radius: 28,
                  //         backgroundColor:
                  //             Color(0xFF5955A0),
                  //         child: Icon(
                  //           Icons.person,
                  //           color:
                  //               Colors.white,
                  //         ),
                  //       ),
                  //       const SizedBox(
                  //           width: 14),
                  //       Column(
                  //         crossAxisAlignment:
                  //             CrossAxisAlignment
                  //                 .start,
                  //         children: [
                  //           Text(
                  //             ride['driverName'] ??
                  //                 "Driver",
                  //             style:
                  //                 GoogleFonts
                  //                     .poppins(
                  //               fontWeight:
                  //                   FontWeight
                  //                       .w600,
                  //               fontSize: 16,
                  //             ),
                  //           ),
                  //           const SizedBox(
                  //               height: 4),
                  //           Row(
                  //             children: [
                  //               const Icon(
                  //                   Icons.star,
                  //                   size: 16,
                  //                   color: Colors
                  //                       .orange),
                  //               const SizedBox(
                  //                   width: 4),
                  //               Text(
                  //                 rating
                  //                     .toStringAsFixed(
                  //                         1),
                  //                 style:
                  //                     GoogleFonts
                  //                         .inter(),
                  //               ),
                  //             ],
                  //           )
                  //         ],
                  //       )
                  //     ],
                  //   ),
                  // ),
if (ride['vehicleModel'] != null &&
    ride['vehicleModel'] != "")
 FutureBuilder<DocumentSnapshot>(
  future: FirebaseFirestore.instance
      .collection('users')
      .doc(ride['createdBy'])
      .get(),
  builder: (context, userSnap) {

    if (userSnap.connectionState == ConnectionState.waiting) {
      return const SizedBox();
    }

    if (!userSnap.hasData || !userSnap.data!.exists) {
      return const SizedBox();
    }

    final userData =
        userSnap.data!.data() as Map<String, dynamic>;

    final driverName =
        userData['name'] ?? "Driver";

    final photoBase64 =
        userData['photoBase64'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF5955A0),
                backgroundImage:
                    photoBase64 != null && photoBase64 != ""
                        ? MemoryImage(
                            base64Decode(photoBase64),
                          )
                        : null,
                child:
                    (photoBase64 == null || photoBase64 == "")
                        ? const Icon(Icons.person,
                            color: Colors.white)
                        : null,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      driverName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star,
                            size: 16,
                            color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.call,
                    color: Color(0xFF5955A0)),
                onPressed: () async {
                  final phone = ride['contact'];
                  if (phone != null &&
                      phone.isNotEmpty) {
                    await launchUrl(
                        Uri.parse("tel:$phone"));
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(Icons.directions_car,
                  color: Color(0xFF5955A0)),
              const SizedBox(width: 8),
              Text(
                ride['vehicleModel'] ?? "Not provided",
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.confirmation_number,
                  color: Color(0xFF5955A0)),
              const SizedBox(width: 8),
              Text(
                ride['vehicleNumber'] ?? "Not provided",
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.phone,
                  color: Color(0xFF5955A0)),
              const SizedBox(width: 8),
              Text(
                ride['contact'] ?? "Not provided",
              ),
            ],
          ),
        ],
      ),
    );
  },
),
                  const SizedBox(height: 20),

                  Container(
                    padding:
                        const EdgeInsets.all(18),
                    decoration:
                        _cardDecoration(),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                      children: [
                        Text(
                          "Price per person",
                          style:
                              GoogleFonts.inter(
                                  fontSize:
                                      15),
                        ),
                        Text(
                          "₹${cost.toStringAsFixed(0)}",
                          style:
                              GoogleFonts
                                  .poppins(
                            fontSize: 22,
                            fontWeight:
                                FontWeight
                                    .bold,
                            color: const Color(
                                0xFF5955A0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          bottomNavigationBar: Container(
            padding:
                const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8)
              ],
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [

                if (!alreadyJoined &&
                    seats > 0 && !isCompleted)
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [

                      _seatButton(
                        icon: Icons.remove,
                        onTap:
                            selectedSeats > 1
                                ? () => setState(() =>
                                    selectedSeats--)
                                : null,
                      ),

                      Padding(
                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 20),
                        child: Text(
                          "$selectedSeats seat(s)",
                          style:
                              GoogleFonts.poppins(
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),

                      _seatButton(
                        icon: Icons.add,
                        onTap:
                            selectedSeats < seats
                                ? () => setState(() =>
                                    selectedSeats++)
                                : null,
                      ),
                    ],
                  ),

                const SizedBox(height: 10),

                
                 
                  SizedBox(
  width: double.infinity,
  height: 55,
  child: ElevatedButton(
    style: ButtonStyle(
      backgroundColor:
          MaterialStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(MaterialState.disabled)) {
            return const Color.fromARGB(255, 206, 203, 203);
          }
          return const Color.fromARGB(255, 89, 85, 160);
        },
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    ),
    onPressed: seats == 0 || isCompleted
        ? null
        : () async {
            if (user == null) return;

            final rideRef = FirebaseFirestore.instance
                .collection('rides')
                .doc(widget.rideId);

            if (alreadyJoined) {
              await rideRef.update({
                'seats': seats + 1,
                'joinedUsers':
                    FieldValue.arrayRemove([user.uid]),
              });
            } else {
              await rideRef.update({
                'seats': seats - selectedSeats,
                'joinedUsers':
                    FieldValue.arrayUnion([user.uid]),
              });
            }
          },
    child: Text(
      isCompleted
          ? "Ride Departed"
          : seats == 0
              ? "Ride Full"
              : alreadyJoined
                  ? "Cancel Booking"
                  : "Book Ride",
      style: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: Colors.white,
      ),
    ),
  ),
),
                
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _routeCard(
      Map<String, dynamic> ride) {
    return Container(
      padding:
          const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Column(
            children: [
              const Icon(
              Icons.my_location,
              size: 16,
              color: Colors.green,
            ),
              _line(),
            const Icon(
              Icons.location_on,
              size: 16,
              color: Colors.red,
            ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  ride['source'] ?? '',
                  style:
                      GoogleFonts.poppins(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  ride['destination'] ??
                      '',
                  style:
                      GoogleFonts.poppins(
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapPreview(
      Map<String, dynamic> ride) {

    final sourceLat =
        (ride['sourceLat'] ?? 0)
            .toDouble();
    final sourceLng =
        (ride['sourceLng'] ?? 0)
            .toDouble();

    return SizedBox(
      height: 200,
      child: GoogleMap(
        initialCameraPosition:
            CameraPosition(
          target:
              LatLng(sourceLat, sourceLng),
          zoom: 12,
        ),
        markers: {
          Marker(
            markerId:
                const MarkerId(
                    "source"),
            position:
                LatLng(sourceLat, sourceLng),
          ),
        },
      ),
    );
  }
  

  Widget _seatButton(
      {required IconData icon,
      VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(
                  0xFF5955A0)
              .withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color:
                const Color(0xFF5955A0)),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color:
              Colors.black.withOpacity(
                  0.05),
          blurRadius: 12,
          offset:
              const Offset(0, 6),
        )
      ],
    );
  }

  Widget _circle() => Container(
        width: 10,
        height: 10,
        decoration:
            const BoxDecoration(
          color: Color(0xFF5955A0),
          shape: BoxShape.circle,
        ),
      );

  Widget _line() => Container(
        width: 2,
        height: 35,
        color: Colors.grey.shade300,
      );
}