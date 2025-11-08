import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  InputScreenState createState() => InputScreenState();
}

class InputScreenState extends State<InputScreen> {
  final _nameCtl = TextEditingController();
  final _descCtl = TextEditingController();
  String _tone = 'Professional';
  bool _isLoading = false;

  Future<void> _generate() async {
    if (_nameCtl.text.trim().isEmpty || _descCtl.text.trim().isEmpty) {
      _showSnack('Please fill in all fields');
      return;
    }

    setState(() => _isLoading = true);
    final url = Uri.parse(
      'https://245489d7861d.ngrok-free.app/generate',
    ); // replace
    final body = jsonEncode({
      'productName': _nameCtl.text.trim(),
      'productDesc': _descCtl.text.trim(),
      'tone': _tone,
    });

    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        Navigator.pushNamed(
          context,
          '/results',
          arguments: {
            ...data,
            'productName': _nameCtl.text.trim(),
            'productDescription': _descCtl.text.trim(),
          },
        );

      } else {
        _showSnack('Error: ${resp.statusCode} ${resp.body}');
      }
    } catch (e) {
      _showSnack('Network error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BrandWise AI'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'BrandWise AI',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _nameCtl,
                        decoration: InputDecoration(
                          labelText: 'Product Name',
                          prefixIcon: const Icon(Icons.shopping_bag_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _descCtl,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Product Description',
                          prefixIcon: const Icon(Icons.description_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Tone',
                          prefixIcon: const Icon(Icons.palette_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _tone,
                            isExpanded: true,
                            items:
                                [
                                      'Professional',
                                      'Casual',
                                      'Witty',
                                      'Luxury',
                                      'Trendy',
                                    ]
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) => setState(() => _tone = v!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width, // finite constraint
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: _isLoading ? 60 : MediaQuery.of(context).size.width,
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple.shade600,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _isLoading ? null : _generate,
                              child: _isLoading
                                  ? const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              )
                                  : const Text(
                                'Generate Content',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
