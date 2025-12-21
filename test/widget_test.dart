// // This is a basic Flutter widget test.
// //
// // To perform an interaction with a widget in your test, use the WidgetTester
// // utility in the flutter_test package. For example, you can send tap and scroll
// // gestures. You can also use WidgetTester to find child widgets in the widget
// // tree, read text, and verify that the values of widget properties are correct.
//
// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
//
// import 'package:barakah_bites_app/main.dart';
//
// void main() {
//   testWidgets('AuthPage can switch between Login and Register', (WidgetTester tester) async {
//     // Build our app and trigger a frame.
//     await tester.pumpWidget(const MyApp());
//
//     // Initially, we are on the Login page.
//     expect(find.text('Welcome Back!'), findsOneWidget);
//     expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
//     expect(find.text('Confirm Password'), findsNothing);
//
//     // Find the 'Register' button and tap it.
//     await tester.tap(find.widgetWithText(TextButton, 'Register'));
//     await tester.pump(); // Rebuild the widget after state change.
//
//     // Now, we should be on the Register page.
//     expect(find.text('Create Account'), findsOneWidget);
//     // The elevated button now says 'Register'.
//     expect(find.widgetWithText(ElevatedButton, 'Register'), findsOneWidget);
//     expect(find.text('Confirm Password'), findsOneWidget);
//   });
// }
