import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:civic_connect_2/home.dart';
import 'package:civic_connect_2/user_view.dart';

class Base2 extends StatefulWidget {
  Base2({super.key});

  final namecontroller = TextEditingController();
  final passwordcontroller = TextEditingController();
  final phonenocontroller = TextEditingController();

  @override
  State<Base2> createState() => _Base2State();
}

class _Base2State extends State<Base2> {
  String phoneNumber = '';
  String name = '';
  String password = '';

  // Save user data to Firestore
  Future<void> saveUserData() async {
    try {
      // Generate a unique ID for the user (you can also use auto-generated document IDs)
      String userId =
      DateTime.now().millisecondsSinceEpoch.toString(); // Unique ID based on timestamp

      CollectionReference users = FirebaseFirestore.instance.collection('users');
      await users.doc(userId).set({
        'Name': widget.namecontroller.text,
        'Pass': widget.passwordcontroller.text, // Consider hashing the password
        'Phone no': widget.phonenocontroller.text,
        'created_at': Timestamp.now(),
      });
      print("User data saved to Firestore!");
    } catch (e) {
      print("Error saving user data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("User Signup"),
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
                onPressed: () async {
                  await saveUserData();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Base4(),
                    ),
                  );
                },
                child: Text("Submit"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blueAccent, // Corrected to backgroundColor
                  foregroundColor: Colors.white, // Replaced onPrimary with foregroundColor
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
              SizedBox(height: 20),

              // Already Signed Up Section
              Text(
                'Already Signed Up?',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              SizedBox(height: 5),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Base3(),
                    ),
                  );
                },
                child: Text("Login"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.grey, // Corrected to backgroundColor
                  foregroundColor: Colors.white, // Replaced onPrimary with foregroundColor
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
