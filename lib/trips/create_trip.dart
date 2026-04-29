import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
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
  final _titleController = TextEditingController();
  final _sourceController = TextEditingController();
  final _destinationController = TextEditingController();
  final _costController = TextEditingController();
  final _membersController = TextEditingController();
List<dynamic> sourceResults = [];
List<dynamic> destinationResults = [];

double? sourceLat;
double? sourceLng;
double? destLat;
double? destLng;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  DateTime? finalDateTime;

  File? selectedImage;

  bool loading = false;
  double costPerPerson = 0;

  // ================= LIVE COST =================
  void _calculateCost() {
    final cost = double.tryParse(_costController.text) ?? 0;
    final members = int.tryParse(_membersController.text) ?? 1;

    if (members > 0) {
      setState(() {
        costPerPerson = cost / members;
      });
    }
  }

  // ================= DATE PICKER =================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // ❌ no past dates
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTime = null;
        finalDateTime = null;
      });
    }
  }

  // ================= TIME PICKER =================
  Future<void> _pickTime() async {
    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date first")),
      );
      return;
    }

    final picked =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (picked != null) {
      final now = DateTime.now();

      final chosenDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        picked.hour,
        picked.minute,
      );

      if (chosenDateTime.isBefore(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cannot select past time")),
        );
        return;
      }

      setState(() {
        selectedTime = picked;
        finalDateTime = chosenDateTime;
      });
    }
  }

  // // ================= IMAGE PICK =================
  // Future<void> _pickImage() async {
  //   final picker = ImagePicker();
  //   final picked =
  //       await picker.pickImage(source: ImageSource.gallery);

  //   if (picked != null) {
  //     setState(() {
  //       selectedImage = File(picked.path);
  //     });
  //   }
  // }

  // ================= CREATE TRIP =================
  Future<void> createTrip() async {
    if (_titleController.text.isEmpty ||
        _sourceController.text.isEmpty ||
        _destinationController.text.isEmpty ||
        _costController.text.isEmpty ||
        _membersController.text.isEmpty ||
        finalDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('trips').add({
        'title': _titleController.text.trim(),
        'source': _sourceController.text.trim(),
        'destination': _destinationController.text.trim(),
        'totalCost': double.parse(_costController.text),
        'maxMembers': int.parse(_membersController.text),
        'members': [user!.uid],
        'createdBy': user.uid,
        'createdAt': Timestamp.now(),
        'tripDateTime': Timestamp.fromDate(finalDateTime!),
        // 'imagePath': selectedImage?.path ?? "",
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Trip created successfully 🧳")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          "Create Trip",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [

              // IMAGE
              // GestureDetector(
              //   onTap: _pickImage,
              //   child: Container(
              //     height: 180,
              //     width: double.infinity,
              //     decoration: BoxDecoration(
              //       color: const Color(0xFFF4F5FA),
              //       borderRadius: BorderRadius.circular(18),
              //     ),
              //     child: selectedImage == null
              //         ? const Icon(Icons.add_a_photo, size: 40)
              //         : ClipRRect(
              //             borderRadius: BorderRadius.circular(18),
              //             child: Image.file(selectedImage!,
              //                 fit: BoxFit.cover),
              //           ),
              //   ),
              // ),

              const SizedBox(height: 20),

              _input(_titleController, "Trip Title", Icons.trip_origin),
             Column(
  children: [
    TextField(
      controller: _sourceController,
      decoration: InputDecoration(
        labelText: "Source",
        prefixIcon: const Icon(
          Icons.my_location,
          color: Color(0xFF5955A0),
        ),
        filled: true,
        fillColor: const Color(0xFFF4F5FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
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
        margin: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
            )
          ],
        ),
        child: ListView.builder(
          itemCount: sourceResults.length,
          itemBuilder: (context, index) {
            final place = sourceResults[index];
            return ListTile(
              title: Text(place["display_name"]),
              onTap: () {
                _sourceController.text =
                    place["display_name"];
                sourceLat =
                    double.parse(place["lat"]);
                sourceLng =
                    double.parse(place["lon"]);
                setState(() {
                  sourceResults = [];
                });
              },
            );
          },
        ),
      ),
  ],
),
 const SizedBox(height: 15),
              Column(
  children: [
    TextField(
      controller: _destinationController,
      decoration: InputDecoration(
        labelText: "Destination",
        prefixIcon: const Icon(
          Icons.place,
          color: Color(0xFF5955A0),
        ),
        filled: true,
        fillColor: const Color(0xFFF4F5FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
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
        margin: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
            )
          ],
        ),
        child: ListView.builder(
          itemCount: destinationResults.length,
          itemBuilder: (context, index) {
            final place = destinationResults[index];
            return ListTile(
              title: Text(place["display_name"]),
              onTap: () {
                _destinationController.text =
                    place["display_name"];
                destLat =
                    double.parse(place["lat"]);
                destLng =
                    double.parse(place["lon"]);
                setState(() {
                  destinationResults = [];
                });
              },
            );
          },
        ),
      ),
  ],
),
const SizedBox(height: 15),
          
              _input(_costController, "Total Cost (₹)",
                  Icons.currency_rupee,
                  number: true,
                  onChanged: (_) => _calculateCost()),
              _input(_membersController, "Max Members", Icons.group,
                  number: true,
                  onChanged: (_) => _calculateCost()),

              if (costPerPerson > 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 89, 85, 160)
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "₹${costPerPerson.toStringAsFixed(0)} per person",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

Row(
  children: [
    Expanded(
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          style: _buttonStyle(),
          onPressed: _pickDate,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // const Icon(Icons.calendar_today, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  selectedDate == null
                      ? "Select Date"
                      : DateFormat('dd MMM yyyy')
                          .format(selectedDate!),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),

    const SizedBox(width: 12),

    Expanded(
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          style: _buttonStyle(),
          onPressed: _pickTime,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // const Icon(Icons.access_time, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  selectedTime == null
                      ? "Select Time"
                      : selectedTime!.format(context),
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ],
),

              const SizedBox(height: 20),

              loading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: _buttonStyle(),
                        onPressed: createTrip,
                        child: Text(
                          "Create Trip",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool number = false,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType:
            number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon,
              color: const Color.fromARGB(255, 89, 85, 160)),
          filled: true,
          fillColor: const Color(0xFFF4F5FA),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor:
          const Color.fromARGB(255, 89, 85, 160),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}