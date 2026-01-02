part of 'attendance_bloc.dart';

enum AttendanceStatus { initial, loading, success, failure }

class AttendanceState {
  final AttendanceStatus status;
  final List<Map<String, dynamic>> history;
  final bool isClockInDone;
  final bool isClockOutDone;
  final String message; // Untuk Snackbar

  const AttendanceState({
    this.status = AttendanceStatus.initial,
    this.history = const [],
    this.isClockInDone = false,
    this.isClockOutDone = false,
    this.message = '',
  });

  AttendanceState copyWith({
    AttendanceStatus? status,
    List<Map<String, dynamic>>? history,
    bool? isClockInDone,
    bool? isClockOutDone,
    String? message,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      history: history ?? this.history,
      isClockInDone: isClockInDone ?? this.isClockInDone,
      isClockOutDone: isClockOutDone ?? this.isClockOutDone,
      message: message ?? this.message,
    );
  }
}
