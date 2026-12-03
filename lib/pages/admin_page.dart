import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../widgets/graphite.dart';
import '../widgets/navigation_glass.dart';
import '../widgets/animated_page_wrapper.dart';
import 'education_admin.dart';
import 'rates_admin.dart';
import 'admin_security.dart';
import '../services/admin_config.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_service.dart';
import '../services/faq_categories.dart';
import '../theme/app_theme.dart';
import '../theme/portfolio_ux.dart';

// A UID is public configuration, not an authorization secret. Firestore rules
// must independently enforce the same UID before production deployment.
const _adminUid = adminUid;

// ═══════════════════════════════════════════════════════════════
// ENTRY
// ═══════════════════════════════════════════════════════════════
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.black,
        body: Graphite(
            child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: PageSkeleton(compact: true));
            }
            final authorized =
                _adminUid.isNotEmpty && snapshot.data?.uid == _adminUid;
            return authorized
                ? _AdminShell(onLogout: () {
                    FirebaseAuth.instance.signOut();
                  })
                : const _LoginScreen();
          },
        )),
      );
}

// ═══════════════════════════════════════════════════════════════
// LOGIN
// ═══════════════════════════════════════════════════════════════
class _LoginScreen extends StatefulWidget {
  const _LoginScreen();
  @override
  State<_LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<_LoginScreen> {
  final _email = TextEditingController(text: adminEmail);
  final _ctrl = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _obscure = true, _busy = false;
  String? _error;
  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    if (_adminUid.isEmpty) {
      setState(() => _error =
          'Admin setup required. Set your Firebase UID in admin_config.dart.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _email.text.trim(), password: _ctrl.text);
      if (result.user?.uid != _adminUid) {
        await FirebaseAuth.instance.signOut();
        if (mounted) setState(() => _error = 'Access denied.');
      }
    } on FirebaseAuthException {
      if (mounted) {
        setState(() => _error =
            'Unable to sign in. Check your credentials and Firebase setup.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to sign in. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                    borderRadius: BorderRadius.circular(24)),
                child: Form(
                    key: _form,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lock_outline,
                              color: AppTheme.accent, size: 30),
                          const SizedBox(height: 16),
                          const Text('PORTFOLIO / ADMIN',
                              style: TextStyle(
                                  color: AppTheme.accent,
                                  fontSize: 12,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text('Welcome back.',
                              style: Theme.of(context).textTheme.displaySmall),
                          const SizedBox(height: 24),
                          TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              decoration: const InputDecoration(
                                  labelText: 'Admin email'),
                              validator: (v) => v == null || !v.contains('@')
                                  ? 'Enter your email'
                                  : null),
                          const SizedBox(height: 12),
                          TextFormField(
                              controller: _ctrl,
                              obscureText: _obscure,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                  labelText: 'Password',
                                  suffixIcon: IconButton(
                                      tooltip: _obscure
                                          ? 'Show password'
                                          : 'Hide password',
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                      icon: Icon(_obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined))),
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Enter your password'
                                  : null),
                          if (_error != null)
                            Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(_error!,
                                    style: const TextStyle(
                                        color: Color(0xFFFF7777)))),
                          const SizedBox(height: 20),
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                  onPressed: _busy ? null : _submit,
                                  child:
                                      Text(_busy ? 'Signing in…' : 'Sign in'))),
                          TextButton(
                              onPressed: () => context.go('/'),
                              child: const Text('Back to portfolio')),
                        ])),
              ))));
}

// ═══════════════════════════════════════════════════════════════
// SHELL
// ═══════════════════════════════════════════════════════════════
class _AdminShell extends StatefulWidget {
  final VoidCallback onLogout;
  const _AdminShell({required this.onLogout});
  @override
  State<_AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<_AdminShell> {
  int _tab = 0;
  final _sectionSelectorFocus = FocusNode(debugLabel: 'Admin section selector');

  final _tabs = [
    'Photos',
    'Profile',
    'Skills',
    'Certs',
    'Projects',
    'Designs',
    'Hobbies',
    'Reviews',
    'FAQs',
    'Contact',
    'Education',
    'Rates',
    'Security'
  ];
  final _icons = [
    Icons.photo_library_outlined,
    Icons.person_outline,
    Icons.bolt_outlined,
    Icons.workspace_premium_outlined,
    Icons.code_outlined,
    Icons.design_services_outlined,
    Icons.favorite_outline,
    Icons.star_outline,
    Icons.quiz_outlined,
    Icons.mail_outline,
    Icons.school_outlined,
    Icons.price_change_outlined,
    Icons.lock_outline
  ];

  Widget _content() => switch (_tab) {
        0 => const _PhotosTab(),
        1 => const _ProfileTab(),
        2 => const _SkillsTab(),
        3 => const _CertsTab(),
        4 => const _ProjectsTab(),
        5 => const _DesignsTab(),
        6 => const _HobbiesTab(),
        7 => const _ReviewsTab(),
        8 => const _FaqsTab(),
        9 => const _ContactTab(),
        10 => const EducationAdminTab(),
        11 => const RatesAdminTab(),
        12 => const AdminSecurityTab(),
        _ => const SizedBox(),
      };
  Widget _nav(int i) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: _tab == i,
        selectedTileColor: AppTheme.accent.withValues(alpha: .14),
        selectedColor: AppTheme.accent,
        leading: Icon(_icons[i], size: 19),
        title: Text(_tabs[i]),
        onTap: () => setState(() => _tab = i),
      ));
  @override
  void dispose() {
    _sectionSelectorFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.of(context).size.width >= 1024;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(desktop ? 64 : 152),
          child: Column(
            children: [
              SizedBox(
                  height: 64,
                  child: NavigationGlass(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(children: [
                        const Icon(Icons.dashboard_outlined,
                            color: AppTheme.accent),
                        const SizedBox(width: 8),
                        const Expanded(
                            child: Text('Portfolio manager',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18))),
                        IconButton(
                            tooltip: 'View website',
                            onPressed: () => context.go('/'),
                            icon: const Icon(Icons.open_in_new)),
                        IconButton(
                            tooltip: 'Sign out',
                            onPressed: widget.onLogout,
                            icon: const Icon(Icons.logout)),
                      ]))),
              if (!desktop)
                SizedBox(
                    height: 88,
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: NavigationGlass(
                          radius: 12,
                          child: _AdminSectionPicker(
                            value: _tab,
                            labels: _tabs,
                            icons: _icons,
                            focusNode: _sectionSelectorFocus,
                            onChanged: (value) => setState(() => _tab = value),
                          ),
                        ))),
            ],
          ),
        ),
        body: Builder(
            builder: (context) => Row(children: [
                  if (desktop)
                    SizedBox(
                        width: 210,
                        child: NavigationGlass(
                            liveBlur: false,
                            child: ListView(
                                padding: MediaQuery.paddingOf(context),
                                children: [
                                  const Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(20, 20, 10, 8),
                                      child: Text('CONTENT',
                                          style: TextStyle(
                                              color: AppTheme.grey,
                                              letterSpacing: 2,
                                              fontSize: 11))),
                                  for (var i = 0; i < _tabs.length; i++)
                                    _nav(i),
                                ]))),
                  Expanded(
                      child: LayoutBuilder(
                          builder: (context, constraints) => MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                  size: Size(constraints.maxWidth,
                                      constraints.maxHeight)),
                              child: KeyedSubtree(
                                  key: ValueKey(_tab), child: _content())))),
                ])),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// PHOTOS TAB
// ═══════════════════════════════════════════════════════════════

// Anchored mobile admin menu. Keep the public and admin glass shells intact.
class _AdminSectionPicker extends StatefulWidget {
  const _AdminSectionPicker({
    required this.value,
    required this.labels,
    required this.icons,
    required this.onChanged,
    this.focusNode,
  });

  final int value;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onChanged;
  final FocusNode? focusNode;

  @override
  State<_AdminSectionPicker> createState() => _AdminSectionPickerState();
}

class _AdminSectionPickerState extends State<_AdminSectionPicker> {
  final _localFocus = FocusNode(debugLabel: 'Admin section picker');
  bool _open = false;

  FocusNode get _focus => widget.focusNode ?? _localFocus;

