import 'package:flutter/material.dart';
import 'site_content.dart';

class SiteView extends StatefulWidget {
  const SiteView({super.key, required this.content, required this.route, required this.go});
  final SiteContent content;
  final String route;
  final ValueChanged<String> go;

  @override
  State<SiteView> createState() => _SiteViewState();
}

class _SiteViewState extends State<SiteView> {
  final _scroll = ScrollController();
  final _mainFocus = FocusNode();
  bool _contrast = false;
  bool _menu = false;
  int _scale = 100;
  int _board = 0;

  SiteContent get site => widget.content;
  String get route => widget.route;
  Color get ink => _contrast ? Colors.white : const Color(0xff122643);
  Color get blue => _contrast ? const Color(0xffffdc59) : const Color(0xff1958bd);
  Color get pale => _contrast ? const Color(0xff171717) : const Color(0xfff2f7ff);
  Color get line => _contrast ? Colors.white : const Color(0xffdce5f0);
  Color get navy => _contrast ? Colors.black : const Color(0xff103776);

  @override
  void didUpdateWidget(covariant SiteView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.route != route) {
      _menu = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_scroll.hasClients) _scroll.jumpTo(0);
        _mainFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _mainFocus.dispose();
    super.dispose();
  }

  Widget wrapWidth(Widget child, {double vertical = 0}) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1248),
      child: Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: vertical), child: child),
    ),
  );

  Widget link(String label, String id, {bool filled = false}) {
    final action = () => widget.go(id);
    return filled
        ? FilledButton(onPressed: action, child: Text(label))
        : TextButton(onPressed: action, child: Text(label));
  }

  Widget heading(String label, {double? size, Color? color}) =>
      Semantics(header: true, child: Text(label,
        style: TextStyle(fontSize: size ?? 25, color: color ?? ink, fontWeight: FontWeight.w800)));

  Widget image(String file, String label, {BoxFit fit = BoxFit.cover}) => Image.asset(
    'public/$file', fit: fit, semanticLabel: label,
    errorBuilder: (context, error, stack) => Center(child: Text(label, textAlign: TextAlign.center)),
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final compact = media.size.width < (_scale > 120 ? 1100 : 850);
    final page = site.pageFor(route);
    final group = site.groupFor(route);
    final title = page?.title ?? group?.title ?? '페이지를 찾을 수 없습니다';
    final baseTheme = Theme.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1) * _scale / 100)),
      child: Theme(
        data: baseTheme.copyWith(
          scaffoldBackgroundColor: _contrast ? Colors.black : Colors.white,
          colorScheme: baseTheme.colorScheme.copyWith(
            primary: blue, onPrimary: _contrast ? Colors.black : Colors.white,
            surface: _contrast ? Colors.black : Colors.white, onSurface: ink,
            onSurfaceVariant: ink, outline: _contrast ? Colors.white : const Color(0xff526581),
          ),
          textTheme: baseTheme.textTheme.apply(bodyColor: ink, displayColor: ink),
          textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(44, 44))),
          filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(44, 44))),
        ),
        child: Scaffold(
          body: SelectionArea(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _header(compact),
                Focus(
                  focusNode: _mainFocus,
                  skipTraversal: true,
                  child: Semantics(
                    container: true,
                    label: route == 'home' ? '홈 본문' : '$title 본문',
                    child: route == 'home' ? _home(media.size.width) : _page(title, group, page, compact),
                  ),
                ),
                _footer(),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(bool compact) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    ColoredBox(color: pale, child: wrapWidth(Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(onPressed: () {
          _mainFocus.requestFocus();
          final target = _mainFocus.context;
          if (target != null) Scrollable.ensureVisible(target);
        }, child: const Text('본문 바로가기')),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('글자 크기')),
        IconButton(tooltip: '글자 크기 축소', onPressed: _scale > 90 ? () => setState(() => _scale -= 10) : null, icon: const Icon(Icons.remove)),
        TextButton(onPressed: () => setState(() => _scale = 100), child: Text('$_scale%')),
        IconButton(tooltip: '글자 크기 확대', onPressed: _scale < 150 ? () => setState(() => _scale += 10) : null, icon: const Icon(Icons.add)),
        FilterChip(label: const Text('고대비'), selected: _contrast, onSelected: (value) => setState(() => _contrast = value)),
      ],
    ))),
    wrapWidth(Row(children: [
      Expanded(child: Align(alignment: Alignment.centerLeft, child: TextButton(
        onPressed: () => widget.go('home'),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(12)),
            child: site.logo == null
                ? Icon(Icons.groups_outlined, color: _contrast ? Colors.black : Colors.white)
                : image(site.logo!, '협회 로고', fit: BoxFit.contain),
          ),
          const SizedBox(width: 10),
          Flexible(child: Text('한국장애인기업협회\n성동구지회', style: TextStyle(color: ink, fontWeight: FontWeight.w800))),
        ]),
      ))),
      if (compact) TextButton.icon(
        onPressed: () => setState(() => _menu = !_menu),
        icon: Icon(_menu ? Icons.close : Icons.menu),
        label: Text(_menu ? '메뉴 닫기' : '메뉴'),
      ) else ...[link('로그인', 'login'), link('회원가입', 'join', filled: true)],
    ]), vertical: 12),
    if (!compact || _menu)
      Container(
        decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: line))),
        child: wrapWidth(compact ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: link('홈', 'home')),
            for (final group in site.groups) ExpansionTile(
              title: Text(group.title),
              children: [
                link('${group.title} 전체', group.id),
                for (final page in group.pages) link(page.title, page.id),
              ],
            ),
            Wrap(children: [link('로그인', 'login'), link('회원가입', 'join')]),
          ],
        ) : Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            link('홈', 'home'),
            for (final group in site.groups) Row(mainAxisSize: MainAxisSize.min, children: [
              link(group.title, group.id),
              PopupMenuButton<String>(
                tooltip: '${group.title} 하위 메뉴',
                icon: const Icon(Icons.expand_more),
                onSelected: widget.go,
                itemBuilder: (_) => [for (final page in group.pages)
                  PopupMenuItem(value: page.id, child: Text(page.title))],
              ),
            ]),
          ],
        )),
      ),
  ]);

  Widget _home(double width) {
    final updates = site.groupFor('updates')!.pages;
    final selected = updates[_board];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _hero(width),
      wrapWidth(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        heading('주요 서비스'),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, box) => Wrap(spacing: 12, runSpacing: 12, children: [
          for (final item in site.services)
            SizedBox(width: (box.maxWidth - (box.maxWidth >= 780 ? 36 : 12)) / (box.maxWidth >= 780 ? 4 : 2),
              child: _service(item)),
        ])),
        const SizedBox(height: 28),
        LayoutBuilder(builder: (context, box) {
          final boards = [
            _panel('알림마당', selected.id, Column(children: [
              Wrap(spacing: 8, runSpacing: 6, children: [
                for (var index = 0; index < updates.length; index++)
                  ChoiceChip(
                    label: Text(updates[index].title), selected: _board == index,
                    onSelected: (_) => setState(() => _board = index),
                  ),
              ]),
              Semantics(liveRegion: true, child: _empty(Icons.chat_bubble_outline, selected.description)),
            ])),
            _panel('행사 일정', 'events', _empty(Icons.calendar_month_outlined, updates[1].description)),
          ];
          return box.maxWidth < 650
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [boards[0], const SizedBox(height: 14), boards[1]])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: boards[0]), const SizedBox(width: 16), Expanded(flex: 2, child: boards[1]),
              ]);
        }),
        const SizedBox(height: 28),
        _panel('활동갤러리', 'gallery', _gallery()),
      ]), vertical: 32),
    ]);
  }

  Widget _hero(double width) {
    final copy = Container(
      color: navy,
      padding: EdgeInsets.fromLTRB(width > 1248 ? (width - 1200) / 2 : 24, 43, 24, 43),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(site.name, style: const TextStyle(color: Color(0xffe5efff), fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          heading(site.heroTitle, size: width > 1000 ? 46 : 34, color: Colors.white),
          const SizedBox(height: 14),
          Text(site.heroSubtitle, style: const TextStyle(color: Color(0xffe5efff), fontSize: 17)),
          const SizedBox(height: 22),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: navy),
            onPressed: () => widget.go('about'), child: const Text('협회 소개 보기'),
          ),
        ],
      ),
    );
    final photo = Stack(fit: StackFit.expand, children: [
      ColoredBox(color: pale, child: image(site.heroImage, site.heroAlt)),
      if (site.heroLabel case final String label) Positioned(right: 12, bottom: 12, child: DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xff122643), borderRadius: BorderRadius.circular(4)),
        child: Padding(padding: const EdgeInsets.all(6), child: Text(label, style: const TextStyle(color: Colors.white))),
      )),
    ]);
    if (width < 650) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [copy, SizedBox(height: 238, child: photo)]);
    }
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 390), child: copy)),
      Expanded(child: photo),
    ]));
  }

  Widget _service(SiteService item) {
    final icon = switch (item.icon) {
      'building' => Icons.account_balance_outlined,
      'briefcase' => Icons.work_outline,
      'users' => Icons.groups_outlined,
      _ => Icons.chat_bubble_outline,
    };
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink, side: BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(14),
      ),
      onPressed: () => widget.go(item.id),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: Alignment.centerLeft, child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: blue),
        )),
        const SizedBox(height: 8),
        Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        Text(item.description),
      ]),
    );
  }

  Widget _panel(String title, String id, Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(border: Border.all(color: line), borderRadius: BorderRadius.circular(12)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center,
        children: [heading(title), link('전체보기', id)]),
      const SizedBox(height: 8),
      child,
    ]),
  );

  Widget _empty(IconData icon, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
    child: Column(children: [Icon(icon, color: blue), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center)]),
  );

  Widget _gallery() {
    if (site.gallery.isEmpty) {
      return ColoredBox(color: pale, child: Column(children: [
        _empty(Icons.photo_outlined, '등록된 활동 사진이 없습니다.'),
        link('활동 영상 보기', 'videos'),
      ]));
    }
    return Wrap(spacing: 12, runSpacing: 12, children: [
      for (final photo in site.gallery)
        SizedBox(width: 230, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(aspectRatio: 4 / 3, child: image(photo['file'] as String, photo['alt'] as String)),
          Text(photo['caption'] as String),
        ])),
    ]);
  }

  Widget _page(String title, SiteGroup? group, SitePage? page, bool compact) {
    final navigation = group == null ? null : Wrap(children: [
      for (final item in group.pages) link(item.title, item.id, filled: item.id == route),
    ]);
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (page != null) Text(page.description, style: const TextStyle(fontSize: 17, height: 1.6)),
      if (group != null && page == null)
        for (final item in group.pages) ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          onTap: () => widget.go(item.id), title: Text(item.title), subtitle: Text(item.description),
        ),
      if (const {'join', 'login', 'admin', 'contact'}.contains(route))
        Align(alignment: Alignment.centerLeft, child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DemoForm(key: ValueKey(route), route: route, title: title),
        )),
      if (route == 'photos') _gallery(),
      if (route == 'faq') ...[
        ExpansionTile(title: const Text('회원가입 절차는 어디에서 확인할 수 있나요?'), children: [link('가입 절차', 'process')]),
        ExpansionTile(title: const Text('새로운 행사 일정은 어디에 올라오나요?'), children: [link('행사 일정', 'events')]),
      ],
      if (route == 'directions' && site.contact['address'] != null) Text(site.contact['address'] as String),
      if (page == null && group == null) Align(alignment: Alignment.centerLeft, child: link('홈으로 이동', 'home', filled: true)),
    ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ColoredBox(color: pale, child: wrapWidth(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          link('홈', 'home'),
          if (group != null && page != null) ...[const Text('/'), link(group.title, group.id)],
          Text('/ $title'),
        ]),
        heading(title, size: 34),
      ]), vertical: 24)),
      wrapWidth(ConstrainedBox(constraints: const BoxConstraints(minHeight: 330),
        child: navigation == null ? body : compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [navigation, const SizedBox(height: 14), body])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 205, child: navigation), const SizedBox(width: 24), Expanded(child: body),
            ]),
      ), vertical: 34),
    ]);
  }

  Widget _footer() => ColoredBox(color: navy, child: wrapWidth(Wrap(
    alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 20, runSpacing: 10, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(site.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('주소 ${site.contact['address'] ?? '공개 준비 중'} · 전화 ${site.contact['phone'] ?? '공개 준비 중'}',
          style: const TextStyle(color: Color(0xffe5efff))),
        if (site.contact['email'] != null) Text('이메일 ${site.contact['email']}', style: const TextStyle(color: Colors.white)),
      ]),
      Wrap(children: [
        for (final id in ['privacy', 'terms', 'admin']) TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(44, 44)),
          onPressed: () => widget.go(id),
          child: Text(site.pageFor(id)!.title),
        ),
      ]),
    ],
  ), vertical: 24));
}

