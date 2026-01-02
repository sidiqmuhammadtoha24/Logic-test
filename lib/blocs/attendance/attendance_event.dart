part of 'attendance_bloc.dart';

abstract class AttendanceEvent {}

class LoadAttendanceHistory extends AttendanceEvent {}

class SubmitAttendance extends AttendanceEvent {
  final String type; // 'IN' or 'OUT'
  final String lat;
  final String long;

  SubmitAttendance({required this.type, required this.lat, required this.long});
}
