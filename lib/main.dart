import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models/post.dart';

void main() {
  runApp(const RemoteApp());
}

class RemoteApp extends StatelessWidget {
  const RemoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter GET & POST Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const RemoteHomePage(),
    );
  }
}

class RemoteHomePage extends StatefulWidget {
  const RemoteHomePage({super.key});

  @override
  State<RemoteHomePage> createState() => _RemoteHomePageState();
}

class _RemoteHomePageState extends State<RemoteHomePage> {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  List<Post> _posts = [];
  bool _isLoading = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  // GET request: fetch remote items
  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Fetching posts (GET)...';
    });

    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
        final loadedPosts = decoded
            .take(15)
            .map((item) => Post.fromJson(item as Map<String, dynamic>))
            .toList();

        setState(() {
          _posts = loadedPosts;
          _statusMessage = 'GET 200 OK: Loaded ${loadedPosts.length} posts';
        });
      } else {
        setState(() {
          _statusMessage = 'GET failed with status ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'GET error: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // POST request: send new item to remote API
  Future<void> _createPost() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter both a title and body before sending POST.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Sending post (POST)...';
    });

    try {
      final newPost = Post(userId: 1, title: title, body: body);
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(newPost.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final created = Post.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        setState(() {
          _posts.insert(0, created);
          _statusMessage = 'POST ${response.statusCode}: Created "${created.title}"';
        });
        _titleController.clear();
        _bodyController.clear();
      } else {
        setState(() {
          _statusMessage = 'POST failed with status ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'POST error: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GET & POST Remote App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh GET',
            onPressed: _isLoading ? null : _fetchPosts,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title (for POST)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bodyController,
                      decoration: const InputDecoration(
                        labelText: 'Body (for POST)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _fetchPosts,
                            icon: const Icon(Icons.download),
                            label: const Text('GET Posts'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isLoading ? null : _createPost,
                            icon: const Icon(Icons.send),
                            label: const Text('POST Data'),
                          ),
                        ),
                      ],
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _statusMessage!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _posts.length,
              itemBuilder: (context, index) {
                final post = _posts[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text('${post.id ?? (index + 1)}'),
                  ),
                  title: Text(post.title),
                  subtitle: Text(post.body),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}