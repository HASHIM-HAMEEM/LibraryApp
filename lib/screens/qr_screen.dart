import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../providers/user_provider.dart';
import '../providers/visit_provider.dart';
import '../models/visit_model.dart';

class QRScreen extends StatefulWidget {
  const QRScreen({super.key});

  @override
  State<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends State<QRScreen> {
  String? _scanResult;
  String? _errorMessage;
  
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    
    // Generate QR code data
    final qrData = userProvider.user != null
        ? 'library_user:${userProvider.user!.id}:${DateTime.now().millisecondsSinceEpoch}'
        : 'library_user:unknown';
    
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QR Code'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.qr_code), text: 'My QR'),
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // My QR Tab
            _buildMyQRTab(qrData),
            // Scan QR Tab
            _buildScanQRTab(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMyQRTab(String qrData) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Show this QR code at the library entrance',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          // QR Code with white background for better visibility
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 250.0,
              gapless: false,
              errorStateBuilder: (context, error) {
                return const Center(
                  child: Text('Error generating QR code'),
                );
              },
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'This QR code is unique to you and changes periodically for security',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {}); // Refresh the QR code
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh QR Code'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildScanQRTab() {
    return Column(
      children: [
        if (_scanResult != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green),
            ),
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 48),
                const SizedBox(height: 10),
                const Text(
                  'Scan Successful!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _scanResult!,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _scanResult = null;
                    });
                  },
                  child: const Text('Scan Again'),
                ),
              ],
            ),
          ),
        ] else if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Column(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 10),
                const Text(
                  'Scan Error',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _errorMessage!,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ] else ...[
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  setState(() {
                    _scanResult = barcodes.first.rawValue;
                    _errorMessage = null;
                  });
                  
                  // Process the scanned QR code
                  _processScannedQR(barcodes.first.rawValue!);
                } else {
                  setState(() {
                    _errorMessage = 'Failed to scan QR code. Please try again.';
                  });
                }
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Point your camera at a QR code to scan',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
  
  Future<void> _processScannedQR(String qrData) async {
    try {
      // Simulate processing the scanned QR code
      await Future.delayed(const Duration(seconds: 1));
      
      // For demo purposes, we'll just show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR code processed successfully'),
          backgroundColor: Colors.green,
        ),
      );
      
      // If this is an entry/exit QR code, we would update the visit provider
      if (qrData.startsWith('library_entry:') || qrData.startsWith('library_exit:')) {
        final visitProvider = Provider.of<VisitProvider>(context, listen: false);
        
        // Create a new visit entry
        final visit = Visit(
          id: 'visit_${DateTime.now().millisecondsSinceEpoch}',
          entryTime: DateTime.now(),
          duration: Duration.zero,
        );
        
        await visitProvider.addVisit(visit);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error processing QR code: $e';
      });
    }
  }
}
