// ignore: file_names
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

class SavedDataPage extends StatefulWidget {
  final Directory dir;

  const SavedDataPage({super.key, required this.dir});

  @override
  State<SavedDataPage> createState() => _SavedDataPageState();
}

class _SavedDataPageState extends State<SavedDataPage> {
  List<FileSystemEntity> _files = [];

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    if (!await widget.dir.exists()) {
      await widget.dir.create(recursive: true);
    }
    final list = widget.dir.listSync();
    setState(() => _files = list);
  }

  Widget _buildTile(FileSystemEntity f) {
    final name = path.basename(f.path);
    if (f is File) {
      if (name.endsWith('.txt')) {
        return ListTile(
          leading: const Icon(Icons.description),
          title: Text(name),
          onTap: () async {
            final content = await f.readAsString();
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text(name),
                content: SingleChildScrollView(child: Text(content)),
                actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
              ),
            );
          },
        );
      }
      return ListTile(
        leading: const Icon(Icons.image),
        title: Text(name),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text(name)),
              body: Center(child: Image.file(File(f.path))),
            ),
          ),
        ),
      );
    }
    return ListTile(title: Text(name));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archivos guardados')),
      body: ListView.builder(itemCount: _files.length, itemBuilder: (_, i) => _buildTile(_files[i])),
    );
  }
}
