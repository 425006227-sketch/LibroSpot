import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  runApp(const LibroSpotApp());
}

const kTeal = Color(0xFF0B5D5B);
const kAmber = Color(0xFFF5B301);
const kInk = Color(0xFF1F2933);
const kMuted = Color(0xFF52606D);
const kSurface = Color(0xFFF4F7F7);
const kLine = Color(0xFFD9E2E2);
const kGood = Color(0xFF1B7F3B);
const kWarn = Color(0xFF8A5A00);
const kBad = Color(0xFFB3261E);
const kNoteBg = Color(0xFFFFF4D6);
const kBody14 = TextStyle(fontSize: 14);

class LibroSpotApp extends StatelessWidget {
  const LibroSpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LibroSpot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kTeal)
            .copyWith(primary: kTeal),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: kTeal,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final user = app.currentUser;
      if (user != null) return AppShell(role: user.role);
      return const EntryFlowPage();
    });
  }
}

class EntryFlowPage extends StatefulWidget {
  const EntryFlowPage({super.key});

  @override
  State<EntryFlowPage> createState() => _EntryFlowPageState();
}

class _EntryFlowPageState extends State<EntryFlowPage> {
  bool _showSplash = true;
  bool _showOnboarding = true;

  void _finishSplash() {
    if (!mounted) return;
    setState(() => _showSplash = false);
  }

  void _finishOnboarding() {
    if (!mounted) return;
    setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: _showSplash
          ? SplashPage(key: const ValueKey('splash'), onComplete: _finishSplash)
          : _showOnboarding
          ? WelcomeOnboardingPage(
              key: const ValueKey('onboarding'),
              onDone: _finishOnboarding,
            )
          : LoginPage(key: const ValueKey('login')),
    );
  }
}

class SplashPage extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashPage({super.key, required this.onComplete});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _ctrl,
    curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.82, end: 1.0)
      .animate(
        CurvedAnimation(
          parent: _ctrl,
          curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
        ),
      );
  late final Animation<double> _float = Tween<double>(
    begin: -6.0,
    end: 6.0,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOutSine));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl.repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 1900), widget.onComplete);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTeal,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _float.value),
                  child: Transform.scale(scale: _scale.value, child: child),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(28),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withAlpha(70),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      size: 54,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'LibroSpot',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Find your spot. Find your book.',
                    style: TextStyle(fontSize: 15, color: Colors.white70),
                  ),
                  const SizedBox(height: 28),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(kAmber),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  final IconData icon;
  final String badge;
  final String title;
  final String subtitle;
  final Color accentColor;

  const _OnboardingSlideData({
    required this.icon,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });
}

class WelcomeOnboardingPage extends StatefulWidget {
  final VoidCallback onDone;

  const WelcomeOnboardingPage({super.key, required this.onDone});

  @override
  State<WelcomeOnboardingPage> createState() => _WelcomeOnboardingPageState();
}

class _WelcomeOnboardingPageState extends State<WelcomeOnboardingPage>
    with SingleTickerProviderStateMixin {
  static const _slides = [
    _OnboardingSlideData(
      icon: Icons.event_seat_rounded,
      badge: 'Live Crowd & Seats',
      title: 'Welcome to LibroSpot',
      subtitle: 'Check real-time library crowd levels and available seats across zones before heading in.',
      accentColor: kTeal,
    ),
    _OnboardingSlideData(
      icon: Icons.auto_stories_rounded,
      badge: 'Books & Front-Desk PCs',
      title: 'Request Books & Check PCs',
      subtitle: 'Browse book shelves, submit borrow requests, and see live computer availability at a glance.',
      accentColor: kTeal,
    ),
    _OnboardingSlideData(
      icon: Icons.meeting_room_rounded,
      badge: 'Study Room Appointments',
      title: 'Reserve Your Study Room',
      subtitle: 'Book meeting, group study, or quiet rooms with clear schedules and quick status updates.',
      accentColor: kTeal,
    ),
  ];

  final PageController _pageCtrl = PageController();
  late final AnimationController _bobCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);
  late final Animation<double> _bobAnim = Tween<double>(
    begin: -5.0,
    end: 5.0,
  ).animate(CurvedAnimation(parent: _bobCtrl, curve: Curves.easeInOutSine));

  int _pageIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _bobCtrl.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_pageIndex < _slides.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book_rounded, color: kTeal, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'LibroSpot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kTeal,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onDone,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: kMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _pageIndex = idx),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return AnimatedBuilder(
                      animation: _pageCtrl,
                      builder: (context, child) {
                        double pageOffset = index.toDouble();
                        if (_pageCtrl.hasClients &&
                            _pageCtrl.position.haveDimensions) {
                          pageOffset = _pageCtrl.page ?? _pageIndex.toDouble();
                        }
                        final delta = (pageOffset - index).abs().clamp(
                          0.0,
                          1.0,
                        );
                        final scale = 1.0 - (delta * 0.06);
                        final opacity = 1.0 - (delta * 0.35);
                        return Opacity(
                          opacity: opacity,
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _bobCtrl,
                              builder: (context, hero) {
                                return Transform.translate(
                                  offset: Offset(0, _bobAnim.value),
                                  child: hero,
                                );
                              },
                              child: Container(
                                width: 156,
                                height: 156,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD6ECEB),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: kTeal.withAlpha(45),
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  slide.icon,
                                  size: 74,
                                  color: slide.accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: kSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: kLine),
                              ),
                              child: Text(
                                slide.badge,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: kTeal,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: kInk,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: kMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _pageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? kTeal : const Color(0xFFC6D4D3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _goNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: kTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      isLast ? 'Get Started' : 'Next',
                      key: ValueKey<bool>(isLast),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Observe extends StatelessWidget {
  final WidgetBuilder builder;
  const Observe(this.builder, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) => builder(ctx),
    );
  }
}

enum Role { student, admin }

class AppUser {
  final String name;
  final String email;
  final String password;
  final String studentId;
  final Role role;

  const AppUser(
    this.name,
    this.email,
    this.password,
    this.studentId,
    this.role,
  );
}

class Book {
  final String id;
  String title;
  String author;
  String subject;
  String shelf;
  int copies;
  int borrowedOut;

  Book(
    this.id,
    this.title,
    this.author,
    this.subject,
    this.shelf,
    this.copies, {
    this.borrowedOut = 0,
  });
}

enum RequestStatus { pending, approved, declined, cancelled, returned }

class BookRequest {
  final String id;
  final String bookId;
  final String studentEmail;
  final DateTime createdAt;
  RequestStatus status;
  String? cancelReason;

  BookRequest(
    this.id,
    this.bookId,
    this.studentEmail,
    this.createdAt,
    this.status, {
    this.cancelReason,
  });
}

class Pc {
  final int number;
  bool available;
  String? assignedTo;
  String? assignedEmail;

  Pc(this.number, {this.available = true, this.assignedTo, this.assignedEmail});

  String get label => 'PC-${number.toString().padLeft(2, '0')}';
}

enum RoomType { meeting, group, quiet }

class RoomInfo {
  final String id;
  final String name;
  final RoomType type;
  final int capacity;
  final String description;

  const RoomInfo(
    this.id,
    this.name,
    this.type,
    this.capacity,
    this.description,
  );
}

enum RoomBookingStatus {
  pendingApproval,
  approved,
  cancelPending,
  cancelled,
  declined,
}

class Appointment {
  final String id;
  final String roomId;
  final String studentEmail;
  final DateTime start;
  final int hours;
  final int people;
  RoomBookingStatus status;
  String? cancelReason;

  Appointment(
    this.id,
    this.roomId,
    this.studentEmail,
    this.start,
    this.hours,
    this.people, {
    this.status = RoomBookingStatus.pendingApproval,
    this.cancelReason,
  });

  DateTime get end => start.add(Duration(hours: hours));

  bool get blocksSchedule =>
      status == RoomBookingStatus.pendingApproval ||
      status == RoomBookingStatus.approved ||
      status == RoomBookingStatus.cancelPending;
}

class Announcement {
  final String id;
  final String text;
  final DateTime time;

  Announcement(this.id, this.text, this.time);
}

class AppNotification {
  final String toEmail;
  final String text;
  final DateTime time;
  final IconData icon;

  AppNotification(this.toEmail, this.text, this.time, this.icon);
}

class Activity {
  final String email;
  final String text;
  final DateTime time;
  final IconData icon;

  Activity(this.email, this.text, this.time, this.icon);
}

class SeatZone {
  final String name;
  final int total;
  int occupied;

  SeatZone(this.name, this.total, this.occupied);

  int get available => total - occupied;
  bool get isFull => available <= 0;
}

class CrowdInfo {
  final String label;
  final IconData icon;
  final Color color;

  const CrowdInfo(this.label, this.icon, this.color);
}

final app = AppState();

class AppState extends ChangeNotifier {
  static const int cancelLimit = 3;
  static const int maxRoomHours = 3;
  static const int openHour = 8;
  static const int closeHour = 18;

