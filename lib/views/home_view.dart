import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
// Import Bloc barumu
import 'package:onlytesting/blocs/attendance/attendance_bloc.dart';
import 'package:onlytesting/blocs/location/location_bloc.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late String _timeString;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timeString = _formatDateTime(DateTime.now());
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (Timer t) => _getTime(),
    );
    context.read<LocationBloc>().add(GetLocationEvent());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _getTime() {
    setState(() {
      _timeString = _formatDateTime(DateTime.now());
    });
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy HH:mm:ss').format(dateTime);
  }

  // Trigger Event ke Bloc
  void _onTapAttendance(BuildContext context, String type) {
    String lat = "-";
    String long = "-";

    final locationState = context.read<LocationBloc>().state;

    // Debugging: Cek state di console biar tau kondisinya
    print("Current Location State: $locationState");

    if (locationState is LocationLoaded) {
      lat = locationState.position.latitude.toStringAsFixed(6);
      long = locationState.position.longitude.toStringAsFixed(6);
    } else {
      // OPSI TAMBAHAN:
      // Jika lokasi belum dapat (misal loading lama), kamu bisa paksa ambil lagi
      // atau tampilkan snackbar error "Lokasi belum ditemukan, tunggu sebentar"
      context.read<LocationBloc>().add(GetLocationEvent());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Sedang mengambil lokasi... coba lagi tombolnya"),
        ),
      );
      return; // Jangan submit dulu kalau lokasi kosong
    }

    // Add Event Submit
    context.read<AttendanceBloc>().add(
      SubmitAttendance(type: type, lat: lat, long: long),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Inject Provider disini (atau di main.dart/parent widget)
    return BlocProvider(
      create: (context) => AttendanceBloc()..add(LoadAttendanceHistory()),
      child: Scaffold(
        // BlocConsumer untuk Listener (Snackbar) & Builder (UI)
        body: BlocConsumer<AttendanceBloc, AttendanceState>(
          listener: (context, state) {
            if (state.status == AttendanceStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state.status == AttendanceStatus.success &&
                state.message.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 100),
                          const Text(
                            "Sidiq Muhammad Toha",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            _timeString,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w300,
                            ),
                          ),

                          const SizedBox(height: 40),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // TOMBOL MASUK
                              _buildButton(
                                label: "Masuk",
                                isActive: !state.isClockInDone,
                                onTap: () => _onTapAttendance(context, 'IN'),
                              ),

                              // TOMBOL KELUAR
                              _buildButton(
                                label: "Keluar",
                                isActive:
                                    state.isClockInDone &&
                                    !state.isClockOutDone,
                                onTap: () => _onTapAttendance(context, 'OUT'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: Text(
                      "Riwayat Absensi",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  if (state.status == AttendanceStatus.loading &&
                      state.history.isEmpty)
                    const SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.history.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Center(child: Text("Belum ada riwayat")),
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: state.history.length,
                      itemBuilder: (context, index) {
                        final data = state.history[index];
                        return riwayatWidget(data);
                      },
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 50)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // --- Widget Button & Riwayat sama seperti sebelumnya ---
  Widget _buildButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isActive ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.transparent : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? Colors.grey.shade200 : Colors.grey.shade200,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.black : Colors.grey,
              fontWeight: isActive ? FontWeight.normal : FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Container riwayatWidget(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${data['day']}, ${data['date']}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Masuk: ${data['clockIn']}"),
              const SizedBox(width: 12),
              Text("Keluar: ${data['clockOut']}"),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Lat: ${data['lat']}"),
              const SizedBox(width: 12),
              Text("Long: ${data['long']}"),
            ],
          ),
        ],
      ),
    );
  }
}
