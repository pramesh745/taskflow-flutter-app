
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/dashboard/screens/dashboard_screen.dart';
import 'package:taskflow/providers/task_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TaskProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TaskFlow',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
          ),
          useMaterial3: true,
        ),

        // Add these two properties
        localizationsDelegates:
            GlobalMaterialLocalizations.delegates,
        supportedLocales: const [
          Locale('en'),
        ],

        home: const DashboardScreen(),
      ),
    ),
  );
}