  @override
  void dispose() {
    _localFocus.dispose();
    super.dispose();
  }

  Future<void> _showOptions() async {
    if (_open) {
      return;
    }
    final box = context.findRenderObject();
    final overlay = Navigator.of(context, rootNavigator: true)
        .overlay
        ?.context
        .findRenderObject();
    if (box is! RenderBox || overlay is! RenderBox || !box.hasSize) {
      return;
    }
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
    final anchor = origin & box.size;
    final labels = List<String>.of(widget.labels);
    final icons = List<IconData>.of(widget.icons);
    final selected = widget.value;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    setState(() => _open = true);
    _focus.unfocus();
    int? result;
    try {
      result = await showGeneralDialog<int>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.transparent,
        transitionDuration: duration,
        pageBuilder: (menuContext, animation, secondaryAnimation) => Material(
          color: const Color(0xF51A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0x1FFFFFFF)),
          ),
          clipBehavior: Clip.antiAlias,
          elevation: 3,
          shadowColor: Colors.black54,
          child: FocusTraversalGroup(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < labels.length; i++)
                    TextButton(
                      style: ButtonStyle(
                        alignment: Alignment.centerLeft,
                        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        foregroundColor: WidgetStatePropertyAll(
                          i == selected ? AppTheme.accent : AppTheme.white,
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          i == selected
                              ? const Color(0x20FE5101)
                              : Colors.transparent,
                        ),
                        overlayColor:
                            WidgetStateProperty.resolveWith<Color?>((states) {
                          if (states.contains(WidgetState.focused)) {
                            return const Color(0x20FFFFFF);
                          }
                          if (states.contains(WidgetState.hovered) ||
                              states.contains(WidgetState.pressed)) {
                            return const Color(0x12FFFFFF);
                          }
                          return Colors.transparent;
                        }),
                      ),
                      onPressed: () => Navigator.of(menuContext).pop(i),
                      child: Semantics(
                        selected: i == selected,
                        child: Row(children: [
                          Icon(icons[i], size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                          if (i == selected) const Icon(Icons.check, size: 18),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        transitionBuilder:
            (routeContext, animation, secondaryAnimation, child) {
          return LayoutBuilder(builder: (context, constraints) {
            final media = MediaQuery.of(context);
            final viewportWidth = constraints.maxWidth;
            final viewportHeight = constraints.maxHeight;
            final minLeft = media.padding.left;
            final maxRight = viewportWidth - media.padding.right;
            final width = anchor.width
                .clamp(0.0, (maxRight - minLeft).clamp(0.0, viewportWidth))
                .toDouble();
            final left = anchor.left
                .clamp(
                    minLeft, (maxRight - width).clamp(minLeft, viewportWidth))
                .toDouble();
            final bottom = (viewportHeight -
                    media.padding.bottom -
                    media.viewInsets.bottom -
                    8)
                .clamp(0.0, viewportHeight)
                .toDouble();
            final top = (anchor.bottom + 4).clamp(0.0, bottom).toDouble();
            final maxHeight = (bottom - top).clamp(0.0, 360.0).toDouble();
            final progress = Curves.easeOutCubic
                .transform(animation.value.clamp(0.0, 1.0).toDouble());
            return Stack(children: [
              if (width > 0 && maxHeight > 0)
                Positioned(
                  left: left,
                  top: top,
                  width: width,
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: progress,
                      child: SizedBox(
                        width: width,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: maxHeight),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
            ]);
          });
        },
      );
    } finally {
      if (mounted) {
        setState(() => _open = false);
        _focus.unfocus();
      }
    }
    if (!mounted || result == null) {
      return;
    }
    widget.onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Manage section',
      expanded: _open,
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          focusNode: _focus,
          style: ButtonStyle(
            alignment: Alignment.centerLeft,
            minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
            padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12))),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: const WidgetStatePropertyAll(AppTheme.white),
            overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.focused)) {
                return const Color(0x1FFFFFFF);
              }
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)) {
                return const Color(0x0FFFFFFF);
              }
              return Colors.transparent;
            }),
          ),
          onPressed: _showOptions,
          child: Row(children: [
            Icon(widget.icons[widget.value], size: 18),
            const SizedBox(width: 10),
            Expanded(
                child: Text(widget.labels[widget.value],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600))),
            AnimatedRotation(
              turns: _open ? .5 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child:
                  const Icon(Icons.arrow_drop_down, color: Color(0xFFB0B0B0)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _PhotosTab extends StatefulWidget {
  const _PhotosTab();
  @override
  State<_PhotosTab> createState() => _PhotosTabState();
}

class _PhotosTabState extends State<_PhotosTab> {
  List<_UploadTask> _tasks = [];
  bool _uploading = false;

  Future<void> _pick() async {
    final r = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'raf', 'RAF'],
        withData: true);
    if (r == null) return;
    final valid =
        r.files.take(10).where((f) => f.size <= 10 * 1024 * 1024).toList();
    if (valid.isEmpty) {
      _snack('All files exceed 10MB.', isError: true);
      return;
    }
    setState(() {
      _tasks =
          valid.map((f) => _UploadTask(name: f.name, bytes: f.bytes!)).toList();
      _uploading = true;
    });
    for (int i = 0; i < _tasks.length; i++) {
      setState(
          () => _tasks[i] = _tasks[i].copyWith(status: _UStatus.uploading));
      final res = await CloudinaryService.uploadPhoto(
          bytes: _tasks[i].bytes,
          fileName: _tasks[i].name,
          mimeType: 'image/jpeg');
      setState(() => _tasks[i] = _tasks[i].copyWith(
          status: res.success ? _UStatus.done : _UStatus.error,
          error: res.error));
    }
    setState(() => _uploading = false);
    final done = _tasks.where((t) => t.status == _UStatus.done).length;
    if (done > 0) _snack('$done photo${done > 1 ? 's' : ''} uploaded!');
  }

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _SectionTitle(
              title: 'Upload Photos',
              sub: 'JPG · PNG · RAF  ·  Max 10 files  ·  Max 10MB each'),
          const SizedBox(height: 20),
          _DropZone(onTap: _uploading ? null : _pick),
          if (_tasks.isNotEmpty) ...[
            const SizedBox(height: 20),
            ..._tasks
                .asMap()
                .entries
                .map((e) => _UploadRow(task: e.value, index: e.key)),
            if (!_uploading)
              TextButton(
                  onPressed: () => setState(() => _tasks = []),
                  child: const Text('Clear queue',
                      style:
                          TextStyle(color: AppTheme.greyDark, fontSize: 12))),
          ],
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'Manage Photos', sub: 'Hover a photo and click Remove'),
          const SizedBox(height: 20),
          StreamBuilder<List<PhotoEntry>>(
              stream: FirebaseService.photosStream(),
              builder: (_, snap) {
                final photos = snap.data ?? [];
                if (photos.isEmpty) {
                  return const _EmptyBox(label: 'No photos yet');
                }
                return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile ? 2 : 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1),
                    itemCount: photos.length,
                    itemBuilder: (_, i) => _ManagePhotoCard(
                        photo: photos[i],
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => const _ConfirmDialog(
                                      message: 'Remove this photo?')) ??
                              false;
                          if (ok) {
                            final removeError =
                                await FirebaseService.removePhoto(
                                    photos[i].docId!);
                            if (!mounted) {
                              return;
                            }
                            if (removeError == null) {
                              _snack('Entry removed', isSuccess: true);
                            } else {
                              _snack('Could not remove entry. Try again.',
                                  isError: true);
                            }
                          }
                        }));
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// PROFILE TAB
// ═══════════════════════════════════════════════════════════════
class _ProfileTab extends StatefulWidget {
  const _ProfileTab();
  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  bool _uploading = false;
  String? _status;
  double _cropY = -0.2;

