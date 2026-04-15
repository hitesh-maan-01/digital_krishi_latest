// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, strict_top_level_inference

import 'package:flutter/material.dart';
import '../services/log_service.dart';

class LogViewerPage extends StatefulWidget {
  @override
  _LogViewerPageState createState() => _LogViewerPageState();
}

class _LogViewerPageState extends State<LogViewerPage> {
  String logs = "Loading...";

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  loadLogs() async {
    logs = await LogService.readLogs();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("App Logs"),
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              await LogService.clearLogs();
              await loadLogs();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Text(logs),
      ),
    );
  }
}
