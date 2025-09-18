import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewer/providers/viewer_provider.dart';
import 'viewer/screens/viewer_home_screen.dart';

void main() {
  runApp(const WebViewerApp());
}

class WebViewerApp extends StatelessWidget {
  const WebViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ViewerProvider()),
      ],
      child: MaterialApp(
        title: 'GPS Viewer - Web',
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
        ),
        home: const ViewerHomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