  Future<void> _pickAndUpload() async {
    final r = await FilePicker.platform
        .pickFiles(type: FileType.image, withData: true, allowMultiple: false);
    if (r == null || r.files.isEmpty) return;
    final file = r.files.first;
    if (file.bytes == null) {
      setState(() => _status = '✗ Could not read file.');
      return;
    }
    if (file.size > 10 * 1024 * 1024) {
      setState(() => _status = '✗ File exceeds 10MB.');
      return;
    }
    setState(() {
      _uploading = true;
      _status = 'Uploading…';
    });
    try {
      final res = await CloudinaryService.uploadProfilePhoto(
              bytes: file.bytes!, fileName: file.name)
          .timeout(const Duration(seconds: 30),
              onTimeout: () =>
                  CloudinaryUploadResult(success: false, error: 'Timed out.'));
      if (!mounted) return;
      if (res.success && res.url != null) {
        await FirebaseService.setProfilePhoto(res.url!);
        setState(() {
          _uploading = false;
          _status = '✓ Profile photo updated!';
        });
      } else {
        setState(() {
          _uploading = false;
          _status = '✗ ${res.error ?? 'Upload failed'}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _uploading = false;
          _status = '✗ ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _SectionTitle(
              title: 'Profile Photo',
              sub: 'Upload a new photo and adjust the crop'),
          const SizedBox(height: 32),
          Center(
              child: Column(children: [
            StreamBuilder<String?>(
                stream: FirebaseService.profilePhotoStream(),
                builder: (_, snap) {
                  final url = snap.data;
                  return Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppTheme.border, width: 1.5)),
                      child: ClipOval(
                          child: url != null
                              ? Image.network(url,
                                  fit: BoxFit.cover,
                                  alignment: Alignment(0, _cropY))
                              : Image.asset('assets/images/profile.jpg',
                                  fit: BoxFit.cover,
                                  alignment: Alignment(0, _cropY))));
                }),
            const SizedBox(height: 8),
            const Text('Live preview',
                style: TextStyle(
                    fontSize: 11, color: AppTheme.greyDark, letterSpacing: 1)),
            const SizedBox(height: 28),
            const Text('VERTICAL CROP',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.grey,
                    letterSpacing: 2)),
            const SizedBox(height: 8),
            SizedBox(
                width: 280,
                child: Row(children: [
                  const Text('Top',
                      style: TextStyle(fontSize: 11, color: AppTheme.greyDark)),
                  Expanded(
                      child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppTheme.white,
                              inactiveTrackColor: AppTheme.border,
                              thumbColor: AppTheme.white,
                              thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6),
                              overlayShape: SliderComponentShape.noOverlay),
                          child: Slider(
                              value: _cropY,
                              min: -1.0,
                              max: 1.0,
                              onChanged: (v) => setState(() => _cropY = v)))),
                  const Text('Bottom',
                      style: TextStyle(fontSize: 11, color: AppTheme.greyDark)),
                ])),
            const SizedBox(height: 28),
            Material(
                color: _uploading ? AppTheme.border : AppTheme.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                    onTap: _uploading ? null : _pickAndUpload,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 13),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          if (_uploading)
                            const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    strokeWidth: 1.5, color: AppTheme.grey))
                          else
                            const Icon(Icons.upload_outlined,
                                size: 16, color: AppTheme.black),
                          const SizedBox(width: 8),
                          Text(
                              _uploading
                                  ? 'Uploading…'
                                  : 'Choose & Upload Photo',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _uploading
                                      ? AppTheme.grey
                                      : AppTheme.black)),
                        ])))),
            if (_status != null) ...[
              const SizedBox(height: 14),
              Text(_status!,
                  style: TextStyle(
                      fontSize: 13,
                      color: _status!.startsWith('✓')
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFFF5555))),
            ],
            const SizedBox(height: 12),
            const Text(
                'JPG or PNG · Max 10MB\nChanges apply live across your portfolio.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11, color: AppTheme.greyDark, height: 1.6)),
          ])),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// SKILLS TAB
// ═══════════════════════════════════════════════════════════════
class _SkillsTab extends StatefulWidget {
  const _SkillsTab();
  @override
  State<_SkillsTab> createState() => _SkillsTabState();
}

class _SkillsTabState extends State<_SkillsTab> {
  final _nameCtrl = TextEditingController();
  String _category = 'Languages';
  final _cats = [
    'Languages',
    'Frameworks & Libraries',
    'Tools & Platforms',
    'Other Skills'
  ];
  SkillEntry? _editing;

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Enter a skill name.', isError: true);
      return;
    }
    if (_editing != null) {
      final err = await FirebaseService.updateSkill(
          _editing!.docId!, SkillEntry(name: name, category: _category));
      if (err != null) {
        _snack('Error: $err', isError: true);
        return;
      }
      setState(() => _editing = null);
      _snack('Skill updated', isSuccess: true);
    } else {
      final err = await FirebaseService.addSkill(
          SkillEntry(name: name, category: _category));
      if (err != null) {
        _snack('Error: $err', isError: true);
        return;
      }
      _snack('Skill added', isSuccess: true);
    }
    _nameCtrl.clear();
  }

  void _startEdit(SkillEntry s) {
    setState(() {
      _editing = s;
      _category = s.category;
    });
    _nameCtrl.text = s.name;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _SectionTitle(
              title: _editing != null ? 'Edit Skill' : 'Add Skill',
              sub: 'Changes appear live on the Skills page'),
          if (_editing != null)
            _EditingBanner(
                label: 'Editing: ${_editing!.name}',
                onCancel: () {
                  setState(() => _editing = null);
                  _nameCtrl.clear();
                }),
          const SizedBox(height: 16),
          const _FieldLabel('Skill Name'),
          _StyledTextField(controller: _nameCtrl, hint: 'e.g. Node.js'),
          const SizedBox(height: 12),
          const _FieldLabel('Category'),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _cats
                  .map((c) => _ChoiceChip(
                      label: c,
                      selected: _category == c,
                      onTap: () => setState(() => _category = c)))
                  .toList()),
          const SizedBox(height: 20),
          _SaveButton(
              label: _editing != null ? 'Update Skill' : 'Add Skill',
              onTap: _save),
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'All Skills',
              sub: 'Tap the edit icon to modify any skill'),
          const SizedBox(height: 16),
          StreamBuilder<List<SkillEntry>>(
              stream: FirebaseService.skillsStream(),
              builder: (_, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const _EmptyBox(label: 'No skills yet');
                }
                return Column(
                    children: items
                        .map((s) => _EditableRow(
                              label: s.name,
                              sublabel: s.category,
                              onEdit: () => _startEdit(s),
                              onDelete: () async {
                                final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => _ConfirmDialog(
                                            message: 'Remove "${s.name}"?')) ??
                                    false;
                                if (ok) {
                                  final removeError =
                                      await FirebaseService.removeSkill(
                                          s.docId!);
                                  if (!mounted) {
                                    return;
                                  }
                                  if (removeError == null) {
                                    _snack('Entry removed', isSuccess: true);
                                  } else {
                                    _snack('Could not remove entry. Try again.',
                                        isError: true);
                                  }
                                }
                              },
                            ))
                        .toList());
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// CERTS TAB
// ═══════════════════════════════════════════════════════════════
class _CertsTab extends StatefulWidget {
  const _CertsTab();
  @override
  State<_CertsTab> createState() => _CertsTabState();
}