  AppUser? currentUser;
  int _idCounter = 100;
  String _nextId() => '${_idCounter++}';

  final List<AppUser> users = [];

  List<Book> books = [
    Book(
      'b1',
      'Introduction to Algorithms',
      'Cormen, Leiserson, Rivest, Stein',
      'Computer Science',
      'Shelf A-02',
      3,
    ),
    Book(
      'b2',
      'Clean Code',
      'Robert C. Martin',
      'Programming',
      'Shelf A-05',
      1,
      borrowedOut: 1,
    ),
    Book(
      'b3',
      'Database System Concepts',
      'Silberschatz, Korth, Sudarshan',
      'Databases',
      'Shelf B-01',
      2,
    ),
    Book(
      'b4',
      'Computer Networking: A Top-Down Approach',
      'Kurose and Ross',
      'Networking',
      'Shelf B-04',
      2,
    ),
    Book(
      'b5',
      'Software Engineering',
      'Ian Sommerville',
      'Software Engineering',
      'Shelf C-03',
      2,
    ),
    Book(
      'b6',
      'The Design of Everyday Things',
      'Don Norman',
      'UI/UX',
      'Shelf C-07',
      1,
    ),
    Book(
      'b7',
      'Operating System Concepts',
      'Silberschatz, Galvin, Gagne',
      'Computer Science',
      'Shelf A-08',
      2,
    ),
    Book(
      'b8',
      'Discrete Mathematics',
      'Kenneth Rosen',
      'Mathematics',
      'Shelf D-02',
      3,
    ),
  ];

  final List<RoomInfo> rooms = const [
    RoomInfo(
      'r1',
      'Room 1',
      RoomType.meeting,
      8,
      'Meeting room with a table, TV screen, and whiteboard.',
    ),
    RoomInfo(
      'r2',
      'Room 2',
      RoomType.meeting,
      8,
      'Meeting room with a table and whiteboard.',
    ),
    RoomInfo(
      'r3',
      'Room 3',
      RoomType.group,
      6,
      'Group study room for projects and reviews.',
    ),
    RoomInfo(
      'r4',
      'Room 4',
      RoomType.group,
      6,
      'Group study room with a whiteboard.',
    ),
    RoomInfo(
      'r5',
      'Room 5',
      RoomType.quiet,
      4,
      'Quiet room for silent individual or small-group study.',
    ),
  ];

  final List<SeatZone> zones = [
    SeatZone('Quiet Zone', 30, 14),
    SeatZone('Group Tables', 40, 24),
    SeatZone('Reading Area', 30, 20),
  ];

  List<Pc> pcs = List.generate(15, (i) => Pc(i + 1));
  final List<BookRequest> requests = [];
  final List<Appointment> appointments = [];
  final List<Announcement> announcements = [];
  final List<AppNotification> notifications = [];
  final List<Activity> activities = [];

  Future<void> init() async {
    _seed();
    notifyListeners();
  }

  void _commit() {
    notifyListeners();
  }

  void _seed() {
    if (users.isEmpty) {
      users.addAll([
        const AppUser(
          'Library Admin',
          'admin@admin.edu.ph',
          'Admin123',
          'ADMIN',
          Role.admin,
        ),
        const AppUser(
          'Sample Student',
          'student@ntc.edu.ph',
          'Student123',
          '20241001',
          Role.student,
        ),
      ]);
    }
    if (announcements.isEmpty) {
      announcements.add(
        Announcement(
          _nextId(),
          'Welcome to LibroSpot! Library hours are 8:00 AM to 6:00 PM, Monday to Saturday.',
          DateTime.now(),
        ),
      );
    }
  }

