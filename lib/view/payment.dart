import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:car_fixer/all.dart';



void showPaymentSuccessDialog(
    BuildContext context, {
      required String successDate,
      required String successTime,
      required String successWorkshopName,
      required String successAddress,
      required VoidCallback onFeedbackTap,
    }) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.cardBackground,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/success.png', width: 250, height: 250),
            const SizedBox(height: 8),

            Text('Thank you!', style: AppTextStyles.subheading.copyWith(color: AppColors.primary)),
            const SizedBox(height: 8),

            Text(
              'Your payment is completed. Give feedback for your service now, or later.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Text('Date', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(successDate, style: AppTextStyles.subheading.copyWith(color: AppColors.primary)),
                  ],
                ),
                const SizedBox(width: 16),
                Container(height: 30, width: 1, color: AppColors.textSecondary.withOpacity(0.3)),
                const SizedBox(width: 16),
                Column(
                  children: [
                    Text('Time', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(successTime, style: AppTextStyles.subheading.copyWith(color: AppColors.primary)),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              successWorkshopName,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              successAddress,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                onFeedbackTap();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Give Feedback'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Later'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}










Future<void> makeStripePayment(
    BuildContext context, {
      required int amountInSen,
      required String description,
      required Appointment appointment,
    }) async {
  BuildContext? dialogContext; // For safely dismissing loading dialog

  try {
    // Step 1: Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        dialogContext = ctx;
        return const Center(child: CircularProgressIndicator());
      },
    );

    // Step 2: Get current user email from Firebase Auth
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'fadhilabmz-wm22@student.tarc.edu.my';

    // Step 3: Call your backend to create a Stripe PaymentIntent
    final response = await http.post(
      Uri.parse("https://stripe-backend-5aj7.onrender.com/create-payment-intent"),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'amount': amountInSen,
        'email': email,
        'description': description,
      }),
    );

    final jsonResponse = json.decode(response.body);
    final clientSecret = jsonResponse['clientSecret'];

    if (clientSecret == null) {
      throw Exception("Failed to get clientSecret from backend");
    }

    // Step 4: Initialize Stripe payment sheet
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'Car Fixer',
        style: ThemeMode.light,
      ),
    );

    // Step 5: Show payment sheet to user
    await Stripe.instance.presentPaymentSheet();

    // Step 6: Dismiss loading spinner
    if (dialogContext != null) Navigator.pop(dialogContext!);


    // Step 7: change appointment appointmentStatus to completed
    await AppointmentRepository.updateAppointmentStatus(
      appointment.appointmentId,
      'completed',
    );

// ✅ Step 8: Fetch workshop info from Firestore using appointment.workshopId
    final doc = await FirebaseFirestore.instance
        .collection('workshop')
        .doc(appointment.workshopId)
        .get();

    final workshopData = doc.data();
    final workshopName = workshopData?['workshopName'] ?? "Unnamed Workshop";
    final workshopAddress = workshopData?['location'] ?? "No address provided";

    // Format nicely
    final dateFormatted = DateFormat('dd MMM yyyy').format(appointment.scheduledDate);
    final timeFormatted = "${appointment.startTime} – ${appointment.endTime}";


// Step 9: Show success
    showPaymentSuccessDialog(
      context,
      successDate: dateFormatted,
      successTime: timeFormatted,
      successWorkshopName: workshopName,
      successAddress: workshopAddress,
      onFeedbackTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (ctx) => FeedbackPage(appointment: appointment),
          ),
        );
      },
    );





  } catch (e) {
    // Dismiss loading spinner if still shown
    if (dialogContext != null) Navigator.pop(dialogContext!);

    // Step 8: Show error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Payment Failed")),
    );

  }
}
