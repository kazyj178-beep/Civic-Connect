import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert'; // Add this import for JSON decoding


class Base4 extends StatefulWidget {
  @override
  State<Base4> createState() => _Base4State();
}

class _Base4State extends State<Base4> {
  String? name;
  List<CameraDescription> cameras = [];
  CameraController? cameraController;
  final TextEditingController nameController = TextEditingController();
  final List<String> bannedWords = ['bitch', 'motherfucker', 'fuck', 'cunt', 'slut', 'shit'];
  Position? userPosition;


  final String cloudName = 'dew8cyfu9image';
  final String uploadUrl = 'https://api.cloudinary.com/v1_1/dew8cyfu9/image/upload';
  final String uploadPreset = 'image_upload'; // Set the upload preset

// Function to upload image to Cloudinary
  Future<String> uploadImageToCloudinary(String imagePath) async {
    try {
      // Prepare the request
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl)) // Only parse the string here
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imagePath));

      // Send the request
      var response = await request.send();

      // Get response
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var result = json.decode(responseData);
        return result['secure_url'];  // The image URL from Cloudinary
      } else {
        throw Exception('Failed to upload image to Cloudinary with status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error uploading image: $e");
      throw Exception('Failed to upload image: $e');
    }
  }

  // Initialize CameraController
  Future<void> _setUpCameraController() async {
    try {
      cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        cameraController = CameraController(cameras.first, ResolutionPreset.medium);
        await cameraController?.initialize();
        setState(() {});
      } else {
        print("No cameras available.");
      }
    } catch (e) {
      print("Error initializing camera: $e");
    }
  }

  // Fetch user name from Firestore
  Future<void> _fetchName() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        DocumentSnapshot userData = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userData.exists) {
          setState(() {
            name = userData['Name'] ?? ''; // Fallback to empty string if name is null
          });
        } else {
          setState(() {
            name = ''; // Fallback to empty string if no document is found
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching name: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please log in')),
      );
    }
  }

  // Fetch the current location
  Future<void> _getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location services are disabled. Please enable them.')),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permissions are denied.')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location permissions are permanently denied.')),
      );
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        userPosition = position;
      });
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  // Capture photo with location
  Future<void> _capturePhoto() async {
    if (cameraController != null && cameraController!.value.isInitialized) {
      try {
        // Get the user's location
        await _getUserLocation();

        // Capture photo
        final XFile file = await cameraController!.takePicture();
        print("Photo captured at path: ${file.path}");

        // Upload the captured photo to Cloudinary
        String imageUrl = await uploadImageToCloudinary(file.path);
        print("Photo uploaded successfully: $imageUrl");

        // Save image URL, location, and feedback to Firebase
        String feedback = nameController.text.trim(); // Get feedback from the TextField

        if (userPosition != null) {
          await FirebaseFirestore.instance.collection('uploads').add({
            'imageUrl': imageUrl,
            'latitude': userPosition!.latitude,
            'longitude': userPosition!.longitude,
            'feedback': feedback, // Save feedback
            'timestamp': FieldValue.serverTimestamp(),
          });
          print("Image, location data, and feedback saved to Firebase.");
        } else {
          print("Location data not available. Saving only image URL and feedback to Firebase.");
          await FirebaseFirestore.instance.collection('uploads').add({
            'imageUrl': imageUrl,
            'feedback': feedback, // Save feedback
            'timestamp': FieldValue.serverTimestamp(),
          });
        }

        // Notify user of success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Photo, feedback, and location uploaded successfully.")),
        );
      } catch (e) {
        print("Error capturing or uploading photo: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error capturing photo or uploading: $e")),
        );
      }
    } else {
      print("Camera not initialized or unavailable.");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Camera not initialized or unavailable.")),
      );
    }
  }


  @override
  void initState() {
    super.initState();
    _fetchName();
    _setUpCameraController();

    nameController.addListener(() {
      String text = nameController.text;
      for (String word in bannedWords) {
        if (text.toLowerCase().contains(word)) {
          text = text.replaceAll(RegExp(word, caseSensitive: false), '*');
        }
      }
      if (text != nameController.text) {
        nameController.value = nameController.value.copyWith(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });
  }

  @override
  void dispose() {
    cameraController?.dispose();
    nameController.dispose();
    super.dispose();
  }

  Widget _buildCameraUI() {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return SafeArea(
      child: Container(
        height: 250,  // Set a fixed height for the camera preview
        child: CameraPreview(cameraController!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CIVIC CONNECT", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.cyanAccent.shade700,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    if (name != null && name!.isNotEmpty)
                      Text(
                        "Welcome, $name",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(height: 20),

                    // Feedback TextField with Rounded corners and padding
                    TextField(
                      controller: nameController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Enter Your Feedback',
                        hintText: 'Type your feedback here...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Display Camera Preview
                    _buildCameraUI(),
                  ],
                ),

              ),
            ),
          ),

          // Capture Photo Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _capturePhoto,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,  // Correct parameter to set button color
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: Size(double.infinity, 50),
              ),
              child: const Text("Capture Photo", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}