class _CertsTabState extends State<_CertsTab> {
  final _nameCtrl = TextEditingController();
  String _issuer = 'MMCL';
  final _customCtrl = TextEditingController();
  Uint8List? _imgBytes;
  String? _imgFileName;
  bool _saving = false;
  CertEntry? _editing;

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  Future<void> _pickImage() async {
    final r = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        withData: true,
        allowMultiple: false);
    if (r == null || r.files.isEmpty) return;
    final f = r.files.first;
    if (f.bytes == null) return;
    if (f.size > 10 * 1024 * 1024) {
      _snack('File exceeds 10MB.', isError: true);
      return;
    }
    setState(() {
      _imgBytes = f.bytes;
      _imgFileName = f.name;
    });
    _snack('Image selected: ${f.name}');
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Enter a certificate name.', isError: true);
      return;
    }
    setState(() => _saving = true);
    String? imageUrl = _editing?.imageUrl;
    if (_imgBytes != null && _imgFileName != null) {
      _snack('Uploading image…');
      final res = await CloudinaryService.uploadCertificateImage(
          bytes: _imgBytes!, fileName: _imgFileName!);
      if (!res.success) {
        setState(() => _saving = false);
        _snack('Image upload failed: ${res.error}', isError: true);
        return;
      }
      imageUrl = res.url;
    }
    final issuer = _issuer == 'New'
        ? (_customCtrl.text.trim().isEmpty ? 'Other' : _customCtrl.text.trim())
        : _issuer;
    String? err;
    if (_editing != null) {
      err = await FirebaseService.updateCert(_editing!.docId!,
          CertEntry(name: name, issuer: issuer, imageUrl: imageUrl));
      if (err == null) {
        setState(() => _editing = null);
        _snack('Certificate updated', isSuccess: true);
      }
    } else {
      err = await FirebaseService.addCert(
          CertEntry(name: name, issuer: issuer, imageUrl: imageUrl));
      if (err == null) {
        _snack('Certificate added!${imageUrl != null ? ' (with image)' : ''}');
      }
    }
    if (err != null) _snack('Error: $err', isError: true);
    setState(() {
      _saving = false;
      _imgBytes = null;
      _imgFileName = null;
    });
    _nameCtrl.clear();
    _customCtrl.clear();
  }

  void _startEdit(CertEntry c) {
    setState(() {
      _editing = c;
      _issuer = ['MMCL', 'Coursera'].contains(c.issuer) ? c.issuer : 'New';
    });
    _nameCtrl.text = c.name;
    if (!['MMCL', 'Coursera'].contains(c.issuer)) _customCtrl.text = c.issuer;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _SectionTitle(
              title: _editing != null ? 'Edit Certificate' : 'Add Certificate',
              sub:
                  'Upload a JPG/PNG image of your certificate to make it viewable'),
          if (_editing != null)
            _EditingBanner(
                label: 'Editing: ${_editing!.name}',
                onCancel: () {
                  setState(() => _editing = null);
                  _nameCtrl.clear();
                  _customCtrl.clear();
                }),
          const SizedBox(height: 16),
          const _FieldLabel('Certificate Name'),
          _StyledTextField(
              controller: _nameCtrl, hint: 'e.g. Introduction to AI'),
          const SizedBox(height: 12),
          const _FieldLabel('Issuer / Section'),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['MMCL', 'Coursera', 'New']
                  .map((s) => _ChoiceChip(
                      label: s == 'New' ? '+ New Section' : s,
                      selected: _issuer == s,
                      onTap: () => setState(() => _issuer = s)))
                  .toList()),
          if (_issuer == 'New') ...[
            const SizedBox(height: 10),
            _StyledTextField(
                controller: _customCtrl, hint: 'Section name (e.g. Google)')
          ],
          const SizedBox(height: 14),
          const _FieldLabel('Certificate Image (Optional — JPG or PNG)'),
          Row(children: [
            Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: _imgBytes != null
                                    ? const Color(0xFF4ADE80)
                                    : AppTheme.border),
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              _imgBytes != null
                                  ? Icons.image_outlined
                                  : Icons.upload_file_outlined,
                              size: 15,
                              color: _imgBytes != null
                                  ? const Color(0xFF4ADE80)
                                  : AppTheme.grey),
                          const SizedBox(width: 7),
                          Text(
                              _imgBytes != null
                                  ? (_imgFileName ?? 'Image selected')
                                  : 'Choose Image (JPG / PNG)',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: _imgBytes != null
                                      ? const Color(0xFF4ADE80)
                                      : AppTheme.grey)),
                        ])))),
            if (_imgBytes != null) ...[
              const SizedBox(width: 8),
              IconButton(
                  onPressed: () => setState(() {
                        _imgBytes = null;
                        _imgFileName = null;
                      }),
                  icon: const Icon(Icons.close,
                      size: 16, color: AppTheme.greyDark))
            ],
            if (_editing?.hasImage == true && _imgBytes == null) ...[
              const SizedBox(width: 8),
              const Text('Current image kept',
                  style: TextStyle(fontSize: 11, color: Color(0xFF4ADE80)))
            ],
          ]),
          const SizedBox(height: 6),
          const Text(
              'Upload a photo or scan of your certificate. Stored in the dedicated portfolio-certs folder. Max 10MB.',
              style: TextStyle(fontSize: 11, color: AppTheme.greyDark)),
          const SizedBox(height: 20),
          _SaveButton(
              label:
                  _editing != null ? 'Update Certificate' : 'Add Certificate',
              loading: _saving,
              onTap: _saving ? null : _save),
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'All Certificates', sub: 'Tap the edit icon to modify'),
          const SizedBox(height: 16),
          StreamBuilder<List<CertEntry>>(
              stream: FirebaseService.certsStream(),
              builder: (_, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const _EmptyBox(label: 'No certificates yet');
                }
                return Column(
                    children: items
                        .map((c) => _EditableRow(
                              label: c.name,
                              sublabel:
                                  '${c.issuer}${c.hasImage ? '  ·  Has PDF' : ''}',
                              onEdit: () => _startEdit(c),
                              onDelete: () async {
                                final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => _ConfirmDialog(
                                            message: 'Remove "${c.name}"?')) ??
                                    false;
                                if (ok) {
                                  final removeError =
                                      await FirebaseService.removeCert(
                                          c.docId!);
                                  if (!mounted) {
                                    return;
                                  }
                                  if (removeError == null) {
                                    _snack('Entry removed', isSuccess: true);
                                  } else {
                                    _snack('Could not remove entry. Try again.',
                                        isError: true);
                                  }
                                }
                              },
                            ))
                        .toList());
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// PROJECTS TAB
// ═══════════════════════════════════════════════════════════════
class _ProjectsTab extends StatefulWidget {
  const _ProjectsTab();
  @override
  State<_ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<_ProjectsTab> {
  final _nameCtrl = TextEditingController(),
      _urlCtrl = TextEditingController(),
      _descCtrl = TextEditingController(),
      _tagsCtrl = TextEditingController();
  String _status = 'Live';
  ProjectEntry? _editing;

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  Future<void> _save() async {
    final name = _nameCtrl.text.trim(), url = _urlCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Enter a project name.', isError: true);
      return;
    }
    if (url.isEmpty) {
      _snack('Enter a project URL.', isError: true);
      return;
    }
    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final p = ProjectEntry(
        name: name,
        url: url,
        description: _descCtrl.text.trim(),
        status: _status,
        tags: tags);
    String? err;
    if (_editing != null) {
      err = await FirebaseService.updateProject(_editing!.docId!, p);
      if (err == null) {
        setState(() => _editing = null);
        _snack('Project updated', isSuccess: true);
      }
    } else {
      err = await FirebaseService.addProject(p);
      if (err == null) _snack('Project added', isSuccess: true);
    }
    if (err != null) {
      _snack('Error: $err', isError: true);
      return;
    }
    _nameCtrl.clear();
    _urlCtrl.clear();
    _descCtrl.clear();
    _tagsCtrl.clear();
  }

