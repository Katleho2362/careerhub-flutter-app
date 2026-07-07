import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/job.dart';
import 'widgets/job_card.dart';

void main() {
  runApp(const CareerHubApp());
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Deliberate seed: deep indigo reads as "professional + ambitious"
    // rather than the generic default blue — fitting for a career platform.
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4338CA),
    );

    return MaterialApp(
      title: 'CareerHub ',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        // Poppins for headings/titles (bold, geometric — carries personality),
        // Inter for body text (clean, highly readable at small sizes).
        textTheme: GoogleFonts.interTextTheme().copyWith(
          titleLarge: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E1B4B),
          ),
          titleMedium: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E1B4B),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFF7F7FB),
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E1B4B),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Job> jobs = [
      Job(
        title: 'Flutter Developer ',
        company: 'CareerHub',
        location: 'Johannesburg',
        salary: 'R30 000 – R45 000 per month',
        employmentType: 'Full-time',
        isOpen: true,
        closingDate: DateTime(2026, 8, 1),
        description: 'Build and maintain our Flutter app.',
      ),
      const Job(
        title: 'Backend Engineer',
        company: 'DataWorks',
        location: 'Cape Town',
        employmentType: 'Contract',
        isOpen: true,
        description: 'Work on our payments API.',
      ),
      Job.closed(
        title: 'UX Designer',
        company: 'PixelCraft',
        location: 'Pretoria',
        salary: 'R20 000 – R35 000 per month',
        employmentType: 'Full-time',
        description: 'Design flows for our mobile app.',
      ),
      Job.remote(
        title: 'DevOps Engineer',
        company: 'CloudNine',
        employmentType: 'Full-time',
        isOpen: true,
        description: 'Manage our CI/CD pipelines.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub'), centerTitle: false),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: jobs.length,
        itemBuilder: (context, index) => JobCard(job: jobs[index]),
      ),
    );
  }
}