class DemoForm extends StatefulWidget {
  const DemoForm({super.key, required this.route, required this.title});
  final String route;
  final String title;

  @override
  State<DemoForm> createState() => _DemoFormState();
}

class _DemoFormState extends State<DemoForm> {
  final _key = GlobalKey<FormState>();
  bool _checked = false;

  Widget field(String label, {bool password = false, bool email = false, int lines = 1}) =>
      Padding(padding: const EdgeInsets.only(bottom: 16), child: TextFormField(
        decoration: InputDecoration(labelText: label),
        obscureText: password,
        keyboardType: email ? TextInputType.emailAddress : lines > 1 ? TextInputType.multiline : TextInputType.text,
        maxLines: lines,
        validator: (value) {
          final input = value?.trim() ?? '';
          if (input.isEmpty) return '$label 항목을 입력해 주세요.';
          if (email && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(input)) return '이메일 형식을 확인해 주세요.';
          return null;
        },
      ));

  @override
  Widget build(BuildContext context) {
    final contact = widget.route == 'contact';
    return Padding(padding: const EdgeInsets.only(top: 22), child: Form(
      key: _key,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (contact || widget.route == 'join') field('이름'),
        field('이메일', email: true),
        if (contact) ...[field('제목'), field('문의 내용', lines: 5)]
        else field('비밀번호', password: true),
        FilledButton(
          onPressed: () => setState(() => _checked = _key.currentState!.validate()),
          child: Text(contact ? '문의 양식 확인' : widget.title),
        ),
        if (_checked) const Semantics(liveRegion: true, child: Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('입력 항목을 확인했습니다. 미리보기에서는 입력 정보가 저장되거나 전송되지 않습니다.'),
        )),
      ]),
    ));
  }
}