  void _startEdit(ProjectEntry p) {
    setState(() {
      _editing = p;
      _status = p.status;
    });
    _nameCtrl.text = p.name;
    _urlCtrl.text = p.url;
    _descCtrl.text = p.description;
    _tagsCtrl.text = p.tags.join(', ');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _urlCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _SectionTitle(
              title: _editing != null ? 'Edit Project' : 'Add Project',
              sub: 'Changes appear live on the Projects page'),
          if (_editing != null)
            _EditingBanner(
                label: 'Editing: ${_editing!.name}',
                onCancel: () {
                  setState(() => _editing = null);
                  _nameCtrl.clear();
                  _urlCtrl.clear();
                  _descCtrl.clear();
                  _tagsCtrl.clear();
                }),
          const SizedBox(height: 16),
          const _FieldLabel('Project Name'),
          _StyledTextField(controller: _nameCtrl, hint: 'My Project'),
          const SizedBox(height: 10),
          const _FieldLabel('URL'),
          _StyledTextField(controller: _urlCtrl, hint: 'https://...'),
          const SizedBox(height: 10),
          const _FieldLabel('Description'),
          _StyledTextField(
              controller: _descCtrl, hint: 'Short description', maxLines: 3),
          const SizedBox(height: 10),
          const _FieldLabel('Tags (comma-separated)'),
          _StyledTextField(
              controller: _tagsCtrl, hint: 'React, Vercel, Web App'),
          const SizedBox(height: 12),
          const _FieldLabel('Status'),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Live', 'In Progress', 'Archived']
                  .map((s) => _ChoiceChip(
                      label: s,
                      selected: _status == s,
                      onTap: () => setState(() => _status = s)))
                  .toList()),
          const SizedBox(height: 20),
          _SaveButton(
              label: _editing != null ? 'Update Project' : 'Add Project',
              onTap: _save),
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'All Projects', sub: 'Tap the edit icon to modify'),
          const SizedBox(height: 16),
          StreamBuilder<List<ProjectEntry>>(
              stream: FirebaseService.projectsStream(),
              builder: (_, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const _EmptyBox(label: 'No projects yet');
                }
                return Column(
                    children: items
                        .map((p) => _EditableRow(
                              label: p.name,
                              sublabel: p.url,
                              onEdit: () => _startEdit(p),
                              onDelete: () async {
                                final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => _ConfirmDialog(
                                            message: 'Remove "${p.name}"?')) ??
                                    false;
                                if (ok) {
                                  final removeError =
                                      await FirebaseService.removeProject(
                                          p.docId!);
                                  if (!mounted) {
                                    return;
                                  }
                                  if (removeError == null) {
                                    _snack('Entry removed', isSuccess: true);
                                  } else {
                                    _snack('Could not remove entry. Try again.',
                                        isError: true);
                                  }
                                }
                              },
                            ))
                        .toList());
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════
// DESIGNS TAB
// ═══════════════════════════════════════════════════════
class _DesignsTab extends StatefulWidget {
  const _DesignsTab();
  @override
  State<_DesignsTab> createState() => _DesignsTabState();
}

class _DesignsTabState extends State<_DesignsTab> {
  final _titleCtrl = TextEditingController();
  String _type = 'Presentation';
  Uint8List? _pickedBytes;
  String? _pickedName;
  bool _uploading = false;

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  Future<void> _pickFile() async {
    final allowed =
        _type == 'Presentation' ? ['pdf'] : ['pdf', 'jpg', 'jpeg', 'png'];
    final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: allowed,
        withData: true);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.bytes == null) {
      _snack('Unable to read the selected file.', isError: true);
      return;
    }
    if (file.size > 20 * 1024 * 1024) {
      _snack('File must be 20MB or smaller.', isError: true);
      return;
    }
    setState(() {
      _pickedBytes = file.bytes;
      _pickedName = file.name;
    });
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _snack('Enter a title.', isError: true);
      return;
    }
    if (_pickedBytes == null || _pickedName == null) {
      _snack('Pick a file first.', isError: true);
      return;
    }
    setState(() => _uploading = true);
    final mimeType = _pickedName!.toLowerCase().endsWith('.pdf')
        ? 'application/pdf'
        : 'image/jpeg';
    final res = await CloudinaryService.uploadDesignAsset(
      bytes: _pickedBytes!,
      fileName: _pickedName!,
      mimeType: mimeType,
    );
    if (!res.success || res.publicId == null || res.url == null) {
      setState(() => _uploading = false);
      _snack('Upload failed: ${res.error ?? 'Unknown error'}', isError: true);
      return;
    }
    final publicId = res.publicId!;
    final thumbnailUrl = mimeType == 'application/pdf'
        ? CloudinaryService.getPdfThumbnailUrl(publicId)
        : CloudinaryService.getThumbnailUrl(publicId);
    final pageCount = mimeType == 'application/pdf' ? (res.pages ?? 1) : 1;
    final entry = DesignEntry(
      title: title,
      type: _type,
      publicId: publicId,
      url: res.url!,
      thumbnailUrl: thumbnailUrl,
      pageCount: pageCount,
    );
    final err = await FirebaseService.addDesign(entry);
    setState(() {
      _uploading = false;
      if (err == null) {
        _titleCtrl.clear();
        _pickedBytes = null;
        _pickedName = null;
      }
    });
    if (err != null) {
      _snack('Error: $err', isError: true);
      return;
    }
    _snack('Design uploaded', isSuccess: true);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _SectionTitle(
              title: 'Upload Designs & Presentations',
              sub: 'Presentation = PDF only · Graphic = PDF or JPG/PNG'),
          const SizedBox(height: 16),
          const _FieldLabel('Title'),
          _StyledTextField(controller: _titleCtrl, hint: 'My Design Work'),
          const SizedBox(height: 10),
          const _FieldLabel('Type'),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Presentation', 'Graphic']
                  .map((s) => _ChoiceChip(
                      label: s,
                      selected: _type == s,
                      onTap: () => setState(() => _type = s)))
                  .toList()),
          const SizedBox(height: 16),
          const _FieldLabel('Asset'),
          _DropZone(onTap: _uploading ? null : _pickFile),
          if (_pickedName != null) ...[
            const SizedBox(height: 10),
            Text('Selected: $_pickedName',
                style: const TextStyle(color: AppTheme.greyDark)),
          ],
          const SizedBox(height: 20),
          _SaveButton(
              label: 'Upload Design',
              loading: _uploading,
              onTap: _uploading ? null : _save),
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'All Design Work',
              sub: 'Tap remove to delete any uploaded design'),
          const SizedBox(height: 16),
          StreamBuilder<List<DesignEntry>>(
              stream: FirebaseService.designsStream(),
              builder: (_, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const _EmptyBox(label: 'No designs yet');
                }
                return Column(
                    children: items
                        .map((d) => _EditableRow(
                              label: d.title,
                              sublabel:
                                  '${d.type} · ${d.pageCount} page${d.pageCount == 1 ? '' : 's'}',
                              onEdit: () {},
                              onDelete: () async {
                                final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => _ConfirmDialog(
                                            message: 'Remove "${d.title}"?')) ??
                                    false;
                                if (ok) {
                                  final removeError =
                                      await FirebaseService.removeDesign(
                                          d.docId!);
                                  if (!mounted) {
                                    return;
                                  }
                                  if (removeError == null) {
                                    _snack('Entry removed', isSuccess: true);
                                  } else {
                                    _snack('Could not remove entry. Try again.',
                                        isError: true);
                                  }
                                }
                              },
                            ))
                        .toList());
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// HOBBIES TAB
// ═══════════════════════════════════════════════════════════════
class _HobbiesTab extends StatefulWidget {
  const _HobbiesTab();
  @override
  State<_HobbiesTab> createState() => _HobbiesTabState();
}

