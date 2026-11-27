import 'dart:io';
import 'package:material_ui/material_ui.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Demo: Sync vs Async Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AsyncDemoPage(),
    );
  }
}

class AsyncDemoPage extends StatefulWidget {
  const AsyncDemoPage({super.key});

  @override
  State<AsyncDemoPage> createState() => _AsyncDemoPageState();
}

class _AsyncDemoPageState extends State<AsyncDemoPage> {
  String _statusSync = "Siap menjalankan proses Sync";
  String _statusAsync = "Siap menjalankan proses Async";
  bool _isLoadingAsync = false;
  Key _streamKey = UniqueKey();

  // TUGAS 1: Simulasi Synchronous (Blocking)
  void _runSyncProcess() {
    setState(() {
      _statusSync = "Proses Sync dimulai...";
    });

    sleep(const Duration(seconds: 3));

    setState(() {
      _statusSync = "Selesai! (Terjadi lag/freeze 3 detik pada UI)";
    });
  }

  // TUGAS 2: Melengkapi Asynchronous (Non-Blocking)
  Future<void> _runAsyncProcess() async {
    setState(() {
      _isLoadingAsync = true;
      _statusAsync = "Proses Async dimulai...";
    });

    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isLoadingAsync = false;
      _statusAsync = "Selesai! (UI tetap responsif dan lancar)";
    });
  }

  // TUGAS 3: Melengkapi Stream Data Realtime
  Stream<int> _generateStreamData() async* {
    for (int i = 1; i <= 5; i++) {
      await Future.delayed(const Duration(seconds: 1));
      yield i;
    }
  }

  void _refreshStream() {
    setState(() {
      _streamKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Demo: Sync vs Async Flutter',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indikator Responsivitas UI (Spinner Atas)
            Card(
              color: Colors.amber.shade50,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'INDIKATOR RESPONSIVITAS UI',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Perhatikan animasi berputar di bawah ini. Jika macet, berarti UI Thread terblokir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(height: 12),
                    CircularProgressIndicator(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bagian 1: Synchronous (Merah)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1. Tanpa Async (Synchronous / Blocking)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Status: $_statusSync'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _runSyncProcess,
                        icon: const Icon(Icons.block),
                        label: const Text('Jalankan Sync (UI Akan Freeze)'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bagian 2: Asynchronous (Hijau)
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '2. Dengan Async (Future / Non-Blocking)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Status: $_statusAsync'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _isLoadingAsync ? null : _runAsyncProcess,
                        icon: const Icon(Icons.bolt),
                        label: const Text('Jalankan Async (UI Tetap Smooth)'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bagian 3: Stream Data Realtime (Biru)
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '3. Stream (Aliran Data)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          StreamBuilder<int>(
                            key: _streamKey,
                            stream: _generateStreamData(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Text('Menunggu data stream...');
                              } else if (snapshot.hasData) {
                                return Text(
                                  'Data masuk: ${snapshot.data} / 5',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              } else {
                                return const Text('Stream selesai!');
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _refreshStream,
                      icon: const Icon(Icons.refresh, color: Colors.blue),
                      tooltip: 'Refresh Stream',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
