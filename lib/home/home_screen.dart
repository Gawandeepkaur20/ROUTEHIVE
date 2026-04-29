import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:routehive/auth/login_screen.dart';
import 'package:routehive/rides/find_ride.dart';
import 'package:routehive/trips/trip_list.dart';
import 'package:routehive/my_activity_screen.dart';
import 'package:routehive/widgets/footer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 89, 85, 160),
                Color.fromARGB(255, 46, 143, 145)
              ],
            ),
          ),
        ),
        elevation: 2,
        backgroundColor: Colors.white,
        title: Text(
          "RouteHive",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _profileMenu(user), // ✅ THIS IS IMPORTANT
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHero(user),
              SizedBox(height: 20),
              _quickSearch(context),
              const SizedBox(height: 14),
              _sectionTitle("Popular Routes"),
              SizedBox(
                height: 160,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _routeCard("Delhi ➜ Jaipur", "assets/images/delhi.jpg"),
                    _routeCard("Mumbai ➜ Pune", "assets/images/mumbai.jpeg"),
                    _routeCard("Chandigarh ➜ Delhi", "assets/images/city.jpg"),
                  ],
                ),
              ),

              const SizedBox(height: 15),
              // ================= HOW IT WORKS =================
              _sectionTitle(
                "How RouteHive Works",
              ),
              _howStep(Icons.add_circle, "Create or join ride"),
              _howStep(Icons.group, "Travel with people on same route"),
              _howStep(Icons.currency_rupee, "Split cost & save money"),

              const SizedBox(height: 30),

              // ================= ACTION CARDS =================
              _sectionTitle("Get Started"),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _actionCard(
                      "Ride Sharing",
                      Icons.directions_car,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FindRideScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    _actionCard(
                      "Trip Planning",
                      Icons.travel_explore,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TripListScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle("Featured Destinations"),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final crossAxisCount = width >= 1100
                        ? 4
                        : width >= 760
                            ? 3
                            : 2;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.45,
                      ),
                      itemBuilder: (context, index) {
                        const destinations = [
                          ("Shimla", "assets/images/shimla.jpg"),
                          ("Manali", "assets/images/manali.jpg"),
                          ("Jaipur", "assets/images/jaipur.jpg"),
                          ("Amritsar", "assets/images/amritsar.jpg"),
                        ];

                        final destination = destinations[index];
                        return _destinationCard(destination.$1, destination.$2);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle("Safety & Trust"),
              _howStep(Icons.verified_user, "Verified users"),
              _howStep(Icons.lock, "Secure authentication"),
              _howStep(Icons.shield, "Privacy protected"),

              const SizedBox(height: 20),
              _travelTip(),
              const SizedBox(height: 15),
              const AppFooter(), // ✅ Footer added
            ],
          ),
        ),
      ),
    );
  }

  // ================= HERO =================

  Widget _buildHero(User? user) {
    return Container(
      child: Column(children: [
        // ================= HERO =================
        Stack(
          children: [
            SizedBox(
              height: 260,
              width: double.infinity,
              child: Image.asset(
                "assets/images/road.jpg",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF5955A0),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
            Container(
              height: 260,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.black.withOpacity(0.2),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Travel smarter.\nTogether.",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Share rides • Save money • Travel safe",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _profileMenu(User? user) {
    if (user == null) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        child: Row(
          children: [
            Text(
              "Login",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.grey),
            ),
            const Icon(Icons.keyboard_arrow_down,
                color: Colors.white, size: 18),
          ],
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: Colors.grey),
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;

        final photoBase64 = userData['photoBase64'];
        final name = userData['name'] ?? user.displayName ?? "User";

        return PopupMenuButton<String>(
          offset: const Offset(0, 50),
          child: Row(
            children: [
              Text(
                name,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                backgroundImage: photoBase64 != null && photoBase64 != ""
                    ? MemoryImage(
                        base64Decode(photoBase64),
                      )
                    : null,
                child: (photoBase64 == null || photoBase64 == "")
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
            ],
          ),
          onSelected: (value) async {
            if (value == "activity") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MyActivityScreen(),
                ),
              );
            }

            if (value == "logout") {
              await FirebaseAuth.instance.signOut();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: "activity",
              child: Text("My Activity", style: GoogleFonts.inter()),
            ),
            PopupMenuItem(
              value: "logout",
              child: Text("Logout", style: GoogleFonts.inter()),
            ),
          ],
        );
      },
    );
  }

  // ================= QUICK SEARCH =================

  Widget _quickSearch(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16,
                offset: Offset(0, 8),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Quick Search",
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _inputField(
                    fromController,
                    "From",
                    Icons.my_location,
                  )),
                  const SizedBox(width: 10),
                  Expanded(
                      child:
                          _inputField(toController, "To", Icons.location_on)),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.search, color: Colors.white),
                  label: Text("Search Rides",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 89, 85, 160),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FindRideScreen(
                          from: fromController.text.trim().toLowerCase(),
                          to: toController.text.trim().toLowerCase(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ));
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _routeCard(String title, String image) => Container(
        width: 220,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: AssetImage(image),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.all(12),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

  Widget _destinationCard(String title, String image) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          image: DecorationImage(
            image: AssetImage(image),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.all(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );

  Widget _inputField(
      TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      style: GoogleFonts.inter(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(),
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _howStep(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: const Color.fromARGB(255, 89, 85, 160)),
            const SizedBox(width: 10),
            Text(text,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                )),
          ],
        ),
      );
}
// ================= ACTION CARDS =================

Widget _actionCard(String title, IconData icon, VoidCallback onTap) => Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 14,
              )
            ],
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 32, color: const Color.fromARGB(255, 89, 85, 160)),
              const SizedBox(height: 10),
              Text(title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );

// ================= SAFETY =================

Widget _safetyTrust() => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Safety & Trust",
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          _safetyTile(Icons.verified_user, "Verified users via Firebase"),
          _safetyTile(Icons.lock, "Secure authentication"),
          _safetyTile(Icons.shield, "Data privacy protected"),
        ],
      ),
    );

Widget _safetyTile(IconData icon, String text) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.green),
      title: Text(text, style: GoogleFonts.inter()),
    );

// ================= LOCATION =================

Widget _locationMock() => Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_searching,
              color: Color.fromARGB(255, 45, 94, 134)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Showing popular rides near you (mock location)",
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );

// ================= TRAVEL TIP =================

Widget _travelTip() => Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Travel Tip: Early morning rides are cheaper & less crowded ☀️",
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