class _HobbiesTabState extends State<_HobbiesTab> {
  final _nameCtrl = TextEditingController(),
      _descCtrl = TextEditingController();
  HobbyEntry? _editing;

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Semantics(
              liveRegion: true,
              child: Row(children: [
                Icon(
                    isError
                        ? Icons.error_outline
                        : isSuccess
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                    color: isError
                        ? PortfolioUx.error
                        : isSuccess
                            ? PortfolioUx.success
                            : PortfolioUx.information,
                    size: 20),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(msg,
                        style: const TextStyle(color: AppTheme.white)))
              ])),
          backgroundColor: AppTheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                  color:
                      isError ? const Color(0xFFFF5555) : AppTheme.border))));

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Enter a hobby name.', isError: true);
      return;
    }
    String? err;
    if (_editing != null) {
      err = await FirebaseService.updateHobby(
          _editing!.docId!,
          HobbyEntry(
              name: name, desc: _descCtrl.text.trim(), order: _editing!.order));
      if (err == null) {
        setState(() => _editing = null);
        _snack('Hobby updated', isSuccess: true);
      }
    } else {
      err = await FirebaseService.addHobby(
          HobbyEntry(name: name, desc: _descCtrl.text.trim()));
      if (err == null) _snack('Hobby added', isSuccess: true);
    }
    if (err != null) {
      _snack('Error: $err', isError: true);
      return;
    }
    _nameCtrl.clear();
    _descCtrl.clear();
  }

  void _startEdit(HobbyEntry h) {
    setState(() => _editing = h);
    _nameCtrl.text = h.name;
    _descCtrl.text = h.desc;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _SectionTitle(
              title: _editing != null ? 'Edit Hobby' : 'Add Hobby',
              sub: 'Changes appear live on the Hobbies page'),
          if (_editing != null)
            _EditingBanner(
                label: 'Editing: ${_editing!.name}',
                onCancel: () {
                  setState(() => _editing = null);
                  _nameCtrl.clear();
                  _descCtrl.clear();
                }),
          const SizedBox(height: 16),
          const _FieldLabel('Hobby Name'),
          _StyledTextField(controller: _nameCtrl, hint: 'e.g. Hiking'),
          const SizedBox(height: 10),
          const _FieldLabel('Description'),
          _StyledTextField(
              controller: _descCtrl, hint: 'Short description', maxLines: 3),
          const SizedBox(height: 20),
          _SaveButton(
              label: _editing != null ? 'Update Hobby' : 'Add Hobby',
              onTap: _save),
          const SizedBox(height: 40),
          const _SectionTitle(
              title: 'All Hobbies', sub: 'Tap the edit icon to modify'),
          const SizedBox(height: 16),
          StreamBuilder<List<HobbyEntry>>(
              stream: FirebaseService.hobbiesStream(),
              builder: (_, snap) {
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const _EmptyBox(label: 'No hobbies yet');
                }
                return Column(
                    children: items
                        .map((h) => _EditableRow(
                              label: h.name,
                              sublabel: h.desc,
                              onEdit: () => _startEdit(h),
                              onDelete: () async {
                                final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => _ConfirmDialog(
                                            message: 'Remove "${h.name}"?')) ??
                                    false;
                                if (ok) {
                                  final removeError =
                                      await FirebaseService.removeHobby(
                                          h.docId!);
                                  if (!mounted) {
                                    return;
                                  }
                                  if (removeError == null) {
                                    _snack('Entry removed', isSuccess: true);
                                  } else {
                                    _snack('Could not remove entry. Try again.',
                                        isError: true);
                                  }
                                }
                              },
                            ))
                        .toList());
              }),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// REVIEWS TAB
// ═══════════════════════════════════════════════════════════════
class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return StreamBuilder<List<ReviewEntry>>(
      stream: FirebaseService.reviewsStream(),
      builder: (_, snap) {
        final items = snap.data ?? [];
        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 20 : 32) +
              MediaQuery.paddingOf(context),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _SectionTitle(
                title: 'Manage Reviews',
                sub: 'Remove any review you do not want shown publicly'),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const _EmptyBox(label: 'No reviews yet')
            else
              ...items.map((r) => _EditableRow(
                    label: r.name,
                    sublabel: '${r.comment}  ·  ${r.rating}★',
                    onEdit: () {},
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => const _ConfirmDialog(
                                  message: 'Remove this review?')) ??
                          false;
                      if (ok) await FirebaseService.removeReview(r.docId!);
                    },
                  )),
            const SizedBox(height: 60),
          ]),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// FAQS TAB
// ═══════════════════════════════════════════════════════════════
class _FaqsTab extends StatefulWidget {
  const _FaqsTab();

  @override
  State<_FaqsTab> createState() => _FaqsTabState();
}

class _FaqsTabState extends State<_FaqsTab> {
  final _questionCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  final _orderCtrl = TextEditingController(text: '99');
  final _categoryCtrl = TextEditingController(text: 'General');
  late final Stream<List<FaqEntry>> _faqs = FirebaseService.faqsStream();
  final _searchCtrl = TextEditingController();
  FaqEntry? _editing;
  String _filter = '';
  bool _busy = false;
  final _formKey = GlobalKey<FormState>();
  final _editorKey = GlobalKey();

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Semantics(liveRegion: true, child: Text(message)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? const Color(0xFF982A32) : AppTheme.surface,
    ));
  }

  void _reset() {
    _editing = null;
    _questionCtrl.clear();
    _answerCtrl.clear();
    _orderCtrl.text = '99';
    _categoryCtrl.text = 'General';
  }

  Future<void> _save(List<FaqEntry> items) async {
    if (_busy || !_formKey.currentState!.validate()) {
      return;
    }
    final entered = FaqEntry.normalizeCategory(_categoryCtrl.text);
    final matching = faqCategoryNames(items)
        .where((name) => name.toLowerCase() == entered.toLowerCase());
    final category = matching.isEmpty ? entered : matching.first;
    final entry = FaqEntry(
      question: _questionCtrl.text.trim(),
      answer: _answerCtrl.text.trim(),
      order: int.parse(_orderCtrl.text.trim()),
      category: category,
    );
    final id = _editing?.docId;
    setState(() => _busy = true);
    String? error;
    try {
      error = id == null
          ? await FirebaseService.addFaq(entry)
          : await FirebaseService.updateFaq(id, entry);
    } catch (_) {
      error = 'Save failed';
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (error == null) {
        _reset();
      }
    });
    _snack(
        error == null
            ? (id == null ? 'FAQ added' : 'FAQ updated')
            : 'Could not save FAQ. Check your connection and permissions, then retry.',
        error: error != null);
  }

  void _startEdit(FaqEntry entry) {
    if (_busy) {
      return;
    }
    setState(() {
      _editing = entry;
      _questionCtrl.text = entry.question;
      _answerCtrl.text = entry.answer;
      _orderCtrl.text = entry.order.toString();
      _categoryCtrl.text = entry.category;
    });
    final editor = _editorKey.currentContext;
    if (editor != null) {
      Scrollable.ensureVisible(editor, duration: Duration.zero);
    }
  }

  Future<void> _remove(FaqEntry entry) async {
    if (_busy || entry.docId == null) {
      return;
    }
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
              title: const Text('Remove FAQ?'),
              content: Text(
                  'This removes “${entry.question}” from the public website.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: const Text('Cancel')),
                FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB4232C),
                        foregroundColor: Colors.white),
                    onPressed: () => Navigator.pop(dialog, true),
                    child: const Text('Remove FAQ')),
              ],
            ));
    if (!mounted) {
      return;
    }
    if (confirmed != true) {
      setState(() => _busy = false);
      return;
    }
    String? error;
    try {
      error = await FirebaseService.removeFaq(entry.docId!);
    } catch (_) {
      error = 'Remove failed';
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (error == null && _editing?.docId == entry.docId) {
        _reset();
      }
    });
    _snack(error == null ? 'FAQ removed' : 'Could not remove FAQ. Try again.',
        error: error != null);
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _answerCtrl.dispose();
    _orderCtrl.dispose();
    _categoryCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label,
          {int lines = 1,
          int? limit,
          String? Function(String?)? validator,
          TextInputType? keyboard}) =>
      TextFormField(
        controller: controller,
        enabled: !_busy,
        maxLines: lines,
        maxLength: limit,
        keyboardType: keyboard,
        validator: validator,
        decoration:
            InputDecoration(labelText: label, alignLabelWithHint: lines > 1),
      );

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 1024;
    return StreamBuilder<List<FaqEntry>>(
      stream: _faqs,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
              child: Text('Could not load FAQs. Reopen this tab to retry.'));
        }
        if (!snapshot.hasData) {
          return const PageSkeleton();
        }
        final items = snapshot.data!;
        final categories = faqCategoryNames(items);
        final visible = filterFaqs(items,
            category: categories.contains(_filter) ? _filter : '',
            query: _searchCtrl.text);
        return SingleChildScrollView(
          padding:
              EdgeInsets.all(compact ? 20 : 32) + MediaQuery.paddingOf(context),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _SectionTitle(
                title: _editing == null ? 'Add FAQ' : 'Edit FAQ',
                sub: 'Choose an existing category or type a new one.'),
            const SizedBox(height: 16),
            Form(
                key: _formKey,
                child: Column(
                    key: _editorKey,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field(_categoryCtrl, 'Category',
                          limit: 60,
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? 'Enter a category name'
                              : null),
                      const SizedBox(height: 8),
                      if (categories.isNotEmpty) ...[
                        const Text('Existing categories',
                            style: TextStyle(color: AppTheme.grey)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final category in categories)
                            ActionChip(
                                label: Text(category),
                                onPressed: _busy
                                    ? null
                                    : () => setState(
                                        () => _categoryCtrl.text = category)),
                        ]),
                        const SizedBox(height: 8),
                      ],
                      const Text(
                          'New categories appear when their first FAQ is saved.',
                          style: TextStyle(color: AppTheme.grey)),
                      const SizedBox(height: 24),
                      _field(_questionCtrl, 'Question',
                          lines: 2,
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? 'Enter a question'
                              : null),
                      const SizedBox(height: 24),
                      _field(_answerCtrl, 'Answer',
                          lines: 5,
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? 'Enter an answer'
                              : null),
                      const SizedBox(height: 24),
                      _field(_orderCtrl, 'Order',
                          keyboard: TextInputType.number,
                          validator: (value) =>
                              int.tryParse((value ?? '').trim()) == null
                                  ? 'Enter a whole number'
                                  : null),
                      const SizedBox(height: 8),
                      const Text('Lower numbers appear first.',
                          style: TextStyle(color: AppTheme.grey)),
                      const SizedBox(height: 24),
                      Wrap(spacing: 12, runSpacing: 8, children: [
                        FilledButton(
                            onPressed: _busy ? null : () => _save(items),
                            child: Text(_busy
                                ? 'Working…'
                                : _editing == null
                                    ? 'Add FAQ'
                                    : 'Save changes')),
                        if (_editing != null)
                          OutlinedButton(
                              onPressed: _busy ? null : () => setState(_reset),
                              child: const Text('Cancel')),
                      ]),
                    ])),
            const SizedBox(height: 40),
            _SectionTitle(
                title: 'All FAQs',
                sub:
                    '${items.length} questions · ${categories.length} categories'),
            const SizedBox(height: 16),
            TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                    labelText: 'Search FAQs', prefixIcon: Icon(Icons.search))),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(
                  label: const Text('All'),
                  selected: _filter.isEmpty || !categories.contains(_filter),
                  onSelected: (_) => setState(() => _filter = '')),
              for (final category in categories)
                ChoiceChip(
                    label: Text(category),
                    selected: _filter == category,
                    onSelected: (_) => setState(() => _filter = category)),
            ]),
            const SizedBox(height: 16),
            if (visible.isEmpty) const _EmptyBox(label: 'No matching FAQs'),
            for (final entry in visible)
              _EditableRow(
                  label: entry.question,
                  sublabel: '${entry.category} · ${entry.answer}',
                  onEdit: () => _startEdit(entry),
                  onDelete: () => _remove(entry)),
            const SizedBox(height: 60),
          ]),
        );
      },
    );
  }
}

