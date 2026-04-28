import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class HttpTestScreen extends StatefulWidget {
  const HttpTestScreen({super.key});

  @override
  State<HttpTestScreen> createState() => _HttpTestScreenState();
}

class _HttpTestScreenState extends State<HttpTestScreen> {
  int _statusCode = 0;
  String _responseBody = '';
  bool _isLoading = false;
  final TextEditingController _urlController = TextEditingController(
    text: 'https://json.flutter.su/echo',
  );

  // GET с .then().catchError()
  void _sendGetRequest() {
    setState(() {
      _isLoading = true;
      _responseBody = '';
    });

    http.get(Uri.parse(_urlController.text)).then((response) {
      setState(() {
        _statusCode = response.statusCode;
        _responseBody = response.body;
        _isLoading = false;
      });
    }).catchError((error) {
      setState(() {
        _statusCode = 0;
        _responseBody = 'Ошибка: $error';
        _isLoading = false;
      });
    });
  }

  // GET с async/await + try/catch
  Future<void> _sendGetRequestAsync() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(_urlController.text));
      setState(() {
        _statusCode = response.statusCode;
        _responseBody = response.body;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusCode = 0;
        _responseBody = 'Ошибка: $e';
        _isLoading = false;
      });
    }
  }

  // POST
  Future<void> _sendPostRequest() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse(_urlController.text),
        body: {'name': 'test', 'num': '10'},
      );
      setState(() {
        _statusCode = response.statusCode;
        _responseBody = response.body;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusCode = 0;
        _responseBody = 'Ошибка: $e';
        _isLoading = false;
      });
    }
  }

  // POST с headers
  Future<void> _sendPostRequestWithHeaders() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse(_urlController.text),
        headers: {'Accept': 'application/json'},
        body: {'name': 'test', 'num': '10'},
      );
      setState(() {
        _statusCode = response.statusCode;
        _responseBody = response.body;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusCode = 0;
        _responseBody = 'Ошибка: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HTTP Тесты')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'URL',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: _isLoading ? null : _sendGetRequest,
                    child: const Text('GET (.then)'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _sendGetRequestAsync,
                    child: const Text('GET (async/await)'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _sendPostRequest,
                    child: const Text('POST'),
                  ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _sendPostRequestWithHeaders,
                    child: const Text('POST + Headers'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_isLoading) const Center(child: CircularProgressIndicator()),
              if (!_isLoading) ...[
                Text('Статус: $_statusCode', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                const Text('Ответ:'),
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.grey[200],
                  height: 200,
                  child: SingleChildScrollView(child: Text(_responseBody)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}