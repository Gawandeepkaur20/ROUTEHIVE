import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:routehive/home/home_screen.dart';

class MyActivityScreen extends StatelessWidget {
  const MyActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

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
    onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const HomeScreen(),
            ),
          );
        },
  ),
iconTheme: const IconThemeData(color: Colors.white),
  title: Text(
    "My Activity",
    style: GoogleFonts.poppins(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontSize: 20,
    ),
    
  ),
  
),
      body: SafeArea(
        child: Column(
          children: [
           
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                      labelColor: Color.fromARGB(255, 89, 85, 160),
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: const Color.fromARGB(255, 89, 85, 160),
                      labelStyle: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: "My Rides"),
                        Tab(text: "My Trips"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _myRides(user.uid),
                          _myTrips(user.uid),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

 
  // ---------- MY RIDES ----------
  Widget _myRides(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rides')
          .where('createdBy', isEqualTo: uid)
          .snapshots(),
      builder: (_, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return _empty("No rides created yet");
        }

        return ListView(
          padding: const EdgeInsets.all(20),
          children: snapshot.data!.docs.map((doc) {
            return _simpleCard(
              title: doc['source'],
              subtitle: doc['destination'],
              icon: Icons.directions_car,
            );
          }).toList(),
        );
      },
    );
  }

  // ---------- MY TRIPS ----------
  Widget _myTrips(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('trips')
          .where('members', arrayContains: uid)
          .snapshots(),
      builder: (_, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return _empty("No trips joined yet");
        }

        return ListView(
          padding: const EdgeInsets.all(20),
          children: snapshot.data!.docs.map((doc) {
            return _simpleCard(
              title: doc['title'],
              subtitle:
                  "${doc['source']} → ${doc['destination']}",
              icon: Icons.travel_explore,
            );
          }).toList(),
        );
      },
    );
  }

  // ---------- CARD ----------
  Widget _simpleCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                const Color.fromARGB(255, 89, 85, 160).withOpacity(0.1),
            child: Icon(icon, color: Color.fromARGB(255, 89, 85, 160)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style:
                        GoogleFonts.inter(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- EMPTY ----------
  Widget _empty(String text) {
    return Center(
      child: Text(
        text,
        style: GoogleFonts.inter(color: Colors.grey),
      ),
    );
  }
}