// CONTACT TAB
class _ContactTab extends StatefulWidget {
  const _ContactTab();
  @override
  State<_ContactTab> createState() => _ContactTabState();
}

class _ContactTabState extends State<_ContactTab> {
  final _emailCtrl = TextEditingController(),
      _phoneCtrl = TextEditingController(),
      _addressCtrl = TextEditingController(),
      _igCtrl = TextEditingController(),
      _fbCtrl = TextEditingController();
  bool _loaded = false, _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final c = await FirebaseService.contactStream()
          .first
          .timeout(const Duration(seconds: 6), onTimeout: () => ContactData());
      if (!mounted) return;
      _emailCtrl.text = c.email;
      _phoneCtrl.text = c.phone;
      _addressCtrl.text = c.address;
      _igCtrl.text = c.instagram;
      _fbCtrl.text = c.facebook;
    } catch (_) {
      if (!mounted) return;
      final c = ContactData();
      _emailCtrl.text = c.email;
      _phoneCtrl.text = c.phone;
      _addressCtrl.text = c.address;
      _igCtrl.text = c.instagram;
      _fbCtrl.text = c.facebook;
    }
    setState(() => _loaded = true);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final err = await FirebaseService.updateContact(ContactData(
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        instagram: _igCtrl.text.trim(),
        facebook: _fbCtrl.text.trim()));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(err != null ? 'Error: $err' : 'Contact info saved!',
            style: const TextStyle(color: AppTheme.white)),
        backgroundColor: AppTheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
                color:
                    err != null ? const Color(0xFFFF5555) : AppTheme.border))));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _igCtrl.dispose();
    _fbCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    if (!_loaded) {
      return const Center(
          child:
              CircularProgressIndicator(color: AppTheme.white, strokeWidth: 1));
    }
    return SingleChildScrollView(
        padding:
            EdgeInsets.all(isMobile ? 20 : 32) + MediaQuery.paddingOf(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _SectionTitle(
              title: 'Update Contact Info',
              sub: 'Changes apply live on the Contact page'),
          const SizedBox(height: 24),
          const _FieldLabel('Email'),
          _StyledTextField(controller: _emailCtrl, hint: 'your@email.com'),
          const SizedBox(height: 12),
          const _FieldLabel('Phone'),
          _StyledTextField(controller: _phoneCtrl, hint: '09XXXXXXXXX'),
          const SizedBox(height: 12),
          const _FieldLabel('Address'),
          _StyledTextField(
              controller: _addressCtrl, hint: 'City, Province, Country'),
          const SizedBox(height: 12),
          const _FieldLabel('Instagram URL'),
          _StyledTextField(
              controller: _igCtrl, hint: 'https://instagram.com/...'),
          const SizedBox(height: 12),
          const _FieldLabel('Facebook URL'),
          _StyledTextField(
              controller: _fbCtrl, hint: 'https://facebook.com/...'),
          const SizedBox(height: 24),
          _SaveButton(
              label: 'Save Changes',
              loading: _saving,
              onTap: _saving ? null : _save),
          const SizedBox(height: 60),
        ]));
  }
}

// ═══════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════
class _SectionTitle extends StatelessWidget {
  final String title, sub;
  const _SectionTitle({required this.title, required this.sub});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.white)),
        const SizedBox(height: 3),
        Text(sub,
            style: const TextStyle(fontSize: 12, color: AppTheme.greyDark)),
      ]);
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.grey,
              letterSpacing: .3)));
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _StyledTextField(
      {required this.controller, required this.hint, this.maxLines = 1});
  @override
  Widget build(BuildContext context) => TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppTheme.white, fontSize: 16),
      decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppTheme.greyDark),
          filled: true,
          fillColor: AppTheme.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: PortfolioUx.fieldBorder)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: PortfolioUx.fieldBorder)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.accent, width: 2))));
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceChip(
      {required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
      color: selected ? AppTheme.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                  border: Border.all(
                      color: selected ? AppTheme.accent : AppTheme.border),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? AppTheme.black : AppTheme.grey)))));
}

class _SaveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  const _SaveButton(
      {required this.label, required this.onTap, this.loading = false});
  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: loading ? null : onTap,
        icon: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 1.5))
            : const Icon(Icons.check, size: 18),
        label: Text(loading ? 'Saving…' : label),
      );
}

class _EditingBanner extends StatelessWidget {
  final String label;
  final VoidCallback onCancel;
  const _EditingBanner({required this.label, required this.onCancel});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
            color: const Color(0xFFFBBF24).withValues(alpha: 0.1),
            border: Border.all(
                color: const Color(0xFFFBBF24).withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const Icon(Icons.edit_outlined, size: 14, color: Color(0xFFFBBF24)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFFFBBF24)))),
          Material(
              color: Colors.transparent,
              child: InkWell(
                  onTap: onCancel,
                  child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Text('Cancel',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFFBBF24),
                              decoration: TextDecoration.underline))))),
        ]),
      );
}

class _EditableRow extends StatelessWidget {
  final String label, sublabel;
  final VoidCallback onEdit, onDelete;
  const _EditableRow(
      {required this.label,
      required this.sublabel,
      required this.onEdit,
      required this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.white,
                        fontWeight: FontWeight.w500)),
                Text(sublabel,
                    style:
                        const TextStyle(fontSize: 11, color: AppTheme.greyDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ])),
          Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.edit_outlined,
                          size: 14, color: AppTheme.grey)))),
          const SizedBox(width: 4),
          Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.border),
                          borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.delete_outline,
                          size: 14, color: Color(0xFFFF5555))))),
        ]),
      );
}

class _EmptyBox extends StatelessWidget {
  final String label;
  const _EmptyBox({required this.label});
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(14)),
      child: Center(
          child: Text(label,
              style: const TextStyle(fontSize: 13, color: AppTheme.greyDark))));
}

