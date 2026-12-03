import 'dart:convert';
import 'package:flutter/services.dart';

typedef SitePage = ({String id, String title, String description});
typedef SiteGroup = ({String id, String title, List<SitePage> pages});
typedef SiteService = ({String id, String title, String description, String icon});

abstract interface class SiteRepository {
  Future<SiteContent> load();
}

class AssetSiteRepository implements SiteRepository {
  const AssetSiteRepository();

  @override
  Future<SiteContent> load() async {
    final source = await rootBundle.loadString('public/site-content.json');
    return SiteContent(jsonDecode(source) as Map<String, dynamic>);
  }
}

class SiteContent {
  SiteContent(this.data);
  final Map<String, dynamic> data;

  String get name => data['name'] as String;
  String get heroTitle => data['heroTitle'] as String;
  String get heroSubtitle => data['heroSubtitle'] as String;
  String get heroImage => data['hero'] as String;
  String get heroAlt => data['heroAlt'] as String;
  String? get heroLabel => data['heroLabel'] as String?;
  String? get logo => data['logo'] as String?;
  Map<String, dynamic> get contact => data['contact'] as Map<String, dynamic>;
  List<Map<String, dynamic>> get gallery =>
      (data['gallery'] as List).cast<Map<String, dynamic>>();

  static SitePage readPage(dynamic row) =>
      (id: row[0] as String, title: row[1] as String, description: row[2] as String);

  late final List<SiteGroup> groups = (data['groups'] as List).map((row) {
    return (id: row[0] as String, title: row[1] as String,
        pages: (row[2] as List).map(readPage).toList());
  }).toList();

  late final List<SitePage> pages = [
    for (final group in groups) ...group.pages,
    ...(data['extra'] as List).map(readPage),
  ];

  late final List<SiteService> services = (data['services'] as List).map((row) {
    return (id: row[0] as String, title: row[1] as String,
        description: row[2] as String, icon: row[3] as String);
  }).toList();

  SiteGroup? groupFor(String id) =>
      groups.where((g) => g.id == id || g.pages.any((p) => p.id == id)).firstOrNull;

  SitePage? pageFor(String id) => pages.where((page) => page.id == id).firstOrNull;
}
