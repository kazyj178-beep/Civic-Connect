import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:civic_connect_2/recived_inward.dart';

import 'inward_submit.dart'; // Import the FeedbackPage

class Base5 extends StatefulWidget {
  Base5({super.key});

  final namecontroller = TextEditingController();
  final passwordcontroller = TextEditingController();
  final phonenocontroller = TextEditingController();

  @override
  State<Base5> createState() => _Base5State();
}

class _Base5State extends State<Base5> {
  String phoneNumber = '';

  // Save user data to Firestore
  Future<void> saveUserData() async {
    try {
      // Generate a unique ID for the inward entry
      String inwardId = DateTime.now().millisecondsSinceEpoch.toString();

      // Reference the "inward" collection in Firestore
      CollectionReference inward = FirebaseFirestore.instance.collection('inward');

      // Save the data
      await inward.doc(inwardId).set({
        'Name': widget.namecontroller.text,
        'Pass': widget.passwordcontroller.text, // Consider hashing the password
        'Phone no': widget.phonenocontroller.text,
        'created_at': Timestamp.now(),
      });

      print("Inward data saved to Firestore!");
      // Show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Inward data saved successfully!")),
      );

      // Navigate to the FeedbackPage after successful submission
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Base6(), // Redirect to the FeedbackPage
        ),
      );
    } catch (e) {
      print("Error saving inward data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save inward data.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Inward Signup"),
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: Colors.cyanAccent.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Name Field
              TextField(
                controller: widget.namecontroller,
                decoration: InputDecoration(
                  labelText: 'Your Name',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.person, color: Colors.black),
                ),
              ),
              SizedBox(height: 15),

              // Phone Number Field
              TextField(
                controller: widget.phonenocontroller,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.phone, color: Colors.black),
                ),
                onChanged: (value) {
                  setState(() {
                    phoneNumber = value;
                  });
                },
              ),
              SizedBox(height: 15),

              // Password Field
              TextField(
                controller: widget.passwordcontroller,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.lock, color: Colors.black),
                ),
              ),
              SizedBox(height: 15),

              // Display Entered Phone Number
              Text(
                'Entered Phone Number: $phoneNumber',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: 30),

              // Submit Button
              ElevatedButton(
                onPressed: saveUserData,
                child: Text("Submit"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
              ),

              // Already Signed Up Section
              SizedBox(height: 20),
              Text(
                'Already Signed Up?',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              SizedBox(height: 5),

              // Login Button
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Base6(), // Replace Base2 with your Login screen widget
                    ),
                  );
                },
                child: const Text(
                  "Login",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
