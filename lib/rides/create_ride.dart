import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CreateRideScreen extends StatefulWidget {
  const CreateRideScreen({super.key});

  @override
  State<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends State<CreateRideScreen> {


Future<List<dynamic>> searchPlaces(String query) async {
  if (query.isEmpty) return [];

  final url = Uri.parse(
    "https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=5",
  );

  final response = await http.get(
    url,
    headers: {
      "User-Agent": "routehive_app"
    },
  );

  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    return [];
  }
}
  List<dynamic> sourceResults = [];
List<dynamic> destinationResults = [];
  final TextEditingController sourceController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController seatsController = TextEditingController();
  final TextEditingController fareController = TextEditingController();

  final TextEditingController vehicleModelController = TextEditingController();
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  double? sourceLat;
  double? sourceLng;
  double? destLat;
  double? destLng;

  bool publishAsDriver = false;
  bool loading = false;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  double costPerPerson = 0;


  void calculateCost() {
    final seats = int.tryParse(seatsController.text) ?? 1;
    final fare = double.tryParse(fareController.text) ?? 0;

    if (seats > 0) {
      setState(() {
        costPerPerson = fare / seats;
      });
    }
  }

Future<void> createRide() async {
  if (sourceController.text.isEmpty ||
      destinationController.text.isEmpty ||
      seatsController.text.isEmpty ||
      fareController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Fill all required fields")),
    );
    return;
  }

  if (selectedDate == null || selectedTime == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select date & time")),
    );
    return;
  }

  setState(() => loading = true);

  final user = FirebaseAuth.instance.currentUser;

  // ✅ Combine Date + Time properly
  final rideDateTime = DateTime(
    selectedDate!.year,
    selectedDate!.month,
    selectedDate!.day,
    selectedTime!.hour,
    selectedTime!.minute,
  );

  await FirebaseFirestore.instance.collection('rides').add({
   'source': sourceController.text.trim().toLowerCase(),
'destination': destinationController.text.trim().toLowerCase(),
    'seats': int.parse(seatsController.text),
    'totalFare': double.parse(fareController.text),
    'costPerPerson': costPerPerson,
    'type': publishAsDriver ? "driver" : "share",
    'vehicleModel':
        publishAsDriver ? vehicleModelController.text.trim() : null,
    'vehicleNumber':
        publishAsDriver ? vehicleNumberController.text.trim() : null,
    'contact':
        publishAsDriver ? contactController.text.trim() : null,

    // ✅ CORRECT STORAGE
    'rideDateTime': Timestamp.fromDate(rideDateTime),

    'createdBy': user?.uid,
    'joinedUsers': [],
  });

  setState(() => loading = false);
  Navigator.pop(context);
}

  @override
  Widget build(BuildContext context) {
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
    "Publish Rides",
    style: GoogleFonts.poppins(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      
    ),
  ),
),
      body: SafeArea(
        child: Column(
          children: [

            // ================= HEADER =================
          
            // ================= FORM =================
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [

                    // CARD
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 14,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [

                          // Toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Publish as Driver",
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600),
                              ),
                              Switch(
                                activeColor: const Color.fromARGB(255, 89, 85, 160),
                                value: publishAsDriver,
                                onChanged: (val) {
                                  setState(() {
                                    publishAsDriver = val;
                                  });
                                },
                              )
                            ],
                          ),

                          const SizedBox(height: 10),
Column(
  children: [
    TextField(
      controller: sourceController,
      decoration: InputDecoration(
        hintText: "Source",
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (value) async {
        final results = await searchPlaces(value);
        setState(() {
          sourceResults = results;
        });
      },
    ),

    if (sourceResults.isNotEmpty)
      Container(
        height: 150,
        child: ListView.builder(
          itemCount: sourceResults.length,
          itemBuilder: (context, index) {
            final place = sourceResults[index];
            return ListTile(
              title: Text(place["display_name"]),
              onTap: () {
                sourceController.text = place["display_name"];
                sourceLat = double.parse(place["lat"]);
                sourceLng = double.parse(place["lon"]);
                setState(() => sourceResults = []);
              },
            );
          },
        ),
      ),
  ],
),
                          const SizedBox(height: 14),
                          Column(
  children: [
    TextField(
      controller: destinationController,
      decoration: InputDecoration(
        hintText: "Destination",
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (value) async {
        final results = await searchPlaces(value);
        setState(() {
          destinationResults = results;
        });
      },
    ),

    if (destinationResults.isNotEmpty)
      Container(
        height: 150,
        child: ListView.builder(
          itemCount: destinationResults.length,
          itemBuilder: (context, index) {
            final place = destinationResults[index];
            return ListTile(
              title: Text(place["display_name"]),
              onTap: () {
                destinationController.text = place["display_name"];
                destLat = double.parse(place["lat"]);
                destLng = double.parse(place["lon"]);
                setState(() => destinationResults = []);
              },
            );
          },
        ),
      ),
  ],
),
                          const SizedBox(height: 14),
                          _input(seatsController, "Seats",
                              keyboard: TextInputType.number,
                              onChanged: (_) => calculateCost()),
                          const SizedBox(height: 14),
                          _input(fareController, "Total Fare (₹)",
                              keyboard: TextInputType.number,
                              onChanged: (_) => calculateCost()),

                          const SizedBox(height: 16),

                          // Cost Preview
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 89, 85, 160)
                                  .withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "₹${costPerPerson.toStringAsFixed(2)} per person",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: const Color.fromARGB(
                                        255, 89, 85, 160),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          if (publishAsDriver) ...[
                            _input(vehicleModelController, "Vehicle Model"),
                            const SizedBox(height: 14),
                            _input(vehicleNumberController, "Vehicle Number"),
                            const SizedBox(height: 14),
                            _input(contactController, "Contact Number",
                                keyboard: TextInputType.phone),
                            const SizedBox(height: 20),
                          ],

                          // Date & Time
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final picked =
                                        await showDatePicker(
                                      context: context,
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime(2100),
                                      initialDate: DateTime.now(),
                                    );
                                    if (picked != null) {
                                      setState(() =>
                                          selectedDate = picked);
                                    }
                                  },
                                  style: _buttonStyle(),
                                  child: Text(
                                    selectedDate == null
                                        ? "Select Date"
                                        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                                         style:
                                          GoogleFonts.poppins(
                                        
                                        fontWeight:
                                            FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final picked =
                                        await showTimePicker(
                                      context: context,
                                      initialTime:
                                          TimeOfDay.now(),
                                    );
                                    if (picked != null) {
                                      setState(() =>
                                          selectedTime = picked);
                                    }
                                  },
                                  style: _buttonStyle(),
                                  child: Text(
                                    selectedTime == null
                                        ? "Select Time"
                                        : selectedTime!
                                            .format(context),
                                            style:
                                          GoogleFonts.poppins(
                                        
                                        fontWeight:
                                            FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Publish Button
                          loading
                              ? const CircularProgressIndicator()
                              : SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color.fromARGB(
                                              255, 89, 85, 160),
                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(
                                                14),
                                      ),
                                    ),
                                    onPressed: createRide,
                                    child: Text(
                                      "Publish Ride",
                                      style:
                                          GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight:
                                            FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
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

  Widget _input(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text,
      Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor:
          const Color.fromARGB(255, 89, 85, 160),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}
