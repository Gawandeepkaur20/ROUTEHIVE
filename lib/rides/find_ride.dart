import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'create_ride.dart';
import 'ride_detail_screen.dart';
import 'package:flutter/services.dart';


class FindRideScreen extends StatefulWidget {
  final String? from;
  final String? to;

  const FindRideScreen({super.key, this.from, this.to});

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen>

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
    String _toTitleCase(String text) {
  if (text.isEmpty) return text;
  return text
      .split(' ')
      .map((word) =>
          word[0].toUpperCase() + word.substring(1))
      .join(' ');
}
  
 

  @override
  Widget build(BuildContext context) {
    Query query =
        FirebaseFirestore.instance.collection('rides');

    // ✅ Safe Filtering
   if (widget.from != null && widget.from!.isNotEmpty) {
      query = query.where(
        'source',
        isEqualTo: widget.from!.toLowerCase(),
      );
    }

   if (widget.to != null && widget.to!.isNotEmpty) {
      query = query.where(
        'destination',
        isEqualTo: widget.to!.toLowerCase(),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
appBar: AppBar(
  elevation: 0,
  toolbarHeight: 70, // 👈 custom height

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

  systemOverlayStyle: SystemUiOverlayStyle.light, 
  // 👆 Makes status bar icons white

  leading: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => Navigator.pop(context),
  ),
iconTheme: const IconThemeData(color: Colors.white),
  title: Text(
    "Available Rides",
    style: GoogleFonts.poppins(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontSize: 20,
    ),
  ),
),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor:
            const Color.fromARGB(255, 89, 85, 160),
        icon: const Icon(Icons.add,
        color: Colors.white,),
        label: Text(
          "Create Ride",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateRideScreen(),
            ),
          );
        },
      ),

      body: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: query.snapshots(),
                builder: (context, snapshot) {

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        snapshot.error.toString(),
                        style: GoogleFonts.poppins(
                          color: Colors.red,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final docs =
                      snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        "No rides found",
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
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
  final rideDoc = docs[index];
  final ride =
      rideDoc.data() as Map<String, dynamic>;

  return InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RideDetailScreen(  rideId: rideDoc.id,
               
              ),
        ),
      );
    },
    child: _rideCard(
      context,
      rideDoc.id,
      ride,
    ),
  );
},
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  // ================= CARD =================

  Widget _rideCard(
    BuildContext context,
    String rideId,
    Map<String, dynamic> ride,
  ) {
    final user =
        FirebaseAuth.instance.currentUser;

    final joinedUsers =
        List<String>.from(
            ride['joinedUsers'] ?? []);

    final alreadyJoined =
        joinedUsers.contains(user?.uid);

    final seats = ride['seats'] ?? 0;
    final cost =
        (ride['costPerPerson'] ?? 0)
            .toDouble();
            final source = ride['source'] ?? "";
final destination = ride['destination'] ?? "";
            // ================= RIDE STATUS LOGIC =================

// ================= RIDE STATUS LOGIC =================

final now = DateTime.now();

DateTime rideDateTime;

if (ride['rideDateTime'] != null &&
    ride['rideDateTime'] is Timestamp) {

  rideDateTime =
      (ride['rideDateTime'] as Timestamp).toDate();
} else {
  // fallback for old rides
  rideDateTime = now;
}

bool isCompleted = rideDateTime.isBefore(now);

// =====================================================

    // ✅ Date Formatting
    String formattedDate = "";

if (ride['rideDateTime'] != null &&
    ride['rideDateTime'] is Timestamp) {

  DateTime dt =
      (ride['rideDateTime'] as Timestamp).toDate();

  formattedDate =
      DateFormat('dd MMM yyyy  hh:mm a')
          .format(dt);
}
    return Container(
      margin:
          const EdgeInsets.only(bottom: 18),
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 14,
            offset: Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

         IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [

      /// LEFT ROUTE INDICATOR
      SizedBox(
        width: 24,
        child: Column(
          children: [

            const Icon(
              Icons.my_location,
              size: 16,
              color: Colors.green,
            ),

            /// EXPANDING LINE + CAR
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [

                  /// DASHED LINE
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: RouteLinePainter(
                            progress: _controller.value,
                          ),
                        );
                      },
                    ),
                  ),

                  /// MOVING CAR
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Align(
                        alignment: Alignment(
                          0,
                          (_controller.value * 2) - 1,
                        ),
                        child: const Icon(
                          Icons.directions_car,
                          size: 14,
                          color: Color.fromARGB(
                              255, 89, 85, 160),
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
              color: Colors.red,
            ),
          ],
        ),
      ),

      const SizedBox(width: 12),

      /// RIGHT TEXT COLUMN
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_toTitleCase(source),
              
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              _toTitleCase(destination),
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
),
          const SizedBox(height: 8),

          // Date + Time
          if (formattedDate.isNotEmpty ||
              ride['time'] != null && ride['time'] != "")
           Row(
  children: [
    const Icon(Icons.calendar_today,
        size: 14,
        color: Colors.grey),
    const SizedBox(width: 6),
    Text(
      DateFormat('dd MMM yyyy').format(rideDateTime),
      style: GoogleFonts.inter(),
    ),
    const SizedBox(width: 15),
    const Icon(Icons.access_time,
        size: 14,
        color: Colors.grey),
    const SizedBox(width: 6),
    Text(
      DateFormat('hh:mm a').format(rideDateTime),
      style: GoogleFonts.inter(),
    ),
  ],
),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [
              Text(
                "$seats seats",
                style: GoogleFonts.inter(),
              ),
              Text(
                "₹${cost.toStringAsFixed(0)} / person",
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

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 44,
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
    alreadyJoined ||
            seats == 0 ||
            isCompleted
        ? null
        : () => _joinRide(
              context,
              rideId,
              seats,
            ),
          
              child: Text(
                isCompleted
    ? "Ride Departed"
    : alreadyJoined
        ? "Already Joined"
        : seats == 0
            ? "Ride Full"
            : "Join Ride",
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
    );
  }

  Future<void> _joinRide(
    BuildContext context,
    String rideId,
    int seats,
  ) async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('rides')
        .doc(rideId)
        .update({
      'seats': seats - 1,
      'joinedUsers':
          FieldValue.arrayUnion(
              [user.uid]),
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
            Text("Ride joined successfully 🎉"),
      ),
    );
  }
}
class RouteLinePainter extends CustomPainter {
  final double progress;

  RouteLinePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const dashHeight = 5.0;
    const dashSpace = 4.0;

    double startY = progress * (dashHeight + dashSpace);

    final paint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 2;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}