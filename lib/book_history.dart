import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please login")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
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
          "My Bookings",
          style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rides')
            .where('joinedUsers', arrayContains: user.uid)
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rides = snapshot.data?.docs ?? [];

          if (rides.isEmpty) {
            return _emptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rides.length,
            itemBuilder: (context, index) {

              final doc = rides[index];
              final ride = doc.data() as Map<String, dynamic>;

              final rideId = doc.id;
              final cost = (ride['costPerPerson'] ?? 0).toDouble();
              final seats = ride['seats'] ?? 0;

              final isCompleted = seats == 0;

              String formattedDate = "";
              if (ride['date'] is Timestamp) {
                formattedDate = DateFormat('EEE, dd MMM yyyy')
                    .format((ride['date'] as Timestamp).toDate());
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// ROUTE TIMELINE
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            _circle(),
                            _line(),
                            _circle(),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ride['source'] ?? '',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                ride['destination'] ?? '',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// STATUS BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? Colors.green.withOpacity(0.1)
                                : Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isCompleted ? "Completed" : "Active",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isCompleted
                                  ? Colors.green
                                  : Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// DATE + PRICE ROW
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (formattedDate.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                formattedDate,
                                style: GoogleFonts.inter(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        Text(
                          "₹${cost.toStringAsFixed(0)}",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF5955A0),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    /// ACTION BUTTONS
                    Row(
                      children: [

                        if (!isCompleted)
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(255, 202, 73, 63),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('rides')
                                    .doc(rideId)
                                    .update({
                                  'seats': seats + 1,
                                  'joinedUsers':
                                      FieldValue.arrayRemove([user.uid]),
                                });

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text("Booking cancelled")),
                                );
                              },
                              child: const Text("Cancel",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontSize: 16
                                  )),
                            ),
                          ),

                        if (isCompleted)
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () =>
                                  _showRatingDialog(context, rideId),
                              child: const Text("Rate Ride"),
                            ),
                          ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// EMPTY STATE UI
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.directions_car_outlined,
              size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            "No bookings yet",
            style: GoogleFonts.poppins(
                fontSize: 18,
                color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _circle() => Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Color(0xFF5955A0),
          shape: BoxShape.circle,
        ),
      );

  Widget _line() => Container(
        width: 2,
        height: 35,
        color: Colors.grey.shade300,
      );

  void _showRatingDialog(BuildContext context, String rideId) {
    int rating = 5;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Rate Ride"),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() => rating = index + 1);
                  },
                  icon: Icon(
                    Icons.star,
                    color: index < rating
                        ? Colors.orange
                        : Colors.grey,
                  ),
                );
              }),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final doc = FirebaseFirestore.instance
                  .collection('rides')
                  .doc(rideId);

              final snap = await doc.get();
              final data = snap.data() ?? {};

              final oldAvg =
                  (data['averageRating'] ?? 0).toDouble();
              final count = data['ratingCount'] ?? 0;

              final newCount = count + 1;
              final newAvg =
                  ((oldAvg * count) + rating) / newCount;

              await doc.update({
                'averageRating': newAvg,
                'ratingCount': newCount,
              });

              Navigator.pop(context);
            },
            child: const Text("Submit"),
          )
        ],
      ),
    );
  }
}