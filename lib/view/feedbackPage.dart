import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:car_fixer/all.dart';

class FeedbackPage extends StatefulWidget {
  final Appointment appointment;

  const FeedbackPage({
    Key? key,
    required this.appointment,
  }) : super(key: key);

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int _rating = 5;
  final TextEditingController _commentController = TextEditingController();

  Future<void> _saveFeedback() async {
    try {
      final feedback = FeedbackModel(
        feedbackId: "feedbacks",
        appointmentId: widget.appointment.appointmentId,
        workshopId: widget.appointment.workshopId,
        rating: _rating,
        comments: _commentController.text.trim(),
        createdAt: DateTime.now(),
      );

      final docRef = await FirebaseFirestore.instance
          .collection("feedbacks")
          .add(feedback.toMap());

      await docRef.update({'feedbackId': docRef.id});

      // ✅ STEP 1: Get all feedbacks for this workshop
      final feedbacksSnapshot = await FirebaseFirestore.instance
          .collection("feedbacks")
          .where('workshopId', isEqualTo: widget.appointment.workshopId)
          .get();

      final allRatings = feedbacksSnapshot.docs
          .map((doc) => doc['rating'] as int)
          .toList();

      if (allRatings.isNotEmpty) {
        // ✅ STEP 2: Compute new average
        final average = allRatings.reduce((a, b) => a + b) / allRatings.length;

        // ✅ STEP 3: Update workshop rating
        await FirebaseFirestore.instance
            .collection("workshop")
            .doc(widget.appointment.workshopId)
            .update({'rating': average});
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Feedback saved!')),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to save feedback: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Give Feedback', style: AppTextStyles.subheading),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Feedback Form', style: AppTextStyles.subheading),
              const SizedBox(height: 4),
              const Text(
                'Give feedback so we can improve our service!',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 20),

              const Text('Appointment ID', style: AppTextStyles.body),
              const SizedBox(height: 4),
              TextField(
                controller: TextEditingController(
                  text: widget.appointment.appointmentId,
                ),
                enabled: false,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                    const BorderSide(color: AppColors.textSecondary),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Text('Workshop', style: AppTextStyles.body),
              const SizedBox(height: 4),

              /// 🔽 Load workshop info from Firestore
              FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('workshop')
                    .doc(widget.appointment.workshopId)
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text("Loading...", style: AppTextStyles.body);
                  }

                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Text(
                      "⚠️ Workshop not found",
                      style: AppTextStyles.body,
                    );
                  }

                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  final name = data['workshopName'] ?? 'Unnamed Workshop';
                  final address = data['location'] ?? 'No address provided';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTextStyles.subheading),
                      const SizedBox(height: 2),
                      Text(
                        address,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),
              const Text('Rating', style: AppTextStyles.body),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  return IconButton(
                    icon: Icon(
                      starIndex <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () {
                      setState(() {
                        _rating = starIndex;
                      });
                    },
                  );
                }),
              ),

              const SizedBox(height: 16),
              const Text('Comment', style: AppTextStyles.body),
              const SizedBox(height: 4),
              TextField(
                controller: _commentController,
                maxLines: 3,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'Leave a comment...',
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