class _ConfirmDialog extends StatelessWidget {
  final String message;
  const _ConfirmDialog({required this.message});
  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.border)),
        icon: const Icon(Icons.warning_amber_rounded, color: PortfolioUx.error),
        title: Text(message),
        content: const Text(
            'This removes the selected entry. Check your selection before continuing.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              style: PortfolioUx.destructiveStyle(),
              onPressed: () => Navigator.pop(context, true),
              child: Text(message.startsWith('Delete')
                  ? 'Delete message'
                  : 'Remove entry')),
        ],
      );
}

class _ManagePhotoCard extends StatefulWidget {
  final PhotoEntry photo;
  final VoidCallback onDelete;
  const _ManagePhotoCard({required this.photo, required this.onDelete});
  @override
  State<_ManagePhotoCard> createState() => _ManagePhotoCardState();
}

class _ManagePhotoCardState extends State<_ManagePhotoCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(fit: StackFit.expand, children: [
            CachedNetworkImage(
                imageUrl: widget.photo.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                    color: AppTheme.surface,
                    child: const Center(
                        child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 1, color: AppTheme.greyDark)))),
                errorWidget: (_, __, ___) => Container(
                    color: AppTheme.surface,
                    child: const Icon(Icons.broken_image_outlined,
                        color: AppTheme.greyDark))),
            AnimatedOpacity(
                opacity: _hovered ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    child: Center(
                        child: Material(
                            color:
                                const Color(0xFFFF5555).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                                onTap: widget.onDelete,
                                borderRadius: BorderRadius.circular(10),
                                child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.delete_outline,
                                              color: Colors.white, size: 13),
                                          SizedBox(width: 4),
                                          Text('Remove',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600)),
                                        ]))))))),
          ])));
}

class _DropZone extends StatefulWidget {
  final VoidCallback? onTap;
  const _DropZone({this.onTap});
  @override
  State<_DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<_DropZone> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                  color: _hovered ? AppTheme.surface : AppTheme.black,
                  border: Border.all(
                      color: _hovered ? AppTheme.greyDark : AppTheme.border),
                  borderRadius: BorderRadius.circular(14)),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_upload_outlined,
                        size: 32,
                        color: _hovered ? AppTheme.white : AppTheme.greyDark),
                    const SizedBox(height: 12),
                    Text(
                        widget.onTap == null
                            ? 'Uploading…'
                            : 'Click to select photos',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _hovered ? AppTheme.white : AppTheme.grey)),
                    const SizedBox(height: 4),
                    const Text('Up to 10 photos',
                        style:
                            TextStyle(fontSize: 11, color: AppTheme.greyDark)),
                  ]))));
}

enum _UStatus { pending, uploading, done, error }

class _UploadTask {
  final String name;
  final Uint8List bytes;
  final _UStatus status;
  final String? error;
  const _UploadTask(
      {required this.name,
      required this.bytes,
      this.status = _UStatus.pending,
      this.error});
  _UploadTask copyWith({_UStatus? status, String? error}) => _UploadTask(
      name: name,
      bytes: bytes,
      status: status ?? this.status,
      error: error ?? this.error);
}

class _UploadRow extends StatelessWidget {
  final _UploadTask task;
  final int index;
  const _UploadRow({required this.task, required this.index});
  @override
  Widget build(BuildContext context) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            SizedBox(
                width: 20,
                height: 20,
                child: switch (task.status) {
                  _UStatus.pending => const Icon(Icons.schedule,
                      size: 15, color: AppTheme.greyDark),
                  _UStatus.uploading => const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                          strokeWidth: 1.5, color: AppTheme.white)),
                  _UStatus.done => const Icon(Icons.check_circle_outline,
                      size: 15, color: Color(0xFF4ADE80)),
                  _UStatus.error => const Icon(Icons.error_outline,
                      size: 15, color: Color(0xFFFF5555)),
                }),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(task.name,
                      style:
                          const TextStyle(fontSize: 13, color: AppTheme.white),
                      overflow: TextOverflow.ellipsis),
                  if (task.error != null)
                    Text(task.error!,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFFFF5555))),
                ])),
            Text('${(task.bytes.length / 1024 / 1024).toStringAsFixed(1)} MB',
                style: const TextStyle(fontSize: 11, color: AppTheme.greyDark)),
          ]))
      .animate()
      .fadeIn(delay: Duration(milliseconds: 50 * index), duration: 300.ms);
}

// ═══════════════════════════════════════════════════════════════
// MESSAGES TAB
// ═══════════════════════════════════════════════════════════════
// Retained for future inbox integration.
// ignore: unused_element
class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    return StreamBuilder<List<MessageEntry>>(
      stream: FirebaseService.messagesStream(),
      builder: (context, snap) {
        final messages = snap.data ?? [];
        final unread = messages.where((m) => !m.read).length;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 20 : 32) +
              MediaQuery.paddingOf(context),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const _SectionTitle(
                title: 'Inbox',
                sub: 'Messages sent via the contact form',
              ),
              if (unread > 0) ...[
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFF4ADE80).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '$unread new',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4ADE80),
                        letterSpacing: 0.5),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 24),
            if (snap.connectionState == ConnectionState.waiting)
              const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.white, strokeWidth: 1))
            else if (messages.isEmpty)
              const _EmptyBox(
                  label:
                      'No messages yet — they\'ll appear here when someone contacts you.')
            else
              ...messages
                  .map((m) => _MessageCard(message: m, context: context)),
            const SizedBox(height: 60),
          ]),
        );
      },
    );
  }
}

class _MessageCard extends StatefulWidget {
  final MessageEntry message;
  final BuildContext context;
  const _MessageCard({required this.message, required this.context});

  @override
  State<_MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<_MessageCard> {
  bool _expanded = false;

  String _timeAgo(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final isUnread = !m.read;

    return GestureDetector(
      onTap: () async {
        setState(() => _expanded = !_expanded);
        if (isUnread && m.docId != null) {
          await FirebaseService.markMessageRead(m.docId!);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isUnread ? AppTheme.surface : AppTheme.black,
          border: Border.all(
            color: isUnread ? AppTheme.greyDark : AppTheme.border,
            width: isUnread ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              // Unread dot
              if (isUnread)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: const BoxDecoration(
                      color: Color(0xFF4ADE80), shape: BoxShape.circle),
                ),
              // Avatar circle
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                    color: AppTheme.border, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    m.name.isNotEmpty ? m.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Text(m.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.white,
                          )),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: AppTheme.border,
                            borderRadius: BorderRadius.circular(2)),
                        child: Text(m.service,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.grey,
                                letterSpacing: 0.3)),
                      ),
                    ]),
                    const SizedBox(height: 2),
                    Text(m.email,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.greyDark)),
                  ])),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(_timeAgo(m.sentAt),
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.greyDark)),
                const SizedBox(height: 4),
                Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 16,
                    color: AppTheme.greyDark),
              ]),
            ]),
          ),

          // Message preview (collapsed)
          if (!_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(m.message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 13, color: AppTheme.greyDark)),
            ),

          // Expanded message
          if (_expanded) ...[
            const Divider(color: AppTheme.border, height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.message,
                        style: const TextStyle(
                            fontSize: 14, color: AppTheme.grey, height: 1.7)),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      // Reply by email
                      Material(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: () async {
                              final uri = Uri(
                                  scheme: 'mailto',
                                  path: m.email,
                                  queryParameters: {
                                    'subject': 'Re: Your message via portfolio'
                                  });
                              await launchUrl(uri);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.reply_outlined,
                                          size: 14, color: AppTheme.black),
                                      SizedBox(width: 6),
                                      Text('Reply',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.black)),
                                    ])),
                          )),
                      const SizedBox(width: 8),
                      // Delete
                      Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: () async {
                              final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => const _ConfirmDialog(
                                          message: 'Delete this message?')) ??
                                  false;
                              if (ok && m.docId != null) {
                                await FirebaseService.deleteMessage(m.docId!);
                              }
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppTheme.border),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.delete_outline,
                                  size: 14, color: Color(0xFFFF5555)),
                            ),
                          )),
                    ]),
                  ]),
            ),
          ],
        ]),
      ),
    );
  }
}
