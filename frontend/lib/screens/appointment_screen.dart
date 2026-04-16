import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/appointment.dart';
import '../utils/app_theme.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedDoctorId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _reasonController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> doctors = [
    {
      'id': 1,
      'name': 'Dr. Ahmed Ali',
      'specialization': 'Cardiology',
      'experience': '10+ years',
      'rating': 4.8,
    },
    {
      'id': 2,
      'name': 'Dr. Fatima Khan',
      'specialization': 'Dermatology',
      'experience': '8+ years',
      'rating': 4.7,
    },
    {
      'id': 3,
      'name': 'Dr. Hassan Raza',
      'specialization': 'Orthopedics',
      'experience': '12+ years',
      'rating': 4.9,
    },
    {
      'id': 4,
      'name': 'Dr. Ayesha Malik',
      'specialization': 'Pediatrics',
      'experience': '6+ years',
      'rating': 4.6,
    },
  ];

  final List<String> timeSlots = [
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.darkColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.75,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              const Text(
                'Select Time Slot',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: timeSlots.length,
                  itemBuilder: (context, index) {
                    final slot = timeSlots[index];
                    final time = TimeOfDay(
                      hour: int.parse(slot.split(':')[0]),
                      minute: int.parse(slot.split(':')[1]),
                    );
                    final isSelected = _selectedTime != null &&
                        _selectedTime!.hour == time.hour &&
                        _selectedTime!.minute == time.minute;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedTime = time);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slot,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color:
                                    isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                            if (isSelected)
                              const SizedBox(height: 4),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 14,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBookAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDoctorId == null) {
      Fluttertoast.showToast(
        msg: '❌ Please select a doctor',
        backgroundColor: AppTheme.dangerColor,
      );
      return;
    }
    if (_selectedDate == null) {
      Fluttertoast.showToast(
        msg: '❌ Please select a date',
        backgroundColor: AppTheme.dangerColor,
      );
      return;
    }
    if (_selectedTime == null) {
      Fluttertoast.showToast(
        msg: '❌ Please select a time',
        backgroundColor: AppTheme.dangerColor,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = int.parse(prefs.getString('userId') ?? '0');

      final appointment = Appointment(
        userId: userId,
        doctorId: _selectedDoctorId!,
        appointmentDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
        appointmentTime:
            '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
        reason: _reasonController.text.trim(),
      );

      final result = await ApiService().bookAppointment(appointment);

      setState(() => _isLoading = false);

      if (result['success']) {
        Fluttertoast.showToast(
          msg: '✅ ${result['message']}',
          backgroundColor: AppTheme.successColor,
        );
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) Navigator.pop(context);
        });
      } else {
        Fluttertoast.showToast(
          msg: '❌ ${result['message']}',
          backgroundColor: AppTheme.dangerColor,
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(
        msg: '❌ Error: ${e.toString()}',
        backgroundColor: AppTheme.dangerColor,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDoctor = _selectedDoctorId != null
        ? doctors.firstWhere((d) => d['id'] == _selectedDoctorId)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              // Step 1: Select Doctor
              _buildSectionHeader('1', 'Select Doctor'),
              const SizedBox(height: 16),
              _buildDoctorDropdown(),
              const SizedBox(height: 16),
              if (selectedDoctor != null) _buildSelectedDoctorCard(selectedDoctor),
              const SizedBox(height: 30),
              // Step 2: Select Date
              _buildSectionHeader('2', 'Select Date'),
              const SizedBox(height: 16),
              _buildDateSelector(),
              const SizedBox(height: 30),
              // Step 3: Select Time
              _buildSectionHeader('3', 'Select Time'),
              const SizedBox(height: 16),
              _buildTimeSelector(),
              const SizedBox(height: 30),
              // Step 4: Reason
              _buildSectionHeader('4', 'Describe Your Issue'),
              const SizedBox(height: 16),
              _buildReasonField(),
              const SizedBox(height: 30),
              // Booking Summary
              if (_selectedDoctorId != null &&
                  _selectedDate != null &&
                  _selectedTime != null)
                _buildBookingSummary(selectedDoctor),
              const SizedBox(height: 30),
              // Book Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleBookAppointment,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: const Text(
                    'Confirm Booking',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String step, String title) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedDoctorId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Select Doctor',
        prefixIcon: const Icon(Icons.medical_services_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppTheme.primaryColor,
            width: 2,
          ),
        ),
      ),
      items: doctors
          .map<DropdownMenuItem<int>>(
            (doctor) => DropdownMenuItem<int>(
              value: doctor['id'] as int,
              child: Text(
                '${doctor['name']} - ${doctor['specialization']}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedDoctorId = value),
      validator: (value) {
        if (value == null) return 'Please select a doctor';
        return null;
      },
    );
  }

  Widget _buildSelectedDoctorCard(Map<String, dynamic> doctor) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              AppTheme.secondaryColor.withOpacity(0.1),
            ],
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor['name'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor['specialization'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${doctor['rating']} • ${doctor['experience']}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                color: AppTheme.primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appointment Date',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDate == null
                        ? 'Select a date'
                        : DateFormat('EEE, MMM dd, yyyy')
                            .format(_selectedDate!),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector() {
    return GestureDetector(
      onTap: _selectedDate == null ? null : _selectTime,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedDate == null ? Colors.grey[200]! : Colors.grey[300]!,
          ),
          borderRadius: BorderRadius.circular(12),
          color: _selectedDate == null ? Colors.grey[50] : Colors.white,
        ),
        child: Row(
          children: [
            Icon(Icons.access_time_outlined,
                color: _selectedDate == null
                    ? Colors.grey[400]
                    : AppTheme.primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appointment Time',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDate == null
                        ? 'Select date first'
                        : (_selectedTime == null
                            ? 'Select a time'
                            : _selectedTime!.format(context)),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _selectedDate == null ? Colors.grey : Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonField() {
    return TextFormField(
      controller: _reasonController,
      maxLines: 4,
      minLines: 3,
      decoration: InputDecoration(
        labelText: 'Describe Your Health Issue',
        hintText: 'Enter your symptoms or reason for visit...',
        prefixIcon: const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Icon(Icons.description_outlined),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppTheme.primaryColor,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Please describe your issue';
        if ((value?.length ?? 0) < 10) {
          return 'Please provide at least 10 characters';
        }
        return null;
      },
    );
  }

  Widget _buildBookingSummary(Map<String, dynamic>? doctor) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Colors.green.withOpacity(0.05),
              Colors.blue.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              'Doctor',
              doctor?['name'] ?? 'N/A',
              Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Specialization',
              doctor?['specialization'] ?? 'N/A',
              Icons.local_hospital_outlined,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Date',
              DateFormat('MMM dd, yyyy')
                  .format(_selectedDate ?? DateTime.now()),
              Icons.calendar_today_outlined,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Time',
              _selectedTime?.format(context) ?? 'N/A',
              Icons.access_time_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}