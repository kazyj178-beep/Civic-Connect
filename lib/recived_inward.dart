import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FeedbackDisplayPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback & Location"),
        centerTitle: true,
        backgroundColor: Colors.cyanAccent.shade700,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('uploads').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No feedback or images available.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final uploadData = snapshot.data!.docs;

          return ListView.builder(
            itemCount: uploadData.length,
            itemBuilder: (context, index) {
              final data = uploadData[index].data() as Map<String, dynamic>;

              // Fetching values from Firestore
              String imageUrl = data['imageUrl'];
              double latitude = data['latitude'] ?? 0.0;
              double longitude = data['longitude'] ?? 0.0;

              // Check if 'feedback' exists and is a non-null string
              String feedback = data['feedback'] ?? "No feedback provided"; // Default to "No feedback provided" if null

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display Feedback Image from Cloudinary
                      Image.network(
                        imageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      SizedBox(height: 10),

                      // Display Feedback
                      Text(
                        'Feedback: $feedback', // This will never be null
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 10),

                      // Display Location Coordinates
                      Text(
                        'Location: Latitude: $latitude, Longitude: $longitude',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