  String? login(Role role, String email, String password) {
    final e = email.trim().toLowerCase();
    final matches = users.where((u) => u.email == e && u.role == role);
    if (matches.isEmpty) {
      return role == Role.student
          ? 'No student account was found with that email.'
          : 'No admin account was found with that email.';
    }
    if (matches.first.password != password) {
      return 'Incorrect password. Please try again.';
    }
    currentUser = matches.first;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  String? register({
    required Role role,
    required String name,
    required String email,
    required String studentId,
    required String password,
  }) {
    final n = name.trim();
    final e = email.trim().toLowerCase();
    final sid = studentId.trim();

    if (n.isEmpty) return 'Enter your full name.';
    final emailErr = validateEmailAddress(e, role);
    if (emailErr != null) return emailErr;
    final passErr = validateStrongPassword(password);
    if (passErr != null) return passErr;

    if (role == Role.student) {
      final idErr = validateStudentId(sid);
      if (idErr != null) return idErr;
      if (users.any((u) => u.role == Role.student && u.studentId == sid)) {
        return 'That student ID is already registered.';
      }
    }

    if (users.any((u) => u.email == e)) {
      return 'An account with this email already exists.';
    }

    users.add(
      AppUser(n, e, password, role == Role.admin ? 'ADMIN' : sid, role),
    );
    _commit();
    return null;
  }

  List<AppUser> get students =>
      users.where((u) => u.role == Role.student).toList();

  AppUser userByEmail(String email) => users.firstWhere(
    (u) => u.email == email,
    orElse: () => AppUser(email, email, '', '', Role.student),
  );

  int get totalSeats => zones.fold(0, (sum, z) => sum + z.total);
  int get occupiedSeats => zones.fold(0, (sum, z) => sum + z.occupied);
  int get availableSeats => totalSeats - occupiedSeats;
  double get crowdPct => totalSeats == 0 ? 0 : occupiedSeats / totalSeats;

  CrowdInfo get crowd {
    final p = crowdPct;
    if (p < 0.4) {
      return const CrowdInfo('Low', Icons.check_circle_outline, kGood);
    }
    if (p < 0.7) {
      return const CrowdInfo('Moderate', Icons.info_outline, kWarn);
    }
    if (p < 0.9) {
      return const CrowdInfo('Busy', Icons.warning_amber_rounded, kWarn);
    }
    return const CrowdInfo('Full', Icons.block, kBad);
  }

  void adjustZone(SeatZone zone, int delta) {
    final next = zone.occupied + delta;
    if (next < 0 || next > zone.total) return;
    zone.occupied = next;
    _commit();
  }

  Book bookById(String id) => books.firstWhere((b) => b.id == id);

  void addNewBook({
    required String title,
    required String author,
    required String subject,
    required String shelf,
    required int copies,
  }) {
    books.add(
      Book(
        'b${_nextId()}',
        title.trim(),
        author.trim(),
        subject.trim(),
        shelf.trim(),
        copies,
      ),
    );
    _commit();
  }

  void addBookCopies(Book book, int additionalCopies) {
    if (additionalCopies <= 0) return;
    book.copies += additionalCopies;
    _commit();
  }

  int heldCopies(String bookId) => requests
      .where(
        (r) =>
            r.bookId == bookId &&
            (r.status == RequestStatus.pending ||
                r.status == RequestStatus.approved),
      )
      .length;

  int availableCopies(Book b) {
    final n = b.copies - b.borrowedOut - heldCopies(b.id);
    return n < 0 ? 0 : n;
  }

  BookRequest? activeRequest(String email, String bookId) {
    for (final r in requests) {
      if (r.studentEmail == email &&
          r.bookId == bookId &&
          (r.status == RequestStatus.pending ||
              r.status == RequestStatus.approved)) {
        return r;
      }
    }
    return null;
  }

  List<BookRequest> requestsOf(String email) {
    final list = requests.where((r) => r.studentEmail == email).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int cancelCount(String email) => requests
      .where(
        (r) => r.studentEmail == email && r.status == RequestStatus.cancelled,
      )
      .length;

  int get pendingCount =>
      requests.where((r) => r.status == RequestStatus.pending).length;

  int get roomPendingApprovalCount => appointments
      .where((a) => a.status == RoomBookingStatus.pendingApproval)
      .length;

  int get roomCancelPendingCount => appointments
      .where((a) => a.status == RoomBookingStatus.cancelPending)
      .length;

  List<AppUser> get flaggedStudents =>
      students.where((s) => cancelCount(s.email) >= cancelLimit).toList();

  String? requestBook(Book b) {
    final u = currentUser;
    if (u == null) return 'You must be logged in to request a book.';
    if (activeRequest(u.email, b.id) != null) {
      return 'You can only request 1 copy of "${b.title}" at a time.';
    }
    if (availableCopies(b) <= 0) {
      return 'This book is not available right now.';
    }
    requests.add(
      BookRequest(
        _nextId(),
        b.id,
        u.email,
        DateTime.now(),
        RequestStatus.pending,
      ),
    );
    _log(
      u.email,
      'Requested 1 copy of "${b.title}" (pending admin approval)',
      Icons.menu_book,
    );
    _commit();
    return null;
  }

  void cancelRequest(BookRequest r, String reason) {
    r.status = RequestStatus.cancelled;
    r.cancelReason = reason;
    final b = bookById(r.bookId);
    _log(
      r.studentEmail,
      'Cancelled request for "${b.title}". Reason: $reason',
      Icons.cancel_outlined,
    );
    final n = cancelCount(r.studentEmail);
    if (n >= cancelLimit) {
      _notify(
        r.studentEmail,
        'Warning: you have cancelled $n book requests. Repeated cancellations are reported to the admin.',
        Icons.warning_amber_rounded,
      );
    }
    _commit();
  }

  void approveRequest(BookRequest r) {
    r.status = RequestStatus.approved;
    final b = bookById(r.bookId);
    _log(
      r.studentEmail,
      'Request for "${b.title}" was approved',
      Icons.check_circle_outline,
    );
    _notify(
      r.studentEmail,
      'Your request for "${b.title}" was approved. Pick it up at the Circulation Desk (${b.shelf}).',
      Icons.check_circle_outline,
    );
    _commit();
  }

  void declineRequest(BookRequest r) {
    r.status = RequestStatus.declined;
    final b = bookById(r.bookId);
    _log(
      r.studentEmail,
      'Request for "${b.title}" was declined',
      Icons.highlight_off,
    );
    _notify(
      r.studentEmail,
      'Your request for "${b.title}" was declined by the admin.',
      Icons.highlight_off,
    );
    _commit();
  }

  void markReturned(BookRequest r) {
    r.status = RequestStatus.returned;
    final b = bookById(r.bookId);
    _log(
      r.studentEmail,
      'Returned "${b.title}"',
      Icons.assignment_returned_outlined,
    );
    _commit();
  }

  bool studentHasPc(String email) =>
      pcs.any((p) => !p.available && p.assignedEmail == email);

  String? assignPc(Pc pc, AppUser student) {
    if (!pc.available) {
      return '${pc.label} is currently unavailable.';
    }
    if (studentHasPc(student.email)) {
      return '${student.name} already has an assigned PC (1 student = 1 PC only).';
    }
    pc.available = false;
    pc.assignedTo = student.name;
    pc.assignedEmail = student.email;
    _log(
      student.email,
      'Was assigned ${pc.label} by the admin',
      Icons.computer,
    );
    _notify(
      student.email,
      'Admin assigned ${pc.label} to you.',
      Icons.computer,
    );
    _commit();
    return null;
  }

  void freePc(Pc pc) {
    final prevEmail = pc.assignedEmail;
    pc.available = true;
    pc.assignedTo = null;
    pc.assignedEmail = null;
    if (prevEmail != null) {
      _log(prevEmail, 'Finished session on ${pc.label}', Icons.computer);
    }
    _commit();
  }

  RoomInfo roomById(String id) => rooms.firstWhere((r) => r.id == id);

  List<Appointment> appointmentsOfRoom(String roomId) {
    final now = DateTime.now();
    final list = appointments
        .where(
          (a) => a.roomId == roomId && a.blocksSchedule && a.end.isAfter(now),
        )
        .toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  List<Appointment> upcomingAppointments({String? email}) {
    final now = DateTime.now();
    final list = appointments
        .where(
          (a) =>
              a.end.isAfter(now) &&
              a.status != RoomBookingStatus.cancelled &&
              a.status != RoomBookingStatus.declined &&
              (email == null || a.studentEmail == email),
        )
        .toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  String? bookRoom(RoomInfo room, DateTime start, int hours, int people) {
    final u = currentUser;
    if (u == null) return 'You must be logged in to book a room.';
    if (hours < 1 || hours > maxRoomHours) {
      return 'You can book a room for 1 to $maxRoomHours hours only.';
    }
    final end = start.add(Duration(hours: hours));
    if (!start.isAfter(DateTime.now())) {
      return 'Choose a date and time in the future.';
    }
    if (start.weekday == DateTime.sunday || end.weekday == DateTime.sunday) {
      return 'Library is closed on Sundays. Rooms can only be booked Monday to Saturday.';
    }
    final open = DateTime(start.year, start.month, start.day, openHour);
    final close = DateTime(start.year, start.month, start.day, closeHour);
    if (start.isBefore(open) || end.isAfter(close)) {
      return 'Rooms can only be booked between 8:00 AM and 6:00 PM.';
    }

    for (final a in appointments) {
      if (a.studentEmail == u.email &&
          a.blocksSchedule &&
          start.isBefore(a.end) &&
          end.isAfter(a.start)) {
        final otherRoom = roomById(a.roomId);
        return 'You already have a booking for ${otherRoom.name} from ${fmtTime(a.start)} to ${fmtTime(a.end)} on ${fmtDate(a.start)}.';
      }
    }

    for (final a in appointments) {
      if (a.roomId == room.id &&
          a.blocksSchedule &&
          start.isBefore(a.end) &&
          end.isAfter(a.start)) {
        return '${room.name} is already booked from ${fmtTime(a.start)} to ${fmtTime(a.end)} on ${fmtDate(a.start)}.';
      }
    }

    appointments.add(
      Appointment(
        _nextId(),
        room.id,
        u.email,
        start,
        hours,
        people,
        status: RoomBookingStatus.pendingApproval,
      ),
    );
    _log(
      u.email,
      'Requested ${room.name} on ${fmtDate(start)}, ${fmtTime(start)} for $hours hour${hours > 1 ? 's' : ''} (pending admin approval)',
      Icons.meeting_room,
    );
    _commit();
    return null;
  }

  void requestRoomCancellation(Appointment a, String reason) {
    a.status = RoomBookingStatus.cancelPending;
    a.cancelReason = reason;
    final room = roomById(a.roomId);
    _log(
      a.studentEmail,
      'Requested cancellation for ${room.name} (${fmtDate(a.start)}, ${fmtTime(a.start)}). Reason: $reason',
      Icons.hourglass_top,
    );
    _commit();
  }

  void approveRoomBooking(Appointment a) {
    a.status = RoomBookingStatus.approved;
    final room = roomById(a.roomId);
    _log(
      a.studentEmail,
      '${room.name} booking on ${fmtDate(a.start)}, ${fmtTime(a.start)} was approved',
      Icons.check_circle_outline,
    );
    _notify(
      a.studentEmail,
      'Your ${room.name} booking on ${fmtDate(a.start)} (${fmtTime(a.start)} - ${fmtTime(a.end)}) was approved!',
      Icons.event_available,
    );
    _commit();
  }

  void declineRoomBooking(Appointment a) {
    a.status = RoomBookingStatus.declined;
    final room = roomById(a.roomId);
    _log(
      a.studentEmail,
      '${room.name} booking on ${fmtDate(a.start)}, ${fmtTime(a.start)} was declined',
      Icons.highlight_off,
    );
    _notify(
      a.studentEmail,
      'Your ${room.name} booking on ${fmtDate(a.start)} (${fmtTime(a.start)}) was declined by the admin.',
      Icons.highlight_off,
    );
    _commit();
  }

  void approveRoomCancellation(Appointment a) {
    a.status = RoomBookingStatus.cancelled;
    final room = roomById(a.roomId);
    _log(
      a.studentEmail,
      'Cancellation approved for ${room.name} on ${fmtDate(a.start)}, ${fmtTime(a.start)}',
      Icons.event_busy,
    );
    _notify(
      a.studentEmail,
      'Your cancellation request for ${room.name} on ${fmtDate(a.start)} (${fmtTime(a.start)}) was approved.',
      Icons.event_busy,
    );
    _commit();
  }

  void rejectRoomCancellation(Appointment a) {
    a.status = RoomBookingStatus.approved;
    final room = roomById(a.roomId);
    _log(
      a.studentEmail,
      'Cancellation rejected for ${room.name}; booking remains approved',
      Icons.info_outline,
    );
    _notify(
      a.studentEmail,
      'Your cancellation request for ${room.name} on ${fmtDate(a.start)} was rejected. Your booking remains approved.',
      Icons.info_outline,
    );
    _commit();
  }

  void postAnnouncement(String text) {
    announcements.insert(
      0,
      Announcement(_nextId(), text.trim(), DateTime.now()),
    );
    _commit();
  }

  void deleteAnnouncement(Announcement a) {
    announcements.remove(a);
    _commit();
  }

  void _notify(String email, String text, IconData icon) {
    notifications.insert(0, AppNotification(email, text, DateTime.now(), icon));
  }

  void _log(String email, String text, IconData icon) {
    activities.insert(0, Activity(email, text, DateTime.now(), icon));
  }

  List<Activity> activitiesOf(String email) =>
      activities.where((a) => a.email == email).toList();

  List<AppNotification> notificationsOf(String email) =>
      notifications.where((n) => n.toEmail == email).toList();
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String fmtStamp(DateTime d) => '${fmtDate(d)}, ${fmtTime(d)}';

String? validateStudentId(String? value) {
  final id = value?.trim() ?? '';
  if (id.isEmpty) return 'Enter your Student ID.';
  if (!RegExp(r'^\d+$').hasMatch(id)) {
    return 'Student ID must contain numbers only (no letters or symbols).';
  }
  return null;
}

String? validateEmailAddress(String? value, Role role) {
  final text = value?.trim().toLowerCase() ?? '';
  if (text.isEmpty) return 'Enter your email.';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
  if (!ok) return 'Enter a valid email address.';
  if (role == Role.student && !text.endsWith('@ntc.edu.ph')) {
    return 'Use your NTC student email (name@ntc.edu.ph).';
  }
  if (role == Role.admin && !text.endsWith('@admin.edu.ph')) {
    return 'Use your admin email (name@admin.edu.ph).';
  }
  return null;
}

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Enter your password.';
  if (v.length < 6) return 'Password must be at least 6 characters.';
  return null;
}

String? validateStrongPassword(String? v) {
  if (v == null || v.isEmpty) return 'Enter a password.';
  if (v.length < 8) {
    return 'At least 8 characters, letters and numbers only';
  }
  if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(v)) {
    return 'At least 8 characters, letters and numbers only';
  }
  if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
    return 'At least 8 characters, letters and numbers only';
  }
  return null;
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String initialFor(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}

class StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const StatusChip(this.label, this.icon, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;

  const LCard({super.key, required this.child, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color ?? Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kLine),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kInk,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyState(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 40, color: kMuted),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kMuted, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class NoteCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const NoteCard(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return LCard(
      color: kNoteBg,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kWarn),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: kInk, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class RoleSelector extends StatelessWidget {
  final Role role;
  final ValueChanged<Role> onChanged;

  const RoleSelector({super.key, required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RolePill(
            label: 'Student',
            icon: Icons.check,
            selected: role == Role.student,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(24),
            ),
            onTap: () => onChanged(Role.student),
          ),
        ),
        Expanded(
          child: _RolePill(
            label: 'Admin',
            icon: Icons.admin_panel_settings_outlined,
            selected: role == Role.admin,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(24),
            ),
            onTap: () => onChanged(Role.admin),
          ),
        ),
      ],
    );
  }
}

class _RolePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const _RolePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFD6ECEB) : Colors.white;
    final fg = selected ? kTeal : kMuted;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: const BorderSide(color: Color(0xFF9EB3B2)),
      ),
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InlineErrorText extends StatelessWidget {
  final String message;

  const InlineErrorText(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: kBad, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: kBad, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final Role initialRole;
  final String? initialEmail;

  const LoginPage({
    super.key,
    this.initialRole = Role.student,
    this.initialEmail,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _password = TextEditingController();
  late Role _role;
  bool _hidePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    _email = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final error = app.login(_role, _email.text, _password.text);
    if (error != null) setState(() => _error = error);
  }

  Future<void> _openSignUp() async {
    setState(() => _error = null);
    final result = await Navigator.of(context).push<_SignUpResult>(
      MaterialPageRoute(
        builder: (_) =>
            SignUpPage(initialRole: _role, initialEmail: _email.text.trim()),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _role = result.role;
      _email.text = result.email;
      _password.text = result.password;
      _error = null;
    });
    toast(context, 'Account created! You can sign in now.');
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _role == Role.student;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 58, color: kTeal),
                    const SizedBox(height: 10),
                    const Text(
                      'LibroSpot',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: kTeal,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Find your spot. Find your book.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 15),
                    ),
                    const SizedBox(height: 24),
                    RoleSelector(
                      role: _role,
                      onChanged: (r) => setState(() {
                        _role = r;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: isStudent ? 'Student email' : 'Admin email',
                        prefixIcon: const Icon(Icons.mail_outline),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFB8C4C3),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFB8C4C3),
                          ),
                        ),
                      ),
                      validator: (v) => validateEmailAddress(v, _role),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFB8C4C3),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFB8C4C3),
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: validatePassword,
                    ),
                    if (_error != null) InlineErrorText(_error!),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: kTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        isStudent ? 'Log in as Student' : 'Log in as Admin',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: _openSignUp,
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              color: Color(0xFF4F7A78),
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(text: "Don't have an account? "),
                              TextSpan(
                                text: 'Sign up',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignUpResult {
  final Role role;
  final String email;
  final String password;

  const _SignUpResult({
    required this.role,
    required this.email,
    required this.password,
  });
}

class SignUpPage extends StatefulWidget {
  final Role initialRole;
  final String? initialEmail;

  const SignUpPage({
    super.key,
    this.initialRole = Role.student,
    this.initialEmail,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _studentId = TextEditingController();
  late final TextEditingController _email;
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late Role _role;
  bool _hidePassword = true;
  bool _hideConfirm = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
    _email = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    final err = app.register(
      role: _role,
      name: _name.text,
      email: _email.text,
      studentId: _studentId.text,
      password: _password.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }

    Navigator.of(context).pop(
      _SignUpResult(
        role: _role,
        email: _email.text.trim().toLowerCase(),
        password: _password.text,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    String? label,
    String? hint,
    String? helper,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      helperStyle: const TextStyle(color: kMuted, fontSize: 12),
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB8C4C3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB8C4C3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kTeal, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _role == Role.student;
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 52, color: kTeal),
                    const SizedBox(height: 8),
                    const Text(
                      'Join LibroSpot',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: kTeal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Find your spot. Find your book.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 15),
                    ),
                    const SizedBox(height: 20),
                    RoleSelector(
                      role: _role,
                      onChanged: (r) => setState(() {
                        _role = r;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _name,
                      decoration: _fieldDecoration(
                        hint: 'Full name',
                        icon: Icons.person_outline,
                      ),
                      validator: (v) => v?.trim().isEmpty ?? true
                          ? 'Enter your full name.'
                          : null,
                    ),
                    if (isStudent) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _studentId,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _fieldDecoration(
                          hint: 'Student ID (numbers only)',
                          icon: Icons.badge_outlined,
                        ),
                        validator: validateStudentId,
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _fieldDecoration(
                        hint: isStudent
                            ? 'Student email (@ntc.edu.ph)'
                            : 'Admin email (@admin.edu.ph)',
                        icon: Icons.mail_outline,
                      ),
                      validator: (v) => validateEmailAddress(v, _role),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      decoration: _fieldDecoration(
                        label: 'Password',
                        helper:
                            'At least 8 characters, letters and numbers only',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: validateStrongPassword,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirmPassword,
                      obscureText: _hideConfirm,
                      decoration: _fieldDecoration(
                        hint: 'Confirm password',
                        icon: Icons.lock_reset_outlined,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hideConfirm
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _hideConfirm = !_hideConfirm),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Confirm your password.';
                        }
                        if (v != _password.text) {
                          return 'Passwords do not match.';
                        }
                        return null;
                      },
                    ),
                    if (_error != null) InlineErrorText(_error!),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: kTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              color: Color(0xFF4F7A78),
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Sign in',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  final Role role;
  const AppShell({super.key, required this.role});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.role == Role.admin;
    final pages = isAdmin
        ? [
            const AdminHomeTab(),
            const AdminBooksTab(),
            const AdminComputersTab(),
            const AdminRoomsTab(),
            const AdminStudentsTab(),
          ]
        : [
            const StudentHomeTab(),
            const StudentBooksTab(),
            const StudentComputersTab(),
            const StudentRoomsTab(),
            const StudentAccountTab(),
          ];

    final destinations = isAdmin
        ? const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Books'),
            NavigationDestination(
              icon: Icon(Icons.computer),
              label: 'Computers',
            ),
            NavigationDestination(
              icon: Icon(Icons.meeting_room),
              label: 'Rooms',
            ),
            NavigationDestination(icon: Icon(Icons.group), label: 'Students'),
          ]
        : const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Books'),
            NavigationDestination(
              icon: Icon(Icons.computer),
              label: 'Computers',
            ),
            NavigationDestination(
              icon: Icon(Icons.meeting_room),
              label: 'Rooms',
            ),
            NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
          ];

    return Observe((context) {
      final u = app.currentUser;
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.local_library),
              const SizedBox(width: 8),
              const Text('LibroSpot'),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isAdmin ? kAmber : Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAdmin ? 'Admin' : 'Student',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isAdmin ? kInk : Colors.white,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            if (u != null)
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout),
                onPressed: () {
                  setState(() => _index = 0);
                  app.logout();
                },
              ),
          ],
        ),
        body: pages[_index.clamp(0, pages.length - 1)],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index.clamp(0, destinations.length - 1),
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: destinations,
        ),
      );
    });
  }
}

