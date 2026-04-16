class Appointment {
  final int? id;
  final int userId;
  final int doctorId;
  final String appointmentDate;
  final String appointmentTime;
  final String reason;
  final String status;
  final String? notes;
  final String? doctorName;
  final String? specialization;

  Appointment({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.reason,
    this.status = 'Pending',
    this.notes,
    this.doctorName,
    this.specialization,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      userId: json['user_id'] ?? json['userId'] ?? 0,
      doctorId: json['doctor_id'] ?? json['doctorId'] ?? 0,
      appointmentDate: json['appointment_date'] ?? json['appointmentDate'] ?? '',
      appointmentTime: json['appointment_time'] ?? json['appointmentTime'] ?? '',
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'Pending',
      notes: json['notes'],
      doctorName: json['doctor_name'] ?? json['doctorName'],
      specialization: json['specialization'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate,
      'appointment_time': appointmentTime,
      'reason': reason,
      'status': status,
      'notes': notes,
    };
  }
}