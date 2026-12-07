import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/links.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_snackbar.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/preply_logo.dart';
import '../entry_screen.dart';
import 'login_page.dart';
import '../profile/services/push_notification_service.dart';

class OtpVerificationPage extends StatefulWidget {
  final String email;
  final String? token;

  const OtpVerificationPage({
    super.key,
    required this.email,
    this.token,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController otpController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final otpText = otpController.text.trim();
    if (otpText.isEmpty || otpText.length < 4) {
      showAppSnackBar(context, 'Please enter the complete OTP code');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final reqBody = {
        "email": widget.email,
        "otp": otpText,
      };

      final response = await http.post(
        Uri.parse(verifyOtpUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(reqBody),
      );

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response.statusCode == 200 && jsonResponse['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        final String userToken =
            jsonResponse['userToken'] ?? widget.token ?? '';
        if (userToken.isNotEmpty) {
          await prefs.setString('token', userToken);
          PushNotificationService.initialize(
            jwtToken: userToken,
            backendUrl: appBaseUrl,
          ).catchError((e) {
            debugPrint('Push notification init error: $e');
          });
        }
        if (!mounted) return;

        showAppSnackBar(context, 'Account verified successfully! 🎉');

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => EntryScreen(token: userToken)),
          (route) => false,
        );
      } else {
        final message = jsonResponse['message'] ?? 'Invalid OTP code';
        showAppSnackBar(context, message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showAppSnackBar(context, 'Unable to connect to the server');
    }
  }

  Future<void> _resendOtp() async {
    if (_isResending) return;
    setState(() => _isResending = true);

    try {
      final reqBody = {"email": widget.email};

      final response = await http.post(
        Uri.parse(resendOtpUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(reqBody),
      );

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (!mounted) return;
      setState(() => _isResending = false);

      if (response.statusCode == 200 && jsonResponse['status'] == true) {
        showAppSnackBar(context, 'New OTP sent to ${widget.email}');
      } else {
        final message = jsonResponse['message'] ?? 'Failed to resend OTP';
        showAppSnackBar(context, message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isResending = false);
      showAppSnackBar(context, 'Unable to connect to the server');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final accentColor =
        isDark ? AppColors.gold : Theme.of(context).colorScheme.primary;

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PreplyLogo(),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withOpacity(0.12),
              border: Border.all(
                color: accentColor.withOpacity(0.30),
              ),
            ),
            child: Icon(
              Icons.mark_email_unread_rounded,
              size: 28,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Verify Your Email ✉️',
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We have sent a verification code to:',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 14.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.cardBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.email_outlined,
                  size: 16,
                  color: accentColor,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.email,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDark ? AppColors.goldSoft : accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          AppTextField(
            controller: otpController,
            label: 'Verification Code',
            hint: 'Enter OTP code',
            icon: Icons.shield_outlined,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            letterSpacing: 2.0,
            maxLength: 6,
            onFieldSubmitted: (_) => _verifyOtp(),
          ),
          const SizedBox(height: 24),
          AnimatedButton(
            text: 'Verify Account',
            isLoading: _isLoading,
            onPressed: _verifyOtp,
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton.icon(
              icon: Icon(
                Icons.refresh_rounded,
                size: 16,
                color: accentColor,
              ),
              onPressed: _isResending ? null : _resendOtp,
              label: Text(
                _isResending ? 'Resending OTP...' : 'Resend OTP Code',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    size: 16,
                    color: context.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Back to Login',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
