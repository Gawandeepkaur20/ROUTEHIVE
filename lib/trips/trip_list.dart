import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'create_trip.dart';
import 'trip_detail_screen.dart';
import 'package:intl/intl.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({super.key});

  @override
  State<TripListScreen> createState() =>
      _TripListScreenState();
}

class _TripListScreenState
    extends State<TripListScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF7F8FC),

      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 70,
        systemOverlayStyle:
            SystemUiOverlayStyle.light,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF5955A0),
                Color(0xFF22C1C3),
              ],
            ),
          ),
        ),
        leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => Navigator.pop(context),
  ),
        iconTheme:
            const IconThemeData(color: Colors.white),
        title: Text(
          "Planned Trips",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor:
            const Color(0xFF5955A0),
        icon:  Icon(Icons.add,
        
            color: Colors.white,
          ),
        label:  Text("Create Trip",
        style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const CreateTripScreen(),
            ),
          );
        },
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('trips')
            .orderBy('tripDateTime')
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
                child:
                    CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return  Center(
              child:
                  Text("No trips available",
                   style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(20),
            itemCount:
                snapshot.data!.docs.length,
            itemBuilder:
                (context, index) {
              final doc =
                  snapshot.data!.docs[index];

              final trip =
                  doc.data()
                      as Map<String, dynamic>;

              return _tripCard(
                context,
                tripId: doc.id,
                trip: trip,
              );
            },
          );
        },
      ),
    );
  }

  // ================= TRIP CARD =================

  Widget _tripCard(
    BuildContext context, {
    required String tripId,
    required Map<String, dynamic> trip,
  }) {

    final user =
        FirebaseAuth.instance.currentUser;

    final members =
        List<String>.from(
            trip['members'] ?? []);

    final maxMembers =
        trip['maxMembers'] ?? 1;

    final totalCost =
        (trip['totalCost'] ?? 0)
            .toDouble();

    final costPerPerson =
        totalCost / maxMembers;

    final tripDateTime =
        (trip['tripDateTime']
                as Timestamp)
            .toDate();

    final now = DateTime.now();
    final isCompleted =
        tripDateTime.isBefore(now);

    final joined =
        members.contains(user?.uid);

    final full =
        members.length >= maxMembers;

    final source =
        trip['source'] ?? "";
    final destination =
        trip['destination'] ?? "";

    return InkWell(
      borderRadius:
          BorderRadius.circular(22),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TripDetailScreen(
                    tripId: tripId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(
            bottom: 20),
        padding:
            const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(0.06),
              blurRadius: 16,
              offset:
                  const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            /// TITLE
            Text(
              trip['title'] ?? "",
              style:
                  GoogleFonts.poppins(
                fontSize: 18,
                fontWeight:
                    FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            /// DATE & TIME
            Row(
  children: [
    const Icon(Icons.calendar_today,
        size: 14,
        color: Colors.grey),
    const SizedBox(width: 6),
    Text(
      DateFormat('dd MMM yyyy').format(tripDateTime),
      style: GoogleFonts.inter(),
    ),
    const SizedBox(width: 15),
    const Icon(Icons.access_time,
        size: 14,
        color: Colors.grey),
    const SizedBox(width: 6),
    Text(
      DateFormat('hh:mm a').format(tripDateTime),
      style: GoogleFonts.inter(),
    ),
  ],
),

            const SizedBox(height: 10),

            /// ROUTE WITH ANIMATION
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .stretch,
                children: [

                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [

                        const Icon(
                          Icons.my_location,
                          size: 16,
                          color:
                              Colors.green,
                        ),

                        Expanded(
                          child: Stack(
                            alignment:
                                Alignment
                                    .topCenter,
                            children: [

                              Positioned
                                  .fill(
                                child:
                                    AnimatedBuilder(
                                  animation:
                                      _controller,
                                  builder:
                                      (context,
                                          child) {
                                    return CustomPaint(
                                      painter:
                                          RouteLinePainter(
                                        progress:
                                            _controller.value,
                                      ),
                                    );
                                  },
                                ),
                              ),

                              AnimatedBuilder(
                                animation:
                                    _controller,
                                builder:
                                    (context,
                                        child) {
                                  return Align(
                                    alignment:
                                        Alignment(
                                      0,
                                      (_controller
                                                  .value *
                                              2) -
                                          1,
                                    ),
                                    child:
                                        const Icon(
                                      Icons
                                          .directions_car,
                                      size:
                                          14,
                                      color: Color(
                                          0xFF5955A0),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color:
                              Colors.red,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(source,
                            style: GoogleFonts.poppins(
                              fontWeight:
                                  FontWeight.w500,
                            )),
                        const SizedBox(
                            height: 28),
                        Text(destination,
                            style: GoogleFonts.poppins(
                              fontWeight:
                                  FontWeight.w500,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// MEMBERS + PRICE
            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                Text(
                    "${members.length}/$maxMembers members",
                     style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),),
                Text(
                  "₹${costPerPerson.toStringAsFixed(0)} / person",
                  style: GoogleFonts.poppins(
                  fontWeight:
                      FontWeight.bold,
                  color:
                      const Color.fromARGB(
                          255,
                          89,
                          85,
                          160),
                ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// JOIN BUTTON
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                        style: ButtonStyle(
  backgroundColor: MaterialStateProperty.resolveWith<Color>(
    (states) {
      if (states.contains(MaterialState.disabled)) {
        if (isCompleted) {
          return const Color.fromARGB(255, 206, 203, 203);
        }
        return const Color.fromARGB(255, 206, 203, 203);// normal disabled
      }
      return const Color.fromARGB(255, 89, 85, 160); // normal active
    },
  ),
  shape: MaterialStateProperty.all(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
),
                onPressed:
                    isCompleted ||
                            joined ||
                            full
                        ? null
                        : () =>
                            _joinTrip(
                                context,
                                tripId),
                child: Text(
                  isCompleted
                      ? "Trip Completed"
                      : joined
                          ? "Already Joined"
                          : full
                              ? "Trip Full"
                              : "Join Trip",
                              style:
                    GoogleFonts.poppins(
                  fontWeight:
                      FontWeight.bold,
                  color: const Color.fromARGB(255, 243, 239, 239),
                ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _joinTrip(
      BuildContext context,
      String tripId) async {

    final user =
        FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('trips')
        .doc(tripId)
        .update({
      'members':
          FieldValue.arrayUnion(
              [user.uid]),
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
            Text("Joined successfully 🎉"),
      ),
    );
  }
}

class RouteLinePainter extends CustomPainter {
  final double progress;

  RouteLinePainter(
      {required this.progress});

  @override
  void paint(
      Canvas canvas,
      Size size) {

    const dashHeight = 5.0;
    const dashSpace = 4.0;

    double startY =
        progress *
            (dashHeight +
                dashSpace);

    final paint = Paint()
      ..color = Colors.grey
          .shade400
      ..strokeWidth = 2;

    while (startY <
        size.height) {
      canvas.drawLine(
        Offset(
            size.width / 2,
            startY),
        Offset(
            size.width / 2,
            startY +
                dashHeight),
        paint,
      );
      startY +=
          dashHeight +
              dashSpace;
    }
  }

  @override
  bool shouldRepaint(
          covariant CustomPainter
              oldDelegate) =>
      true;
}