import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/appointment.dart';
import '../widgets/appointment_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_widget.dart' as error_widget;

class AppointmentListScreen extends StatefulWidget {
  const AppointmentListScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  late Future<List<Appointment>> _appointments;

  @override
  void initState() {
    super.initState();
    _appointments = _fetchAppointments();
  }

  Future<List<Appointment>> _fetchAppointments() async {
    final result = await ApiService().getAppointments();
    if (result['success']) {
      final data = result['data'] as List;
      return data.map((item) => Appointment.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading appointments...');
          }

          if (snapshot.hasError) {
            return error_widget.ErrorWidget(
              message: 'Error: ${snapshot.error}',
              onRetry: () {
                setState(() {
                  _appointments = _fetchAppointments();
                });
              },
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.calendar_today,
              title: 'No Appointments',
              message: 'You haven\'t booked any appointments yet. Tap the button below to book one.',
              onAction: () {
                Navigator.pop(context);
              },
              actionLabel: 'Book Appointment',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final appointment = snapshot.data![index];
              return AppointmentCard(
                appointment: appointment,
                onTap: () {
                  // Show appointment details
                },
              );
            },
          );
        },
      ),
    );
  }
}