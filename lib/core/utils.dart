import 'dart:io';
import 'package:flutter/material.dart';
import 'api_client.dart';

String fixImageUrl(String? url) {
  if (url == null || url.isEmpty) return '';

  var path = url.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');

  // If it is already a full URL (e.g. from an external source or old DB state)
  if (path.startsWith('http')) {
    try {
      var uri = Uri.parse(path);
      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        final host = Platform.isAndroid ? '10.0.2.2' : uri.host;
        final port = (uri.port == 0 || uri.port == 80) ? 8000 : uri.port;
        return uri.replace(host: host, port: port).toString();
      }
    } catch (_) {}
    return path;
  }

  // Normal relative path from database, e.g. "uploads/cabangs/123.jpg"
  // Bypassing php artisan serve entirely and using Laragon's Apache (port 80)
  final base = Platform.isAndroid
      ? 'http://10.0.2.2/Reservaseat%20Multi%20Platform/reservaseat/public'
      : 'http://127.0.0.1:8000';
  return '$base/$path';
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String? documentId(Map<String, dynamic> document) {
  final rawId = document['_id'] ?? document['id'];

  if (rawId is Map<String, dynamic>) {
    return (rawId[r'$oid'] ?? rawId['oid'] ?? rawId['\$oid'])?.toString();
  }

  return rawId?.toString();
}

String statusLabel(String status) {
  return switch (status) {
    'available' => 'Tersedia',
    'booked' => 'Booked',
    'paid' => 'Dibayar',
    'checked_in' => 'Check-in',
    'completed' => 'Selesai',
    'cancelled' => 'Batal',
    _ => 'Pending',
  };
}

Color statusColor(String status) {
  return switch (status) {
    'available' => const Color(0xFF059669),
    'booked' => const Color(0xFFDC2626),
    'paid' => const Color(0xFF059669),
    'checked_in' => const Color(0xFF2563EB),
    'completed' => const Color(0xFF4F46E5),
    'cancelled' => const Color(0xFFDC2626),
    _ => const Color(0xFFD97706),
  };
}

void showError(BuildContext context, Object error) {
  if (!context.mounted) return;
  final message = error is ApiException ? error.message : error.toString();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
  );
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
