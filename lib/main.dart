import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/blocklist.dart';
import 'core/history.dart';
import 'core/settings.dart';
import 'l10n/app_localizations.dart';
import 'screens/home.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [('Jersey 15', 'Jersey15'), ('Bricolage Grotesque', 'BricolageGrotesque')]) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/$file-OFL.txt'));
    }
  });
  final prefs = await SharedPreferences.getInstance();
  final blocklist = Blocklist(getApplicationSupportDirectory)..load();
  runApp(App(Settings(prefs), History(prefs), blocklist));
}

class App extends StatelessWidget {
  const App(this.settings, this.history, this.blocklist, {super.key});

  final Settings settings;
  final History history;
  final Blocklist blocklist;

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: history),
          ChangeNotifierProvider.value(value: blocklist),
        ],
        child: Consumer<Settings>(
          builder: (context, settings, _) => MaterialApp(
            title: 'QRiatura',
            debugShowCheckedModeBanner: false,
            theme: appTheme(Brightness.light),
            darkTheme: appTheme(Brightness.dark),
            themeMode: settings.theme,
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      );
}