class CrowdSummaryCard extends StatelessWidget {
  final VoidCallback onTap;
  const CrowdSummaryCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final c = app.crowd;
      return LCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Crowd level now',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kInk,
                    ),
                  ),
                ),
                StatusChip(c.label, c.icon, c.color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${app.occupiedSeats} / ${app.totalSeats} seats taken',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: kTeal,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: app.crowdPct.clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: c.color,
              backgroundColor: kSurface,
            ),
            const SizedBox(height: 8),
            Text(
              '${app.availableSeats} seats available. Tap to see seats by zone.',
              style: const TextStyle(color: kMuted, fontSize: 14),
            ),
          ],
        ),
      );
    });
  }
}

class SeatsByZonePage extends StatelessWidget {
  final bool isAdmin;
  const SeatsByZonePage({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final c = app.crowd;
      return Scaffold(
        appBar: AppBar(title: const Text('Seats and crowd level')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Crowd level now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kInk,
                          ),
                        ),
                      ),
                      StatusChip(c.label, c.icon, c.color),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${app.occupiedSeats} / ${app.totalSeats} seats taken',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kTeal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: app.crowdPct.clamp(0.0, 1.0),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    color: c.color,
                    backgroundColor: kSurface,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${app.availableSeats} seats available.',
                    style: const TextStyle(color: kMuted, fontSize: 14),
                  ),
                ],
              ),
            ),
            if (isAdmin)
              const NoteCard(
                Icons.touch_app,
                'Admin: use the - and + buttons to record students who leave or enter each zone.',
              ),
            const SectionTitle('Seats by zone'),
            for (final z in app.zones)
              LCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            z.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kInk,
                            ),
                          ),
                        ),
                        z.isFull
                            ? const StatusChip('Unavailable', Icons.block, kBad)
                            : const StatusChip(
                                'Available',
                                Icons.check_circle_outline,
                                kGood,
                              ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${z.available} of ${z.total} seats available',
                      style: const TextStyle(color: kMuted, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: z.total == 0
                          ? 0
                          : (z.occupied / z.total).clamp(0.0, 1.0),
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(4),
                      color: z.isFull ? kBad : kTeal,
                      backgroundColor: kSurface,
                    ),
                    if (isAdmin) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text(
                            'Occupied:',
                            style: TextStyle(color: kMuted),
                          ),
                          IconButton(
                            onPressed: z.occupied > 0
                                ? () => app.adjustZone(z, -1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${z.occupied}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            onPressed: z.occupied < z.total
                                ? () => app.adjustZone(z, 1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
}

class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final u = app.currentUser;
      final notifs = u == null
          ? const <AppNotification>[]
          : app.notificationsOf(u.email);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${greeting()}, ${u?.name.split(' ').first ?? 'Student'}!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kInk,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Check the library before you go.',
            style: TextStyle(color: kMuted, fontSize: 15),
          ),
          const SizedBox(height: 14),
          CrowdSummaryCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const SeatsByZonePage(isAdmin: false),
              ),
            ),
          ),
          const SectionTitle('Announcements'),
          if (app.announcements.isEmpty)
            const EmptyState(Icons.campaign_outlined, 'No announcements yet.')
          else
            for (final a in app.announcements)
              LCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.campaign, color: kTeal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.text,
                            style: const TextStyle(fontSize: 15, color: kInk),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fmtStamp(a.time),
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          const SectionTitle('Notifications'),
          if (notifs.isEmpty)
            const EmptyState(Icons.notifications_none, 'No notifications yet.')
          else
            for (final n in notifs)
              LCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(n.icon, color: kTeal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.text,
                            style: const TextStyle(fontSize: 15, color: kInk),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fmtStamp(n.time),
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      );
    });
  }
}

