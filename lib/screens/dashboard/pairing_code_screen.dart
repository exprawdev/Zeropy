
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/parent_api_service.dart';

class PairingCodeScreen extends StatefulWidget {
  const PairingCodeScreen({super.key});

  @override
  State<PairingCodeScreen> createState() => _PairingCodeScreenState();
}

class _PairingCodeScreenState extends State<PairingCodeScreen> {
  final ParentApiService _apiService = ParentApiService();

  String? _pairingCode;
  bool _isLoading = true;
  bool _isResetting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPairingCode();
  }

  Future<void> _loadPairingCode() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final code = await _apiService.getPairingCode();

      if (!mounted) return;

      setState(() {
        _pairingCode = code;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _resetPairingCode() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Pairing Code?'),
          content: const Text(
            'Your old pairing code will stop working. '
            'Already connected devices will remain connected. '
            'Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Reset Code'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isResetting = true;
      _errorMessage = null;
    });

    try {
      final code = await _apiService.resetPairingCode();

      if (!mounted) return;

      setState(() {
        _pairingCode = code;
        _isResetting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pairing code reset successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isResetting = false;
      });
    }
  }

  Future<void> _copyPairingCode() async {
    final code = _pairingCode;

    if (code == null) return;

    await Clipboard.setData(
      ClipboardData(text: code),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pairing code copied.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Pairing Code'),
        backgroundColor: const Color(0xFF1675C8),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.link_rounded,
                    size: 48,
                    color: Color(0xFF1675C8),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Permanent Pairing Code',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter this code on the device you want to connect.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (_isLoading || _isResetting)
                    const CircularProgressIndicator()
                  else if (_pairingCode != null)
                    SelectableText(
                      _pairingCode!,
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 9,
                        color: Color(0xFF1675C8),
                      ),
                    )
                  else
                    const Text(
                      'Pairing code unavailable',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _pairingCode == null ||
                              _isLoading ||
                              _isResetting
                          ? null
                          : _copyPairingCode,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Pairing Code'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1675C8),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading || _isResetting
                          ? null
                          : _resetPairingCode,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset Pairing Code'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 17,
                        color: Colors.green,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Permanent code · No expiration',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Maximum 4 connected devices.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
