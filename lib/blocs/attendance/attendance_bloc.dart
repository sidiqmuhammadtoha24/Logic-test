import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:onlytesting/datasources/local_storage.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc() : super(const AttendanceState()) {
    on<LoadAttendanceHistory>(_onLoadHistory);
    on<SubmitAttendance>(_onSubmitAttendance);
  }

  // --- HANDLER LOAD DATA ---
  Future<void> _onLoadHistory(
    LoadAttendanceHistory event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(status: AttendanceStatus.loading));
    try {
      final data = await LocalStorage.loadHistory();
      // Hitung status tombol berdasarkan data yang diload
      final statusMap = _calculateButtonStatus(data);

      emit(
        state.copyWith(
          status: AttendanceStatus.success,
          history: data,
          isClockInDone: statusMap['in'],
          isClockOutDone: statusMap['out'],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          message: "Gagal memuat data",
        ),
      );
    }
  }

  // --- HANDLER SUBMIT ABSEN ---
  Future<void> _onSubmitAttendance(
    SubmitAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    // Validasi Logic di Bloc
    if (event.type == 'IN' && state.isClockInDone) {
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          message: "Anda sudah absen masuk!",
        ),
      );
      return;
    }
    if (event.type == 'OUT' && (!state.isClockInDone || state.isClockOutDone)) {
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          message: "Belum saatnya absen keluar!",
        ),
      );
      return;
    }

    emit(state.copyWith(status: AttendanceStatus.loading));

    try {
      final now = DateTime.now();
      final todayDate = DateFormat('dd MMM yyyy').format(now);
      final timeNow = DateFormat('HH:mm').format(now);
      final dayName = DateFormat('EEEE').format(now);

      List<Map<String, dynamic>> currentHistory = List.from(state.history);
      String successMsg = "";

      if (event.type == 'IN') {
        currentHistory.insert(0, {
          'date': todayDate,
          'day': dayName,
          'clockIn': timeNow,
          'clockOut': '-',
          'lat': event.lat,
          'long': event.long,
        });
        successMsg = "Berhasil Absen Masuk!";
      } else {
        var lastData = currentHistory[0];
        lastData['clockOut'] = timeNow;
        currentHistory[0] = lastData;
        successMsg = "Berhasil Absen Keluar!";
      }

      // Simpan ke LocalStorage
      await LocalStorage.saveHistory(currentHistory);

      // Hitung ulang status tombol
      final statusMap = _calculateButtonStatus(currentHistory);

      emit(
        state.copyWith(
          status: AttendanceStatus.success,
          history: currentHistory,
          message: successMsg,
          isClockInDone: statusMap['in'],
          isClockOutDone: statusMap['out'],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AttendanceStatus.failure,
          message: "Terjadi kesalahan saat menyimpan",
        ),
      );
    }
  }

  // Helper Logic untuk Status Tombol
  Map<String, bool> _calculateButtonStatus(List<Map<String, dynamic>> data) {
    bool inDone = false;
    bool outDone = false;

    if (data.isNotEmpty) {
      final now = DateTime.now();
      final todayDate = DateFormat('dd MMM yyyy').format(now);
      final lastData = data[0];

      if (lastData['date'] == todayDate) {
        inDone = true;
        if (lastData['clockOut'] != '-') {
          outDone = true;
        }
      }
    }
    return {'in': inDone, 'out': outDone};
  }
}
