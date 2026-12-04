# Flutter Bonus Assignment – Ratul Mia – 2110059 – Section 1

A Flutter + Firebase Firestore Student Management application for the CSE464 bonus assignment.

## Student information

- **Name:** Ratul Mia
- **Student ID:** 2110059
- **Email:** 2110059@iub.edu.bd
- **Section:** Section 1

## Features

- Firebase Core initialization using `lib/firebase_options.dart`
- Cloud Firestore integration
- Student data model with Firestore map serialization
- Create student records
- Read student records in real time using Firestore snapshots and `StreamBuilder`
- Update student records
- Delete student records
- Form validation (7-digit ID, required name/department, CGPA 0.00–4.00)
- Duplicate student IDs prevented by using the student ID as the Firestore document ID
- Dashboard with live student count, department count, and average CGPA
- Quick navigation to student records, add-student form, and counter demo
- Provider-powered counter with increment, decrement, reset, and reset confirmation
