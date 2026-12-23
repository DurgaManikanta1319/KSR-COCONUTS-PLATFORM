# KSR Coconuts: animations and sounds (Flutter)

1. Copy lib/ksr_effects.dart into your lib/ folder and assets/sfx/ into your project's assets/.
2. Run: flutter pub add audioplayers
3. pubspec.yaml, under flutter:
       assets:
         - assets/sfx/
4. Connect it to your screens:

Login and OTP screens:  LeafBackground(child: yourContent)  (make the Scaffold background transparent)
"Send OTP via SIM" tap: Sfx.play('send');
Your 4 boxes + Verify button, replace with:
    OtpBoxes(
      onVerify: (code) => yourVerifyFunction(code),   // returns true or false
      onSuccess: () => goToHome(),
    )
Logout icon:            onPressed: () => confirmLogout(context, yourSignOutFunction)
Any other button:       Sfx.play('tap');

OtpBoxes verifies automatically on the 4th digit.