class StudentBooksTab extends StatefulWidget {
  const StudentBooksTab({super.key});

  @override
  State<StudentBooksTab> createState() => _StudentBooksTabState();
}

class _StudentBooksTabState extends State<StudentBooksTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _showCancelDialog(BookRequest r) async {
    const reasons = [
      'Schedule conflict / Cannot make it',
      'Wrong book or date selected',
      'Found another copy / No longer needed',
      'Change of plans',
    ];
    String selected = reasons.first;
    final otherCtrl = TextEditingController();
    bool isOther = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final currentGroupValue = isOther ? 'Other' : selected;
          return AlertDialog(
            title: const Text('Cancel Book Request?'),
            content: SingleChildScrollView(
              child: RadioGroup<String>(
                groupValue: currentGroupValue,
                onChanged: (v) {
                  if (v == null) return;
                  setLocal(() {
                    if (v == 'Other') {
                      isOther = true;
                    } else {
                      isOther = false;
                      selected = v;
                    }
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose a reason for cancelling:',
                      style: TextStyle(fontSize: 14, color: kMuted),
                    ),
                    const SizedBox(height: 8),
                    for (final item in reasons)
                      RadioListTile<String>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(item, style: kBody14),
                        value: item,
                      ),
                    const RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('Other', style: kBody14),
                      value: 'Other',
                    ),
                    if (isOther)
                      TextField(
                        controller: otherCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Specify reason',
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep Request'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: kBad),
                child: const Text('Confirm Cancel'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      final finalReason = isOther
          ? (otherCtrl.text.trim().isEmpty ? 'Other' : otherCtrl.text.trim())
          : selected;
      app.cancelRequest(r, finalReason);
      if (mounted) toast(context, 'Book request cancelled.');
    }
    otherCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final email = app.currentUser?.email ?? '';
      final myReqs = app.requestsOf(email);

      return Column(
        children: [
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: 'Books'),
              Tab(text: 'My requests'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const NoteCard(
                      Icons.info_outline,
                      'Limit: 1 copy per book per student (you can still request other books). Stays "Pending" until approved.',
                    ),
                    for (final b in app.books) ...[
                      Builder(
                        builder: (context) {
                          final avail = app.availableCopies(b);
                          final active = app.activeRequest(email, b.id);
                          return LCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kInk,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${b.author} | ${b.subject}',
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Location: ${b.shelf}',
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    avail > 0
                                        ? StatusChip(
                                            'Available: $avail of ${b.copies} copies',
                                            Icons.check_circle_outline,
                                            kGood,
                                          )
                                        : const StatusChip(
                                            'Not available',
                                            Icons.block,
                                            kBad,
                                          ),
                                    if (active != null)
                                      StatusChip(
                                        active.status == RequestStatus.approved
                                            ? 'Approved (1 copy)'
                                            : 'Pending approval',
                                        Icons.hourglass_top,
                                        kWarn,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: active != null
                                      ? OutlinedButton.icon(
                                          onPressed:
                                              active.status ==
                                                  RequestStatus.pending
                                              ? () => _showCancelDialog(active)
                                              : null,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          label: const Text('Cancel request'),
                                        )
                                      : FilledButton(
                                          onPressed: avail > 0
                                              ? () {
                                                  final err = app.requestBook(
                                                    b,
                                                  );
                                                  if (err != null) {
                                                    toast(context, err);
                                                  } else {
                                                    toast(
                                                      context,
                                                      'Requested "${b.title}".',
                                                    );
                                                  }
                                                }
                                              : null,
                                          child: const Text('Request book'),
                                        ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (myReqs.isEmpty)
                      const EmptyState(
                        Icons.menu_book_outlined,
                        'No book requests yet.',
                      )
                    else
                      for (final r in myReqs) ...[
                        Builder(
                          builder: (context) {
                            final b = app.bookById(r.bookId);
                            return LCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kInk,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Requested ${fmtStamp(r.createdAt)}',
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (r.cancelReason != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Reason: ${r.cancelReason}',
                                      style: const TextStyle(
                                        color: kBad,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _requestStatusChip(r.status),
                                      const Spacer(),
                                      if (r.status == RequestStatus.pending)
                                        OutlinedButton.icon(
                                          onPressed: () => _showCancelDialog(r),
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          label: const Text('Cancel request'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _requestStatusChip(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending:
        return const StatusChip('Pending approval', Icons.hourglass_top, kWarn);
      case RequestStatus.approved:
        return const StatusChip('Approved', Icons.check_circle_outline, kGood);
      case RequestStatus.declined:
        return const StatusChip('Declined', Icons.highlight_off, kBad);
      case RequestStatus.cancelled:
        return const StatusChip('Cancelled', Icons.cancel_outlined, kBad);
      case RequestStatus.returned:
        return const StatusChip(
          'Returned',
          Icons.assignment_returned_outlined,
          kMuted,
        );
    }
  }
}

class StudentComputersTab extends StatelessWidget {
  const StudentComputersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final availCount = app.pcs.where((p) => p.available).length;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LCard(
            child: Row(
              children: [
                const Icon(Icons.computer, size: 32, color: kTeal),
                const SizedBox(width: 14),
                Text(
                  '$availCount of ${app.pcs.length} PCs available',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          const NoteCard(
            Icons.info_outline,
            'This is not a booking. 1 student = 1 PC only. Go to the front desk and the admin will assign one to you.',
          ),
          const SectionTitle('All computers'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: app.pcs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.55,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (ctx, i) {
              final pc = app.pcs[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: pc.available ? kGood : kBad,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      pc.label,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    pc.available
                        ? const StatusChip(
                            'Available',
                            Icons.check_circle_outline,
                            kGood,
                          )
                        : const StatusChip('Unavailable', Icons.block, kBad),
                  ],
                ),
              );
            },
          ),
        ],
      );
    });
  }
}

class StudentRoomsTab extends StatefulWidget {
  const StudentRoomsTab({super.key});

  @override
  State<StudentRoomsTab> createState() => _StudentRoomsTabState();
}

class _StudentRoomsTabState extends State<StudentRoomsTab> {
  Future<void> _openBookingSheet(RoomInfo room) async {
    DateTime pickedDate = DateTime.now().add(const Duration(days: 1));
    if (pickedDate.weekday == DateTime.sunday) {
      pickedDate = pickedDate.add(const Duration(days: 1));
    }
    TimeOfDay pickedTime = const TimeOfDay(hour: 9, minute: 0);
    int hours = 1;
    final peopleCtrl = TextEditingController(text: '2');
    String? modalError;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Book ${room.name}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kInk,
                  ),
                ),
                Text(
                  'Capacity ${room.capacity} | Open Mon–Sat, 8:00 AM–6:00 PM only',
                  style: const TextStyle(color: kMuted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                const NoteCard(
                  Icons.schedule,
                  'Hindi pwede mag-book kapag Sunday o lampas sa 8:00 AM–6:00 PM (max 3 hours).',
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: pickedDate,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 60)),
                    );
                    if (d != null) {
                      setModal(() {
                        pickedDate = d;
                        modalError = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(fmtDate(pickedDate)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: ctx,
                      initialTime: pickedTime,
                    );
                    if (t != null) {
                      setModal(() {
                        pickedTime = t;
                        modalError = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    fmtTime(
                      DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: hours,
                  decoration: const InputDecoration(
                    labelText: 'Duration (maximum 3 hours)',
                  ),
                  items: [1, 2, 3]
                      .map(
                        (h) => DropdownMenuItem(
                          value: h,
                          child: Text('$h hour${h > 1 ? 's' : ''}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setModal(() {
                    hours = v ?? 1;
                    modalError = null;
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: peopleCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Number of people (1 to ${room.capacity})',
                  ),
                  onChanged: (_) {
                    if (modalError != null) {
                      setModal(() => modalError = null);
                    }
                  },
                ),
                if (modalError != null) InlineErrorText(modalError!),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final start = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    final people = int.tryParse(peopleCtrl.text.trim()) ?? 1;
                    if (people < 1 || people > room.capacity) {
                      setModal(() {
                        modalError =
                            'Enter number of people between 1 and ${room.capacity}.';
                      });
                      return;
                    }
                    final err = app.bookRoom(room, start, hours, people);
                    if (err != null) {
                      setModal(() => modalError = err);
                    } else {
                      Navigator.pop(ctx);
                      toast(
                        context,
                        '${room.name} booking submitted (pending admin approval).',
                      );
                    }
                  },
                  child: const Text('Reserve'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    peopleCtrl.dispose();
  }

  Future<void> _requestCancelAppointment(Appointment a) async {
    const reasons = [
      'Schedule conflict / Cannot make it',
      'Group / Study plan changed',
      'Wrong date or time selected',
      'No longer needed',
    ];
    String selected = reasons.first;
    bool isOther = false;
    final reasonCtrl = TextEditingController();
    final room = app.roomById(a.roomId);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final currentGroupValue = isOther ? 'Other' : selected;
          return AlertDialog(
            title: const Text('Request Room Cancellation?'),
            content: SingleChildScrollView(
              child: RadioGroup<String>(
                groupValue: currentGroupValue,
                onChanged: (v) {
                  if (v == null) return;
                  setLocal(() {
                    if (v == 'Other') {
                      isOther = true;
                    } else {
                      isOther = false;
                      selected = v;
                    }
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${room.name} on ${fmtDate(a.start)}, ${fmtTime(a.start)}. Cancellation requires admin approval.',
                      style: kBody14,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Choose a reason:',
                      style: TextStyle(fontSize: 13, color: kMuted),
                    ),
                    const SizedBox(height: 4),
                    for (final item in reasons)
                      RadioListTile<String>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(item, style: kBody14),
                        value: item,
                      ),
                    const RadioListTile<String>(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('Other', style: kBody14),
                      value: 'Other',
                    ),
                    if (isOther) ...[
                      const SizedBox(height: 6),
                      TextField(
                        controller: reasonCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Specify reason',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: kBad),
                child: const Text('Submit Cancellation'),
              ),
            ],
          );
        },
      ),
    );

    if (ok == true) {
      final r = isOther
          ? (reasonCtrl.text.trim().isEmpty ? 'Other' : reasonCtrl.text.trim())
          : selected;
      app.requestRoomCancellation(a, r);
      if (mounted) {
        toast(context, 'Cancellation request sent to admin for approval.');
      }
    }
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final email = app.currentUser?.email ?? '';
      final myAppts = app.upcomingAppointments(email: email);

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NoteCard(
            Icons.schedule,
            'Rooms are by appointment (Mon–Sat, 8:00 AM–6:00 PM, max 3 hours). Bookings & cancellations require admin approval.',
          ),
          const SectionTitle('My appointments'),
          if (myAppts.isEmpty)
            const EmptyState(
              Icons.event_available,
              'No upcoming room bookings.',
            )
          else
            for (final a in myAppts) ...[
              Builder(
                builder: (context) {
                  final room = app.roomById(a.roomId);
                  return LCard(
                    child: Row(
                      children: [
                        const Icon(Icons.meeting_room, color: kTeal),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${room.name} (${_roomTypeLabel(room.type)})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: kInk,
                                ),
                              ),
                              Text(
                                '${fmtDate(a.start)}, ${fmtTime(a.start)} to ${fmtTime(a.end)}',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${a.people} people',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _roomStatusChip(a.status),
                            ],
                          ),
                        ),
                        if (a.status != RoomBookingStatus.cancelPending)
                          IconButton(
                            tooltip: 'Request cancellation',
                            icon: const Icon(Icons.event_busy, color: kBad),
                            onPressed: () => _requestCancelAppointment(a),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          const SectionTitle('Rooms'),
          for (final room in app.rooms) ...[
            Builder(
              builder: (context) {
                final booked = app.appointmentsOfRoom(room.id);
                return LCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              room.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: kInk,
                              ),
                            ),
                          ),
                          StatusChip(
                            _roomTypeLabel(room.type),
                            Icons.meeting_room,
                            kTeal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        room.description,
                        style: const TextStyle(color: kMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Capacity: ${room.capacity} people | Max 3 hours',
                        style: const TextStyle(color: kMuted, fontSize: 13),
                      ),
                      if (booked.isEmpty) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'No upcoming bookings. Free to book.',
                          style: TextStyle(
                            color: kGood,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Already booked:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: kInk,
                          ),
                        ),
                        for (final b in booked)
                          Text(
                            '${fmtDate(b.start)}, ${fmtTime(b.start)} to ${fmtTime(b.end)}',
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () => _openBookingSheet(room),
                          icon: const Icon(Icons.calendar_month, size: 18),
                          label: const Text('Book appointment'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      );
    });
  }

  String _roomTypeLabel(RoomType t) {
    switch (t) {
      case RoomType.meeting:
        return 'Meeting';
      case RoomType.group:
        return 'Group study';
      case RoomType.quiet:
        return 'Quiet';
    }
  }

  Widget _roomStatusChip(RoomBookingStatus s) {
    switch (s) {
      case RoomBookingStatus.pendingApproval:
        return const StatusChip('Pending approval', Icons.hourglass_top, kWarn);
      case RoomBookingStatus.approved:
        return const StatusChip('Approved', Icons.check_circle_outline, kGood);
      case RoomBookingStatus.cancelPending:
        return const StatusChip('Cancel pending', Icons.pending_actions, kWarn);
      case RoomBookingStatus.cancelled:
        return const StatusChip('Cancelled', Icons.event_busy, kBad);
      case RoomBookingStatus.declined:
        return const StatusChip('Declined', Icons.highlight_off, kBad);
    }
  }
}

class StudentAccountTab extends StatelessWidget {
  const StudentAccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final u = app.currentUser;
      if (u == null) return const SizedBox.shrink();
      final reqCount = app.requestsOf(u.email).length;
      final roomCount = app.upcomingAppointments(email: u.email).length;
      final cancelTotal = app.cancelCount(u.email);
      final acts = app.activitiesOf(u.email);

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: kTeal,
                  child: Text(
                    initialFor(u.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: kInk,
                        ),
                      ),
                      Text(
                        u.email,
                        style: const TextStyle(color: kMuted, fontSize: 14),
                      ),
                      Text(
                        'Student ID: ${u.studentId}',
                        style: const TextStyle(color: kMuted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: _statBox('$reqCount', 'Book requests')),
              const SizedBox(width: 10),
              Expanded(child: _statBox('$roomCount', 'Room bookings')),
              const SizedBox(width: 10),
              Expanded(child: _statBox('$cancelTotal', 'Cancellations')),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle('My activity'),
          if (acts.isEmpty)
            const EmptyState(Icons.history, 'No activity yet.')
          else
            for (final a in acts)
              LCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(a.icon, color: kTeal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.text,
                            style: const TextStyle(fontSize: 15, color: kInk),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fmtStamp(a.time),
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      );
    });
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: kTeal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: kMuted),
          ),
        ],
      ),
    );
  }
}

class AdminHomeTab extends StatefulWidget {
  const AdminHomeTab({super.key});

  @override
  State<AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<AdminHomeTab> {
  final _annCtrl = TextEditingController();

  @override
  void dispose() {
    _annCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final pCount = app.pendingCount;
      final roomPending = app.roomPendingApprovalCount;
      final roomCancelPending = app.roomCancelPendingCount;
      final flagged = app.flaggedStudents;

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CrowdSummaryCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const SeatsByZonePage(isAdmin: true),
              ),
            ),
          ),
          const SectionTitle('Needs attention'),
          LCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assignment_late, color: kAmber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$pCount book request${pCount == 1 ? '' : 's'} waiting for approval',
                        style: const TextStyle(fontSize: 15, color: kInk),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.meeting_room, color: kTeal),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$roomPending room booking${roomPending == 1 ? '' : 's'} & $roomCancelPending cancellation${roomCancelPending == 1 ? '' : 's'} to review',
                        style: const TextStyle(fontSize: 15, color: kInk),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.flag, color: kBad),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        flagged.isEmpty
                            ? 'No flagged students'
                            : '${flagged.length} flagged student${flagged.length == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 15, color: kInk),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionTitle('Post an announcement'),
          LCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _annCtrl,
                  maxLength: 200,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Announcement'),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () {
                    final txt = _annCtrl.text.trim();
                    if (txt.isEmpty) {
                      toast(context, 'Enter an announcement first.');
                      return;
                    }
                    app.postAnnouncement(txt);
                    _annCtrl.clear();
                    toast(context, 'Announcement posted.');
                  },
                  icon: const Icon(Icons.send, size: 18),
                  label: const Text('Post announcement'),
                ),
              ],
            ),
          ),
          const SectionTitle('Announcements'),
          for (final a in app.announcements)
            LCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.campaign, color: kTeal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.text,
                          style: const TextStyle(fontSize: 15, color: kInk),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fmtStamp(a.time),
                          style: const TextStyle(fontSize: 13, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: kBad),
                    onPressed: () => app.deleteAnnouncement(a),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

class AdminBooksTab extends StatefulWidget {
  const AdminBooksTab({super.key});

  @override
  State<AdminBooksTab> createState() => _AdminBooksTabState();
}

class _AdminBooksTabState extends State<AdminBooksTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _showAddNewBookDialog() async {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final shelfCtrl = TextEditingController();
    final copiesCtrl = TextEditingController(text: '5');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Book'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Book Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: authorCtrl,
                decoration: const InputDecoration(labelText: 'Author'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: shelfCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location / Shelf',
                  hintText: 'e.g., Shelf A-10',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: copiesCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Initial Copies'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add Book'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final t = titleCtrl.text.trim();
      final a = authorCtrl.text.trim();
      final s = subjectCtrl.text.trim();
      final sh = shelfCtrl.text.trim();
      final c = int.tryParse(copiesCtrl.text.trim()) ?? 0;
      if (t.isEmpty || a.isEmpty || s.isEmpty || sh.isEmpty || c <= 0) {
        if (mounted) toast(context, 'Complete all fields with valid copies.');
      } else {
        app.addNewBook(title: t, author: a, subject: s, shelf: sh, copies: c);
        if (mounted) toast(context, 'Added "$t" ($c copies).');
      }
    }

    titleCtrl.dispose();
    authorCtrl.dispose();
    subjectCtrl.dispose();
    shelfCtrl.dispose();
    copiesCtrl.dispose();
  }

  Future<void> _showAddCopiesDialog(Book book) async {
    final addCtrl = TextEditingController(text: '20');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Copies: ${book.title}'),
        content: TextField(
          controller: addCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Additional copies arriving',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add Copies'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final n = int.tryParse(addCtrl.text.trim()) ?? 0;
      if (n <= 0) {
        if (mounted) toast(context, 'Enter a positive number of copies.');
      } else {
        app.addBookCopies(book, n);
        if (mounted) {
          toast(context, 'Added $n copies to "${book.title}".');
        }
      }
    }
    addCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final waiting = app.requests
          .where((r) => r.status == RequestStatus.pending)
          .toList();
      final activeApproved = app.requests
          .where((r) => r.status == RequestStatus.approved)
          .toList();
      final history = app.requests
          .where(
            (r) =>
                r.status == RequestStatus.declined ||
                r.status == RequestStatus.cancelled ||
                r.status == RequestStatus.returned,
          )
          .toList();

      return Column(
        children: [
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: 'Requests'),
              Tab(text: 'Catalog'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SectionTitle('Waiting for approval (${waiting.length})'),
                    if (waiting.isEmpty)
                      const EmptyState(
                        Icons.inbox_outlined,
                        'No pending requests.',
                      )
                    else
                      for (final r in waiting) ...[
                        Builder(
                          builder: (context) {
                            final b = app.bookById(r.bookId);
                            final st = app.userByEmail(r.studentEmail);
                            final cCount = app.cancelCount(r.studentEmail);
                            return LCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kInk,
                                    ),
                                  ),
                                  Text(
                                    '${st.name} (${st.studentId})',
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    fmtStamp(r.createdAt),
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  StatusChip(
                                    'Cancelled $cCount time${cCount == 1 ? '' : 's'}',
                                    Icons.history,
                                    kMuted,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () => app.declineRequest(r),
                                        child: const Text('Decline'),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () => app.approveRequest(r),
                                        child: const Text('Approve'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    SectionTitle(
                      'Approved, not yet returned (${activeApproved.length})',
                    ),
                    if (activeApproved.isEmpty)
                      const EmptyState(
                        Icons.check_circle_outline,
                        'No active borrowed books.',
                      )
                    else
                      for (final r in activeApproved) ...[
                        Builder(
                          builder: (context) {
                            final b = app.bookById(r.bookId);
                            final st = app.userByEmail(r.studentEmail);
                            final cCount = app.cancelCount(r.studentEmail);
                            return LCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kInk,
                                    ),
                                  ),
                                  Text(
                                    '${st.name} (${st.studentId})',
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    fmtStamp(r.createdAt),
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      const StatusChip(
                                        'Approved',
                                        Icons.check_circle_outline,
                                        kGood,
                                      ),
                                      StatusChip(
                                        'Cancelled $cCount time${cCount == 1 ? '' : 's'}',
                                        Icons.history,
                                        kMuted,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.icon(
                                      onPressed: () => app.markReturned(r),
                                      icon: const Icon(
                                        Icons.assignment_returned_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Mark as returned'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    SectionTitle('History (${history.length})'),
                    for (final r in history) ...[
                      Builder(
                        builder: (context) {
                          final b = app.bookById(r.bookId);
                          final st = app.userByEmail(r.studentEmail);
                          final cCount = app.cancelCount(r.studentEmail);
                          return LCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kInk,
                                  ),
                                ),
                                Text(
                                  '${st.name} (${st.studentId})',
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  fmtStamp(r.createdAt),
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 13,
                                  ),
                                ),
                                if (r.cancelReason != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Cancel reason: ${r.cancelReason}',
                                    style: const TextStyle(
                                      color: kBad,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    _historyChip(r.status),
                                    StatusChip(
                                      'Cancelled $cCount time${cCount == 1 ? '' : 's'}',
                                      Icons.history,
                                      kMuted,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
                Scaffold(
                  backgroundColor: Colors.transparent,
                  floatingActionButton: FloatingActionButton(
                    tooltip: 'Add new book',
                    onPressed: _showAddNewBookDialog,
                    child: const Icon(Icons.add),
                  ),
                  body: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                    children: [
                      for (final b in app.books) ...[
                        Builder(
                          builder: (context) {
                            final avail = app.availableCopies(b);
                            final held = app.heldCopies(b.id);
                            return LCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kInk,
                                    ),
                                  ),
                                  Text(
                                    '${b.author} | ${b.subject}',
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    'Location: ${b.shelf}',
                                    style: const TextStyle(
                                      color: kMuted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      avail > 0
                                          ? StatusChip(
                                              'Available: $avail of ${b.copies} copies',
                                              Icons.check_circle_outline,
                                              kGood,
                                            )
                                          : const StatusChip(
                                              'Not available',
                                              Icons.block,
                                              kBad,
                                            ),
                                      StatusChip(
                                        '$held held by requests',
                                        Icons.bookmark_border,
                                        kMuted,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton.icon(
                                      onPressed: () => _showAddCopiesDialog(b),
                                      icon: const Icon(Icons.add, size: 18),
                                      label: const Text('Add copies'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _historyChip(RequestStatus s) {
    switch (s) {
      case RequestStatus.declined:
        return const StatusChip('Declined', Icons.highlight_off, kBad);
      case RequestStatus.cancelled:
        return const StatusChip('Cancelled', Icons.cancel_outlined, kBad);
      case RequestStatus.returned:
        return const StatusChip(
          'Returned',
          Icons.assignment_returned_outlined,
          kMuted,
        );
      default:
        return const StatusChip('Updated', Icons.info_outline, kMuted);
    }
  }
}

class AdminComputersTab extends StatelessWidget {
  const AdminComputersTab({super.key});

  Future<void> _onTapPc(BuildContext context, Pc pc) async {
    if (!pc.available) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Free ${pc.label}?'),
          content: Text(
            'Currently assigned to ${pc.assignedTo ?? 'a student'}. Mark ${pc.label} as available?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Mark available'),
            ),
          ],
        ),
      );
      if (ok == true) {
        app.freePc(pc);
        if (context.mounted) toast(context, '${pc.label} is now available.');
      }
      return;
    }

    final students = app.students;
    if (students.isEmpty) {
      toast(context, 'No registered students yet.');
      return;
    }

    AppUser selected = students.first;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                pc.label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AppUser>(
                initialValue: selected,
                decoration: const InputDecoration(labelText: 'Select student'),
                items: students
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text('${s.name} (${s.studentId})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => selected = v);
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final err = app.assignPc(pc, selected);
                  Navigator.pop(ctx);
                  if (err != null) {
                    toast(context, err);
                  } else {
                    toast(context, 'Assigned ${pc.label} to ${selected.name}.');
                  }
                },
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Assign PC (mark unavailable)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final availCount = app.pcs.where((p) => p.available).length;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LCard(
            child: Row(
              children: [
                const Icon(Icons.computer, size: 32, color: kTeal),
                const SizedBox(width: 14),
                Text(
                  '$availCount of ${app.pcs.length} PCs available',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          const NoteCard(
            Icons.info_outline,
            '1 student = 1 PC only. Tap a PC to assign it to a student or to mark it available again.',
          ),
          const SectionTitle('All computers'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: app.pcs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (ctx, i) {
              final pc = app.pcs[i];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _onTapPc(ctx, pc),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: pc.available ? kGood : kBad,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        pc.label,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      pc.available
                          ? const StatusChip(
                              'Available',
                              Icons.check_circle_outline,
                              kGood,
                            )
                          : const StatusChip('Unavailable', Icons.block, kBad),
                      if (!pc.available && pc.assignedTo != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          pc.assignedTo!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: kMuted),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    });
  }
}

class AdminRoomsTab extends StatelessWidget {
  const AdminRoomsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final pendingBookings = app.appointments
          .where((a) => a.status == RoomBookingStatus.pendingApproval)
          .toList();
      final pendingCancels = app.appointments
          .where((a) => a.status == RoomBookingStatus.cancelPending)
          .toList();
      final upcoming = app.upcomingAppointments();

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NoteCard(
            Icons.schedule,
            'Rooms are open Mon–Sat, 8:00 AM–6:00 PM (max 3 hours). Review pending bookings and cancellation requests below.',
          ),
          SectionTitle('Pending room bookings (${pendingBookings.length})'),
          if (pendingBookings.isEmpty)
            const EmptyState(
              Icons.event_available,
              'No room bookings waiting for approval.',
            )
          else
            for (final a in pendingBookings) ...[
              Builder(
                builder: (context) {
                  final room = app.roomById(a.roomId);
                  final st = app.userByEmail(a.studentEmail);
                  return LCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${room.name} — ${st.name} (${st.studentId})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kInk,
                          ),
                        ),
                        Text(
                          '${fmtDate(a.start)}, ${fmtTime(a.start)} to ${fmtTime(a.end)} (${a.people} people)',
                          style: const TextStyle(color: kMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                app.declineRoomBooking(a);
                                toast(context, 'Room booking declined.');
                              },
                              child: const Text('Decline'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () {
                                app.approveRoomBooking(a);
                                toast(
                                  context,
                                  'Room booking approved; student notified.',
                                );
                              },
                              child: const Text('Approve'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          SectionTitle('Cancellation requests (${pendingCancels.length})'),
          if (pendingCancels.isEmpty)
            const EmptyState(
              Icons.check_circle_outline,
              'No pending room cancellations.',
            )
          else
            for (final a in pendingCancels) ...[
              Builder(
                builder: (context) {
                  final room = app.roomById(a.roomId);
                  final st = app.userByEmail(a.studentEmail);
                  return LCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${room.name} — ${st.name}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kInk,
                          ),
                        ),
                        Text(
                          '${fmtDate(a.start)}, ${fmtTime(a.start)} to ${fmtTime(a.end)}',
                          style: const TextStyle(color: kMuted, fontSize: 14),
                        ),
                        if (a.cancelReason != null)
                          Text(
                            'Reason: ${a.cancelReason}',
                            style: const TextStyle(color: kBad, fontSize: 13),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                app.rejectRoomCancellation(a);
                                toast(
                                  context,
                                  'Cancellation rejected; booking kept.',
                                );
                              },
                              child: const Text('Keep booking'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () {
                                app.approveRoomCancellation(a);
                                toast(
                                  context,
                                  'Room cancellation approved; student notified.',
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: kBad,
                              ),
                              child: const Text('Approve cancel'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          SectionTitle('All upcoming appointments (${upcoming.length})'),
          if (upcoming.isEmpty)
            const EmptyState(Icons.event_note, 'No upcoming appointments.')
          else
            for (final a in upcoming) ...[
              Builder(
                builder: (context) {
                  final room = app.roomById(a.roomId);
                  final st = app.userByEmail(a.studentEmail);
                  return LCard(
                    child: Row(
                      children: [
                        const Icon(Icons.meeting_room, color: kTeal),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${room.name} (${_roomTypeLabel(room.type)})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: kInk,
                                ),
                              ),
                              Text(
                                '${fmtDate(a.start)}, ${fmtTime(a.start)} to ${fmtTime(a.end)}',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${a.people} people | ${st.name}',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusChip(
                          a.status == RoomBookingStatus.approved
                              ? 'Approved'
                              : a.status == RoomBookingStatus.cancelPending
                              ? 'Cancel pending'
                              : 'Pending',
                          Icons.info_outline,
                          a.status == RoomBookingStatus.approved
                              ? kGood
                              : kWarn,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          const SectionTitle('Rooms'),
          for (final room in app.rooms) ...[
            Builder(
              builder: (context) {
                final booked = app.appointmentsOfRoom(room.id);
                return LCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              room.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: kInk,
                              ),
                            ),
                          ),
                          StatusChip(
                            _roomTypeLabel(room.type),
                            Icons.meeting_room,
                            kTeal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        room.description,
                        style: const TextStyle(color: kMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Capacity: ${room.capacity} people | Max 3 hours',
                        style: const TextStyle(color: kMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      if (booked.isEmpty)
                        const Text(
                          'No upcoming bookings. Free to book.',
                          style: TextStyle(
                            color: kGood,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        )
                      else ...[
                        const Text(
                          'Already booked:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: kInk,
                          ),
                        ),
                        for (final b in booked)
                          Text(
                            '${fmtDate(b.start)}, ${fmtTime(b.start)} to ${fmtTime(b.end)}',
                            style: const TextStyle(fontSize: 13, color: kMuted),
                          ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      );
    });
  }

  String _roomTypeLabel(RoomType t) {
    switch (t) {
      case RoomType.meeting:
        return 'Meeting';
      case RoomType.group:
        return 'Group study';
      case RoomType.quiet:
        return 'Quiet';
    }
  }
}

class AdminStudentsTab extends StatelessWidget {
  const AdminStudentsTab({super.key});

  void _openActivitySheet(BuildContext context, AppUser student) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Observe((context) {
          final acts = app.activitiesOf(student.email);
          final maxHeight = MediaQuery.of(ctx).size.height * 0.72;
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: kLine,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: kInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Activity history',
                          style: TextStyle(fontSize: 15, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: kLine),
                  Flexible(
                    child: acts.isEmpty
                        ? const EmptyState(
                            Icons.history,
                            'No activity history yet.',
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                            itemCount: acts.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final a = acts[index];
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Icon(a.icon, color: kTeal, size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          a.text,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            height: 1.35,
                                            color: kInk,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          fmtStamp(a.time),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: kMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Observe((context) {
      final list = app.students;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NoteCard(
            Icons.flag,
            'Students with 3 or more cancelled book requests are flagged. They may be booking books without picking them up.',
          ),
          if (list.isEmpty)
            const EmptyState(Icons.group_off, 'No student accounts yet.')
          else
            for (final s in list) ...[
              Builder(
                builder: (context) {
                  final reqCount = app.requestsOf(s.email).length;
                  final cCount = app.cancelCount(s.email);
                  final flagged = cCount >= AppState.cancelLimit;
                  return LCard(
                    onTap: () => _openActivitySheet(context, s),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: flagged ? kBad : kTeal,
                          child: Text(
                            initialFor(s.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: kInk,
                                ),
                              ),
                              Text(
                                '${s.email} | ${s.studentId}',
                                style: const TextStyle(
                                  color: kMuted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    '$reqCount request${reqCount == 1 ? '' : 's'}',
                                    Icons.menu_book,
                                    kTeal,
                                  ),
                                  StatusChip(
                                    'Cancelled $cCount time${cCount == 1 ? '' : 's'}',
                                    Icons.history,
                                    flagged ? kBad : kMuted,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: kMuted),
                      ],
                    ),
                  );
                },
              ),
            ],
        ],
      );
    });
  }
}
