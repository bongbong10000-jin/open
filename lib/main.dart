import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'site_content.dart';
import 'site_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SiteApp(repository: AssetSiteRepository()));
}

class SiteApp extends StatefulWidget {
  const SiteApp({super.key, required this.repository});
  final SiteRepository repository;

  @override
  State<SiteApp> createState() => _SiteAppState();
}

class _SiteAppState extends State<SiteApp> {
  late final Future<SiteContent> _content = widget.repository.load();
  late final _SiteRouter _router = _SiteRouter(_content);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: '한국장애인기업협회 성동구지회',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ko'),
    supportedLocales: const [Locale('ko')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff1958bd)),
      scaffoldBackgroundColor: Colors.white,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    ),
    routeInformationParser: const _SiteParser(),
    routerDelegate: _router,
  );
}

class _SiteParser extends RouteInformationParser<String> {
  const _SiteParser();

  @override
  Future<String> parseRouteInformation(RouteInformation information) async =>
      information.uri.pathSegments.firstOrNull ?? 'home';

  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri(path: configuration == 'home' ? '/' : '/$configuration'));
}

class _SiteRouter extends RouterDelegate<String> with ChangeNotifier {
  _SiteRouter(this.content);
  final Future<SiteContent> content;
  String _route = 'home';

  @override
  String get currentConfiguration => _route;

  @override
  Future<void> setNewRoutePath(String configuration) async {
    _route = configuration;
  }

  @override
  Future<bool> popRoute() async => false;

  @override
  Widget build(BuildContext context) => FutureBuilder<SiteContent>(
    future: content,
    builder: (context, snapshot) {
      final site = snapshot.data;
      if (site == null) {
        return Scaffold(body: Center(child: snapshot.hasError
            ? const Text('홈페이지 콘텐츠를 불러오지 못했습니다.')
            : const CircularProgressIndicator(semanticsLabel: '홈페이지 불러오는 중')));
      }
      final view = SiteView(content: site, route: _route, go: (id) {
        if (id == _route) return;
        Router.navigate(context, () {
          _route = id;
          notifyListeners();
        });
      });
      return Navigator(
        pages: [MaterialPage<void>(key: const ValueKey('site'), child: view)],
        onDidRemovePage: (_) {},
      );
    },
  );
}
