import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('history') ?? [];

    setState(() {
      _history =
          stored.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
      _isLoading = false;
    });
  }

  Future<void> _deleteEntry(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('history') ?? [];

    stored.removeAt(index);
    await prefs.setStringList('history', stored);

    setState(() {
      _history.removeAt(index);
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Deleted from history')));
  }

  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('history');
    setState(() => _history.clear());
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('History cleared')));
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
  }

  void _share(Map<String, dynamic> data) async {
    final combinedText = '''
Product Name:
${data['productName'] ?? ''}

Instagram Caption:
${data['instagramCaption'] ?? ''}

Facebook Headline:
${data['facebookHeadline'] ?? ''}

Product Description:
${data['productDescription'] ?? ''}
''';
    await Share.share(combinedText);
  }

  void _regenerate(Map<String, dynamic> data) {
    Navigator.pushNamed(context, '/results', arguments: data);
  }

  Widget _historyCard(Map<String, dynamic> entry, int index) {
    final timestamp = DateTime.tryParse(entry['timestamp'] ?? '')?.toLocal();
    final formattedTime = timestamp != null
        ? '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}'
        : 'Unknown date';
    final data = Map<String, dynamic>.from(entry['data']);

    return Card(
      color: Colors.white.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedTime,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              data['productName']?.isNotEmpty == true
                  ? data['productName']
                  : 'Untitled Product',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              (data['productDescription'] ?? '').toString().length > 80
                  ? '${data['productDescription'].toString().substring(0, 80)}...'
                  : (data['productDescription'] ?? ''),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white),
                    onPressed: () => _copy(data['productDescription'] ?? ''),
                    tooltip: 'Copy'),
                IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () => _share(data),
                    tooltip: 'Share'),
                IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    onPressed: () => _regenerate(data),
                    tooltip: 'Reopen'),
                IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () => _deleteEntry(index),
                    tooltip: 'Delete'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false, // fixed overlap
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear All',
              onPressed: _clearAll,
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
            child: CircularProgressIndicator(color: Colors.white),
          )
              : _history.isEmpty
              ? const Center(
            child: Text(
              'No history found.',
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _history.length,
            itemBuilder: (context, i) =>
                _historyCard(_history[i], i),
          ),
        ),
      ),
    );
  }
}
