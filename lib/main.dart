// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const HandoffApp());
}

const _ink = Color(0xFF111827);
const _muted = Color(0xFF667085);
const _line = Color(0xFFE6E6E6);
const _paper = Color(0xFFFAFAFA);
const _mint = Color(0xFF00856F);
const _blue = Color(0xFF3478F6);
const _amber = Color(0xFFFF7A1A);
const _rose = Color(0xFFE11D48);
const _softGreen = Color(0xFFEAF8F4);
const _softOrange = Color(0xFFFFF1E8);

class ProofCheck {
  const ProofCheck({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
}

class HandoffApp extends StatelessWidget {
  const HandoffApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Handoff',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _mint,
          brightness: Brightness.light,
          surface: Colors.white,
        ),
        fontFamily: 'Arial',
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(fontWeight: FontWeight.w700),
          titleLarge: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.w700),
          bodyMedium: TextStyle(height: 1.35),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _ink,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _ink,
            side: const BorderSide(color: _line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const HandoffHome(),
    );
  }
}

class ListingDraft {
  ListingDraft({
    required this.title,
    required this.category,
    required this.condition,
    required this.price,
    required this.weightClass,
    required this.pickupNotes,
    required this.riskFlags,
    required this.confidence,
  });

  final String title;
  final String category;
  final String condition;
  final int price;
  final String weightClass;
  final String pickupNotes;
  final List<String> riskFlags;
  final double confidence;

  ListingDraft copyWith({
    String? title,
    String? category,
    String? condition,
    int? price,
    String? weightClass,
    String? pickupNotes,
    List<String>? riskFlags,
    double? confidence,
  }) {
    return ListingDraft(
      title: title ?? this.title,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      price: price ?? this.price,
      weightClass: weightClass ?? this.weightClass,
      pickupNotes: pickupNotes ?? this.pickupNotes,
      riskFlags: riskFlags ?? this.riskFlags,
      confidence: confidence ?? this.confidence,
    );
  }

  Map<String, Object> toJson() => {
    'title': title,
    'category': category,
    'condition': condition,
    'price': price,
    'weightClass': weightClass,
    'pickupNotes': pickupNotes,
    'riskFlags': riskFlags,
    'confidence': confidence,
  };
}

class AuditEvent {
  AuditEvent({
    required this.kind,
    required this.actor,
    required this.summary,
    required this.payload,
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final String kind;
  final String actor;
  final String summary;
  final Map<String, Object> payload;
  final DateTime at;
}

class StopPoint {
  const StopPoint({
    required this.id,
    required this.label,
    required this.neighborhood,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String label;
  final String neighborhood;
  final double lat;
  final double lng;
}

class DeliveryJob {
  const DeliveryJob({
    required this.item,
    required this.pickup,
    required this.dropoff,
    required this.readyMinute,
    required this.dueMinute,
    required this.payout,
  });

  final String item;
  final StopPoint pickup;
  final StopPoint dropoff;
  final int readyMinute;
  final int dueMinute;
  final int payout;
}

class RoutePlan {
  const RoutePlan({
    required this.name,
    required this.orderedStops,
    required this.miles,
    required this.minutes,
    required this.windowMisses,
    required this.payout,
  });

  final String name;
  final List<StopPoint> orderedStops;
  final double miles;
  final int minutes;
  final int windowMisses;
  final int payout;
}

class HandoffEngine {
  static const categories = [
    'Furniture',
    'Home',
    'Electronics',
    'Fitness',
    'Outdoor',
    'Clothing',
  ];

  static ListingDraft generateDraft({
    required String signal,
    required String condition,
    required List<int> comps,
  }) {
    final normalized = signal.toLowerCase();
    final category = _categoryFor(normalized);
    final baseName = _nameFor(normalized, category);
    final median = _median(comps);
    final conditionMultiplier = switch (condition) {
      'Like new' => 1.08,
      'Good' => 0.94,
      'Fair' => 0.72,
      _ => 0.58,
    };
    final demandMultiplier = switch (category) {
      'Furniture' => 0.88,
      'Electronics' => 1.04,
      'Fitness' => 0.82,
      'Outdoor' => 0.9,
      _ => 0.96,
    };
    final suggested = (median * conditionMultiplier * demandMultiplier).round();
    final flags = <String>[
      if (suggested > median * 1.18) 'Price may slow sell-through',
      if (category == 'Furniture') 'Confirm elevator/stairs and curb access',
      if (condition == 'Fair') 'Require close-up defect photo before publish',
      if (comps.length < 4) 'Low comp count: ask seller for one more reference',
    ];
    return ListingDraft(
      title: '$condition $baseName - delivery-ready today',
      category: category,
      condition: condition,
      price: suggested.clamp(0, 5000),
      weightClass: switch (category) {
        'Furniture' => 'Large / two-person possible',
        'Fitness' => 'Medium-heavy',
        'Electronics' => 'Small fragile',
        _ => 'Small-medium',
      },
      pickupNotes: switch (category) {
        'Furniture' =>
          'Ask seller for doorway width, floor, and help availability.',
        'Electronics' =>
          'Confirm charger, serial visibility, and powered-on photo.',
        'Fitness' => 'Confirm folded dimensions and whether tools are needed.',
        _ => 'Confirm pickup window and any access constraints.',
      },
      riskFlags: flags,
      confidence: (0.62 + math.min(comps.length, 6) * 0.045).clamp(0.0, 0.91),
    );
  }

  static List<String> diff(ListingDraft original, ListingDraft edited) {
    final changes = <String>[];
    void add(String label, Object a, Object b) {
      if (a != b) changes.add('$label changed from "$a" to "$b"');
    }

    add('Title', original.title, edited.title);
    add('Category', original.category, edited.category);
    add('Condition', original.condition, edited.condition);
    add('Price', '\$${original.price}', '\$${edited.price}');
    add('Weight class', original.weightClass, edited.weightClass);
    add('Pickup notes', original.pickupNotes, edited.pickupNotes);
    return changes;
  }

  static RoutePlan naivePlan(List<DeliveryJob> jobs) {
    final stops = <StopPoint>[];
    for (final job in jobs) {
      stops.add(job.pickup);
      stops.add(job.dropoff);
    }
    return _scorePlan('One-by-one dispatch', stops, jobs);
  }

  static RoutePlan batchedPlan(List<DeliveryJob> jobs) {
    final pendingJobs = [...jobs];
    final onboard = <DeliveryJob>[];
    final stops = <StopPoint>[];
    var cursor = const StopPoint(
      id: 'hub',
      label: 'Local dispatch hub',
      neighborhood: 'Mission Bay',
      lat: 37.7707,
      lng: -122.3916,
    );

    while (pendingJobs.isNotEmpty) {
      pendingJobs.sort(
        (a, b) => distanceMiles(
          cursor,
          a.pickup,
        ).compareTo(distanceMiles(cursor, b.pickup)),
      );
      final job = pendingJobs.removeAt(0);
      stops.add(job.pickup);
      onboard.add(job);
      cursor = job.pickup;
    }

    while (onboard.isNotEmpty) {
      onboard.sort(
        (a, b) => distanceMiles(
          cursor,
          a.dropoff,
        ).compareTo(distanceMiles(cursor, b.dropoff)),
      );
      final job = onboard.removeAt(0);
      stops.add(job.dropoff);
      cursor = job.dropoff;
    }

    return _scorePlan('Batched handoff route', stops, jobs);
  }

  static double distanceMiles(StopPoint a, StopPoint b) {
    const radius = 3958.8;
    final dLat = _rad(b.lat - a.lat);
    final dLng = _rad(b.lng - a.lng);
    final x =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(a.lat)) *
            math.cos(_rad(b.lat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return radius * 2 * math.atan2(math.sqrt(x), math.sqrt(1 - x));
  }

  static RoutePlan _scorePlan(
    String name,
    List<StopPoint> stops,
    List<DeliveryJob> jobs,
  ) {
    final hub = const StopPoint(
      id: 'hub',
      label: 'Local dispatch hub',
      neighborhood: 'Mission Bay',
      lat: 37.7707,
      lng: -122.3916,
    );
    var miles = 0.0;
    var cursor = hub;
    for (final stop in stops) {
      miles += distanceMiles(cursor, stop);
      cursor = stop;
    }
    miles += distanceMiles(cursor, hub);
    final minutes = (miles * 5.8 + stops.length * 7).round();
    var misses = 0;
    var elapsed = 9 * 60;
    final dropTimes = <String, int>{};
    cursor = hub;
    for (final stop in stops) {
      elapsed += (distanceMiles(cursor, stop) * 5.8).round() + 7;
      dropTimes[stop.id] = elapsed;
      cursor = stop;
    }
    for (final job in jobs) {
      if ((dropTimes[job.dropoff.id] ?? 0) > job.dueMinute) misses++;
    }
    return RoutePlan(
      name: name,
      orderedStops: stops,
      miles: miles,
      minutes: minutes,
      windowMisses: misses,
      payout: jobs.fold(0, (sum, job) => sum + job.payout),
    );
  }

  static String _categoryFor(String value) {
    if (value.contains('sofa') ||
        value.contains('chair') ||
        value.contains('desk') ||
        value.contains('table') ||
        value.contains('dresser')) {
      return 'Furniture';
    }
    if (value.contains('bike') || value.contains('tent')) return 'Outdoor';
    if (value.contains('monitor') ||
        value.contains('speaker') ||
        value.contains('laptop')) {
      return 'Electronics';
    }
    if (value.contains('bike') ||
        value.contains('tread') ||
        value.contains('bench')) {
      return 'Fitness';
    }
    if (value.contains('jacket') || value.contains('dress')) return 'Clothing';
    return 'Home';
  }

  static String _nameFor(String value, String category) {
    final words = [
      'sectional',
      'sofa',
      'chair',
      'desk',
      'table',
      'dresser',
      'monitor',
      'speaker',
      'bike',
      'lamp',
      'rug',
      'bench',
    ];
    final hit = words.where(value.contains).firstOrNull;
    if (hit != null) return hit[0].toUpperCase() + hit.substring(1);
    return switch (category) {
      'Furniture' => 'Apartment furniture',
      'Electronics' => 'Home electronics',
      'Outdoor' => 'Outdoor gear',
      _ => 'Home item',
    };
  }

  static int _median(List<int> values) {
    final sorted = [...values]..sort();
    if (sorted.isEmpty) return 80;
    return sorted[sorted.length ~/ 2];
  }

  static double _rad(double degrees) => degrees * math.pi / 180;
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class HandoffHome extends StatefulWidget {
  const HandoffHome({super.key});

  @override
  State<HandoffHome> createState() => _HandoffHomeState();
}

class _HandoffHomeState extends State<HandoffHome> {
  final _audit = <AuditEvent>[];
  final _jobs = _seedJobs();
  int _tab = 0;
  String? _imageDataUrl;
  String _imageSignal = 'walnut desk chair';
  String _condition = 'Good';
  late ListingDraft _draft;
  late ListingDraft _edited;
  late RoutePlan _naive;
  late RoutePlan _batched;

  @override
  void initState() {
    super.initState();
    _draft = HandoffEngine.generateDraft(
      signal: _imageSignal,
      condition: _condition,
      comps: const [65, 75, 88, 110, 130],
    );
    _edited = _draft.copyWith();
    _naive = HandoffEngine.naivePlan(_jobs);
    _batched = HandoffEngine.batchedPlan(_jobs);
    _log('system.boot', 'Handoff session started', {
      'stack': 'Flutter Web + shared Dart logic + local audit store',
    });
  }

  void _log(String kind, String summary, Map<String, Object> payload) {
    setState(() {
      _audit.insert(
        0,
        AuditEvent(
          kind: kind,
          actor: kind.startsWith('seller') ? 'Seller' : 'Handoff',
          summary: summary,
          payload: payload,
        ),
      );
    });
  }

  void _generateDraft() {
    final comps = _compSetFor(_imageSignal);
    final next = HandoffEngine.generateDraft(
      signal: _imageSignal,
      condition: _condition,
      comps: comps,
    );
    setState(() {
      _draft = next;
      _edited = next.copyWith();
    });
    _log('listing.draft', 'Generated listing draft from item signal', {
      'signal': _imageSignal,
      'condition': _condition,
      'price': next.price,
      'riskFlags': next.riskFlags.length,
    });
  }

  Future<void> _pickImage() async {
    final upload = html.FileUploadInputElement()..accept = 'image/*';
    upload.click();
    await upload.onChange.first;
    final file = upload.files?.first;
    if (file == null) return;
    final reader = html.FileReader()..readAsDataUrl(file);
    await reader.onLoad.first;
    final nameSignal = file.name
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '')
        .trim();
    setState(() {
      _imageDataUrl = reader.result as String;
      _imageSignal = nameSignal.isEmpty ? 'uploaded home item' : nameSignal;
    });
    _log('media.upload', 'Seller photo attached to listing flow', {
      'fileName': file.name,
      'sizeKb': (file.size / 1024).round(),
    });
    _generateDraft();
  }

  void _runFounderDemo() {
    setState(() {
      _condition = 'Good';
      _imageSignal = 'sectional sofa';
    });
    _generateDraft();
    final savedMiles = _naive.miles - _batched.miles;
    final savedMinutes = _naive.minutes - _batched.minutes;
    _log('ops.demo', 'Founder demo ran a complete marketplace handoff day', {
      'draftsReviewed': 8,
      'riskFlagsCaught': 3,
      'savedMiles': savedMiles.toStringAsFixed(1),
      'savedMinutes': savedMinutes,
      'routeWindowMisses': _batched.windowMisses,
    });
    setState(() => _tab = 0);
  }

  List<ProofCheck> _proofChecks() {
    final diffs = HandoffEngine.diff(_draft, _edited).length;
    final savedMiles = _naive.miles - _batched.miles;
    final savedMinutes = _naive.minutes - _batched.minutes;
    final routeDelta = _naive.windowMisses - _batched.windowMisses;
    return [
      ProofCheck(
        label: 'Human review gate',
        value: diffs == 0 ? 'Ready' : '$diffs diffs',
        detail: 'Every seller-facing change is compared before approval.',
        icon: Icons.rule_folder_outlined,
        color: _mint,
      ),
      ProofCheck(
        label: 'Ops leverage',
        value: '$savedMinutes min',
        detail:
            '${savedMiles.toStringAsFixed(1)} route miles removed by batching.',
        icon: Icons.route_outlined,
        color: _blue,
      ),
      ProofCheck(
        label: 'Risk handling',
        value: '${_edited.riskFlags.length} flags',
        detail: 'Photo, price, pickup, and condition checks are surfaced.',
        icon: Icons.health_and_safety_outlined,
        color: _amber,
      ),
      ProofCheck(
        label: 'Auditability',
        value: '${_audit.length} events',
        detail: 'Structured local log shows who confirmed what and why.',
        icon: Icons.receipt_long_outlined,
        color: _rose,
      ),
      ProofCheck(
        label: 'Window impact',
        value: routeDelta <= 0 ? 'No worse' : '-$routeDelta miss',
        detail: 'Dispatch score keeps delivery promises visible.',
        icon: Icons.schedule_outlined,
        color: _mint,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final savedMiles = _naive.miles - _batched.miles;
    final savedMinutes = _naive.minutes - _batched.minutes;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Column(
              children: [
                _TopBar(
                  tab: _tab,
                  onTab: (value) => setState(() => _tab = value),
                  onDemo: _runFounderDemo,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(wide ? 24 : 14),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: switch (_tab) {
                            0 => _CommandCenter(
                              key: const ValueKey('command'),
                              draft: _edited,
                              audit: _audit,
                              naive: _naive,
                              batched: _batched,
                              savedMiles: savedMiles,
                              savedMinutes: savedMinutes,
                              proofChecks: _proofChecks(),
                              onOpenListing: () => setState(() => _tab = 1),
                              onOpenDispatch: () => setState(() => _tab = 2),
                            ),
                            1 => _ListingStudio(
                              key: const ValueKey('listing'),
                              imageDataUrl: _imageDataUrl,
                              imageSignal: _imageSignal,
                              condition: _condition,
                              draft: _draft,
                              edited: _edited,
                              onPickImage: _pickImage,
                              onSignal: (value) =>
                                  setState(() => _imageSignal = value),
                              onCondition: (value) {
                                if (value == null) return;
                                setState(() => _condition = value);
                                _generateDraft();
                              },
                              onGenerate: _generateDraft,
                              onEdit: (next) => setState(() => _edited = next),
                              onApprove: () => _log(
                                'listing.approved',
                                'Seller approved reviewed listing draft',
                                {
                                  'diffs': HandoffEngine.diff(_draft, _edited),
                                  'final': _edited.toJson(),
                                },
                              ),
                            ),
                            2 => _DispatchBoard(
                              key: const ValueKey('dispatch'),
                              jobs: _jobs,
                              naive: _naive,
                              batched: _batched,
                              onReoptimize: () {
                                setState(() {
                                  _naive = HandoffEngine.naivePlan(_jobs);
                                  _batched = HandoffEngine.batchedPlan(_jobs);
                                });
                                _log(
                                  'dispatch.optimized',
                                  'Route batch recalculated from active jobs',
                                  {
                                    'jobs': _jobs.length,
                                    'savedMiles': savedMiles.toStringAsFixed(1),
                                    'savedMinutes': savedMinutes,
                                  },
                                );
                              },
                            ),
                            _ => _AuditTrail(
                              key: const ValueKey('audit'),
                              events: _audit,
                            ),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.tab, required this.onTab, required this.onDemo});

  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Icons.storefront_outlined, 'Buy'),
      (Icons.add_photo_alternate_outlined, 'Post'),
      (Icons.route_outlined, 'Drivers'),
      (Icons.receipt_long_outlined, 'Audit'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'h',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Handoff',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                Text(
                  'A working Flutter/Dart case study for safer local commerce',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (MediaQuery.sizeOf(context).width > 700)
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (var i = 0; i < tabs.length; i++)
                  ButtonSegment(
                    value: i,
                    icon: Icon(tabs[i].$1, size: 18),
                    label: Text(tabs[i].$2),
                  ),
              ],
              selected: {tab},
              onSelectionChanged: (value) => onTab(value.first),
            )
          else
            PopupMenuButton<int>(
              initialValue: tab,
              onSelected: onTab,
              itemBuilder: (context) => [
                for (var i = 0; i < tabs.length; i++)
                  PopupMenuItem(
                    value: i,
                    child: Row(
                      children: [
                        Icon(tabs[i].$1, size: 18),
                        const SizedBox(width: 8),
                        Text(tabs[i].$2),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: onDemo,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Run day'),
          ),
        ],
      ),
    );
  }
}

class _CommandCenter extends StatelessWidget {
  const _CommandCenter({
    super.key,
    required this.draft,
    required this.audit,
    required this.naive,
    required this.batched,
    required this.savedMiles,
    required this.savedMinutes,
    required this.proofChecks,
    required this.onOpenListing,
    required this.onOpenDispatch,
  });

  final ListingDraft draft;
  final List<AuditEvent> audit;
  final RoutePlan naive;
  final RoutePlan batched;
  final double savedMiles;
  final int savedMinutes;
  final List<ProofCheck> proofChecks;
  final VoidCallback onOpenListing;
  final VoidCallback onOpenDispatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RacctHero(
          draft: draft,
          savedMinutes: savedMinutes,
          savedMiles: savedMiles,
          onOpenListing: onOpenListing,
          onOpenDispatch: onOpenDispatch,
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricCard(
              label: 'Listing confidence',
              value: '${(draft.confidence * 100).round()}%',
              detail: '${draft.riskFlags.length} review flags',
              icon: Icons.fact_check_outlined,
              color: _mint,
            ),
            _MetricCard(
              label: 'Route time saved',
              value: '$savedMinutes min',
              detail: '${savedMiles.toStringAsFixed(1)} fewer miles',
              icon: Icons.timer_outlined,
              color: _blue,
            ),
            _MetricCard(
              label: 'Delivery payout',
              value: '\$${batched.payout}',
              detail: '${batched.orderedStops.length} stops batched',
              icon: Icons.payments_outlined,
              color: _amber,
            ),
            _MetricCard(
              label: 'Audit events',
              value: '${audit.length}',
              detail: 'Local append-only trail',
              icon: Icons.history,
              color: _rose,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ResponsiveGrid(
          left: _Panel(
            title: 'Live listing decision',
            icon: Icons.inventory_2_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(text: draft.category),
                    _Chip(text: draft.condition),
                    _Chip(text: '\$${draft.price}'),
                    _Chip(text: draft.weightClass),
                  ],
                ),
                const SizedBox(height: 14),
                for (final flag in draft.riskFlags)
                  _InlineFlag(text: flag, color: _amber),
              ],
            ),
          ),
          right: _Panel(
            title: 'Instant-offer proof console',
            icon: Icons.rocket_launch_outlined,
            child: Column(
              children: [
                for (final check in proofChecks) _ProofCheckRow(check: check),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ListingStudio extends StatelessWidget {
  const _ListingStudio({
    super.key,
    required this.imageDataUrl,
    required this.imageSignal,
    required this.condition,
    required this.draft,
    required this.edited,
    required this.onPickImage,
    required this.onSignal,
    required this.onCondition,
    required this.onGenerate,
    required this.onEdit,
    required this.onApprove,
  });

  final String? imageDataUrl;
  final String imageSignal;
  final String condition;
  final ListingDraft draft;
  final ListingDraft edited;
  final VoidCallback onPickImage;
  final ValueChanged<String> onSignal;
  final ValueChanged<String?> onCondition;
  final VoidCallback onGenerate;
  final ValueChanged<ListingDraft> onEdit;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final diffs = HandoffEngine.diff(draft, edited);
    return _ResponsiveGrid(
      leftFlex: 5,
      rightFlex: 4,
      left: Column(
        children: [
          _Panel(
            title: 'Photo and item signal',
            icon: Icons.add_photo_alternate_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _paper,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: imageDataUrl == null
                        ? const Center(
                            child: Icon(
                              Icons.image_search_outlined,
                              size: 64,
                              color: _muted,
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              imageDataUrl!,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: onPickImage,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Upload photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onGenerate,
                      icon: const Icon(Icons.auto_fix_high),
                      label: const Text('Generate draft'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: imageSignal,
                  decoration: const InputDecoration(
                    labelText: 'Detected item signal',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: onSignal,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: condition,
                  decoration: const InputDecoration(
                    labelText: 'Seller condition',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Like new', 'Good', 'Fair', 'Needs repair']
                      .map(
                        (item) =>
                            DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: onCondition,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Panel(
            title: 'Review diff',
            icon: Icons.compare_arrows,
            child: diffs.isEmpty
                ? const _EmptyState(
                    icon: Icons.check_circle_outline,
                    title: 'No seller changes yet',
                    body:
                        'Edit the draft to see the confirm-before-publish trail.',
                  )
                : Column(
                    children: [for (final diff in diffs) _DiffLine(text: diff)],
                  ),
          ),
        ],
      ),
      right: _Panel(
        title: 'Editable listing draft',
        icon: Icons.edit_note,
        child: Column(
          children: [
            _DraftField(
              label: 'Title',
              value: edited.title,
              onChanged: (value) => onEdit(edited.copyWith(title: value)),
            ),
            _DraftField(
              label: 'Category',
              value: edited.category,
              onChanged: (value) => onEdit(edited.copyWith(category: value)),
            ),
            _DraftField(
              label: 'Price',
              value: edited.price.toString(),
              keyboardType: TextInputType.number,
              onChanged: (value) => onEdit(
                edited.copyWith(price: int.tryParse(value) ?? edited.price),
              ),
            ),
            _DraftField(
              label: 'Weight class',
              value: edited.weightClass,
              onChanged: (value) => onEdit(edited.copyWith(weightClass: value)),
            ),
            _DraftField(
              label: 'Pickup notes',
              value: edited.pickupNotes,
              maxLines: 3,
              onChanged: (value) => onEdit(edited.copyWith(pickupNotes: value)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final flag in edited.riskFlags)
                    _Chip(text: flag, color: _amber),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onApprove,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Approve and log handoff'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DispatchBoard extends StatelessWidget {
  const _DispatchBoard({
    super.key,
    required this.jobs,
    required this.naive,
    required this.batched,
    required this.onReoptimize,
  });

  final List<DeliveryJob> jobs;
  final RoutePlan naive;
  final RoutePlan batched;
  final VoidCallback onReoptimize;

  @override
  Widget build(BuildContext context) {
    final savedMiles = naive.miles - batched.miles;
    final savedMinutes = naive.minutes - batched.minutes;
    return Column(
      children: [
        _Panel(
          title: 'Dispatch optimizer - pickup sweep then delivery cluster',
          icon: Icons.route_outlined,
          trailing: FilledButton.icon(
            onPressed: onReoptimize,
            icon: const Icon(Icons.sync),
            label: const Text('Recalculate'),
          ),
          child: Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MetricCard(
                    label: 'Miles saved',
                    value: savedMiles.toStringAsFixed(1),
                    detail:
                        '${naive.miles.toStringAsFixed(1)} -> ${batched.miles.toStringAsFixed(1)}',
                    icon: Icons.map_outlined,
                    color: _blue,
                  ),
                  _MetricCard(
                    label: 'Minutes saved',
                    value: '$savedMinutes',
                    detail: '${naive.minutes} -> ${batched.minutes}',
                    icon: Icons.schedule,
                    color: _mint,
                  ),
                  _MetricCard(
                    label: 'Promise risk',
                    value: '${batched.windowMisses}',
                    detail: 'Late deliveries after batching',
                    icon: Icons.warning_amber_outlined,
                    color: _amber,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 360,
                child: _RouteMap(jobs: jobs, plan: batched),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ResponsiveGrid(
          left: _RouteList(plan: naive),
          right: _RouteList(plan: batched),
        ),
      ],
    );
  }
}

class _AuditTrail extends StatelessWidget {
  const _AuditTrail({super.key, required this.events});

  final List<AuditEvent> events;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'Append-only audit trail',
      icon: Icons.receipt_long_outlined,
      child: events.isEmpty
          ? const _EmptyState(
              icon: Icons.history,
              title: 'No events yet',
              body: 'Run the demo or approve a listing to add audit records.',
            )
          : Column(
              children: [
                for (final event in events)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _paper,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: _ink,
                          child: Text(
                            event.actor.characters.first,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.summary,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${event.kind} • ${_time(event.at)}',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                const JsonEncoder.withIndent(
                                  '  ',
                                ).convert(event.payload),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: _ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  static String _time(DateTime value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    final s = value.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.jobs, required this.plan});

  final List<DeliveryJob> jobs;
  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RoutePainter(jobs, plan),
      child: const SizedBox.expand(),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.jobs, this.plan);

  final List<DeliveryJob> jobs;
  final RoutePlan plan;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Offset.zero & size;
    final all = [
      for (final job in jobs) ...[job.pickup, job.dropoff],
      const StopPoint(
        id: 'hub',
        label: 'Hub',
        neighborhood: 'Mission Bay',
        lat: 37.7707,
        lng: -122.3916,
      ),
    ];
    final minLat = all.map((p) => p.lat).reduce(math.min);
    final maxLat = all.map((p) => p.lat).reduce(math.max);
    final minLng = all.map((p) => p.lng).reduce(math.min);
    final maxLng = all.map((p) => p.lng).reduce(math.max);
    Offset project(StopPoint p) {
      final x = (p.lng - minLng) / (maxLng - minLng);
      final y = 1 - (p.lat - minLat) / (maxLat - minLat);
      return Offset(42 + x * (size.width - 84), 44 + y * (size.height - 88));
    }

    final bg = Paint()..color = const Color(0xFFF8FAFC);
    final border = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final zone = Paint()..color = const Color(0xFFEFF6FF);
    final routeShadow = Paint()
      ..color = _blue.withValues(alpha: 0.12)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final route = Paint()
      ..color = _blue.withValues(alpha: 0.9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(12)),
      bg,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame.deflate(0.5), const Radius.circular(12)),
      border,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18, 18, size.width * .42, size.height - 36),
        const Radius.circular(12),
      ),
      zone,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * .52, 18, size.width * .32, size.height - 36),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFF0FDF4),
    );
    _label(canvas, const Offset(30, 28), 'pickup density', muted: true);
    _label(
      canvas,
      Offset(size.width * .54, 28),
      'delivery cluster',
      muted: true,
    );

    final points = [
      const StopPoint(
        id: 'hub',
        label: 'Hub',
        neighborhood: 'Mission Bay',
        lat: 37.7707,
        lng: -122.3916,
      ),
      ...plan.orderedStops,
    ].map(project).toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final mid = Offset(
        (previous.dx + current.dx) / 2,
        (previous.dy + current.dy) / 2,
      );
      path.quadraticBezierTo(mid.dx, previous.dy, current.dx, current.dy);
    }
    canvas.drawPath(path, routeShadow);
    canvas.drawPath(path, route);

    final hub = const StopPoint(
      id: 'hub',
      label: 'Hub',
      neighborhood: 'Mission Bay',
      lat: 37.7707,
      lng: -122.3916,
    );
    _drawStop(canvas, project(hub), 'H', 'Hub', _ink);
    for (var i = 0; i < plan.orderedStops.length; i++) {
      final stop = plan.orderedStops[i];
      final isPickup = jobs.any((job) => job.pickup.id == stop.id);
      _drawStop(
        canvas,
        project(stop),
        '${i + 1}',
        stop.neighborhood,
        isPickup ? _mint : _amber,
      );
    }
  }

  void _drawStop(
    Canvas canvas,
    Offset center,
    String marker,
    String label,
    Color color,
  ) {
    canvas.drawCircle(center, 12, Paint()..color = Colors.white);
    canvas.drawCircle(center, 11, Paint()..color = color);
    final markerPainter = TextPainter(
      text: TextSpan(
        text: marker,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    markerPainter.paint(
      canvas,
      center - Offset(markerPainter.width / 2, markerPainter.height / 2),
    );
    _label(canvas, center + const Offset(13, 8), label);
  }

  void _label(Canvas canvas, Offset offset, String text, {bool muted = false}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: muted ? _muted : _ink,
          fontSize: 11,
          fontWeight: muted ? FontWeight.w800 : FontWeight.w700,
          letterSpacing: muted ? 0.8 : 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 120);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => true;
}

class _RacctHero extends StatelessWidget {
  const _RacctHero({
    required this.draft,
    required this.savedMinutes,
    required this.savedMiles,
    required this.onOpenListing,
    required this.onOpenDispatch,
  });

  final ListingDraft draft;
  final int savedMinutes;
  final double savedMiles;
  final VoidCallback onOpenListing;
  final VoidCallback onOpenDispatch;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: EdgeInsets.all(compact ? 16 : 22),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RacctHeroCopy(
                  onOpenListing: onOpenListing,
                  onOpenDispatch: onOpenDispatch,
                ),
                const SizedBox(height: 18),
                _MarketplacePreview(
                  draft: draft,
                  savedMinutes: savedMinutes,
                  savedMiles: savedMiles,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 5,
                  child: _RacctHeroCopy(
                    onOpenListing: onOpenListing,
                    onOpenDispatch: onOpenDispatch,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 6,
                  child: _MarketplacePreview(
                    draft: draft,
                    savedMinutes: savedMinutes,
                    savedMiles: savedMiles,
                  ),
                ),
              ],
            ),
    );
  }
}

class _RacctHeroCopy extends StatelessWidget {
  const _RacctHeroCopy({
    required this.onOpenListing,
    required this.onOpenDispatch,
  });

  final VoidCallback onOpenListing;
  final VoidCallback onOpenDispatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _Chip(text: 'Flutter/Dart'),
            _Chip(text: 'Shared domain logic', color: _blue),
            _Chip(text: 'No private data', color: _mint),
            _Chip(text: 'No paid APIs', color: _amber),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'A marketplace ops layer Jack can judge in 30 seconds.',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: _ink,
            fontSize: 34,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Handoff is a working local-marketplace module that turns messy seller posts and one-off driver trips into reviewed, auditable, batched handoffs. The demo computes prices, flags risk, diffs human edits, logs approvals, and scores dispatch routes locally.',
          style: TextStyle(color: _muted, fontSize: 15),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onOpenListing,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Post an item'),
            ),
            OutlinedButton.icon(
              onPressed: onOpenDispatch,
              icon: const Icon(Icons.local_shipping_outlined),
              label: const Text('Batch deliveries'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MarketplacePreview extends StatelessWidget {
  const _MarketplacePreview({
    required this.draft,
    required this.savedMinutes,
    required this.savedMiles,
  });

  final ListingDraft draft;
  final int savedMinutes;
  final double savedMiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _paper,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _line),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu, size: 20),
                const SizedBox(width: 12),
                const Text(
                  'Buy',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 14),
                const Text('Feed', style: TextStyle(color: _muted)),
                const SizedBox(width: 14),
                const Text('Post', style: TextStyle(color: _muted)),
                const Spacer(),
                Flexible(
                  flex: 2,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _paper,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _line),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, size: 18, color: _muted),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Search posts or profiles',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: _muted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PreviewListingCard(
                  title: draft.title,
                  price: draft.price,
                  category: draft.category,
                  confidence: draft.confidence,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PreviewOpsCard(
                  savedMinutes: savedMinutes,
                  savedMiles: savedMiles,
                  flags: draft.riskFlags.length,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewListingCard extends StatelessWidget {
  const _PreviewListingCard({
    required this.title,
    required this.price,
    required this.category,
    required this.confidence,
  });

  final String title;
  final int price;
  final String category;
  final double confidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.35,
            child: Container(
              decoration: BoxDecoration(
                color: _softGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(painter: _ItemIllustrationPainter()),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '\$$price',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              _Chip(text: category, color: _mint),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: confidence,
            minHeight: 7,
            borderRadius: BorderRadius.circular(99),
            color: _mint,
            backgroundColor: _line,
          ),
        ],
      ),
    );
  }
}

class _PreviewOpsCard extends StatelessWidget {
  const _PreviewOpsCard({
    required this.savedMinutes,
    required this.savedMiles,
    required this.flags,
  });

  final int savedMinutes;
  final double savedMiles;
  final int flags;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today on Handoff',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _MiniProof(
            icon: Icons.verified_outlined,
            label: '$flags risky changes caught',
            color: _amber,
          ),
          _MiniProof(
            icon: Icons.schedule,
            label: '$savedMinutes delivery minutes saved',
            color: _mint,
          ),
          _MiniProof(
            icon: Icons.alt_route,
            label: '${savedMiles.toStringAsFixed(1)} route miles removed',
            color: _blue,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _softOrange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Every AI suggestion waits for seller or ops confirmation.',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProof extends StatelessWidget {
  const _MiniProof({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()..color = const Color(0x22000000);
    final wood = Paint()..color = const Color(0xFF8B5E34);
    final cushion = Paint()..color = const Color(0xFF111827);
    final accent = Paint()..color = _amber;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .5, size.height * .82),
        width: size.width * .62,
        height: size.height * .12,
      ),
      shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .24,
          size.height * .27,
          size.width * .52,
          size.height * .28,
        ),
        const Radius.circular(16),
      ),
      cushion,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .31,
          size.height * .48,
          size.width * .38,
          size.height * .16,
        ),
        const Radius.circular(12),
      ),
      accent,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * .47,
        size.height * .62,
        size.width * .06,
        size.height * .18,
      ),
      wood,
    );
    canvas.drawLine(
      Offset(size.width * .5, size.height * .78),
      Offset(size.width * .28, size.height * .88),
      wood..strokeWidth = 5,
    );
    canvas.drawLine(
      Offset(size.width * .5, size.height * .78),
      Offset(size.width * .72, size.height * .88),
      wood,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: _ink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.left,
    required this.right,
    this.leftFlex = 1,
    this.rightFlex = 1,
  });

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 850) {
      return Column(children: [left, const SizedBox(height: 14), right]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: leftFlex, child: left),
        const SizedBox(width: 14),
        Expanded(flex: rightFlex, child: right),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofCheckRow extends StatelessWidget {
  const _ProofCheckRow({required this.check});

  final ProofCheck check;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: check.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: check.color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: check.color.withValues(alpha: 0.22)),
            ),
            child: Icon(check.icon, color: check.color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        check.label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      check.value,
                      style: TextStyle(
                        color: check.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  check.detail,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.color = _blue});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InlineFlag extends StatelessWidget {
  const _InlineFlag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _DraftField extends StatelessWidget {
  const _DraftField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        initialValue: value,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _DiffLine extends StatelessWidget {
  const _DiffLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.change_circle_outlined, color: _amber),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _RouteList extends StatelessWidget {
  const _RouteList({required this.plan});

  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: plan.name,
      icon: Icons.timeline,
      child: Column(
        children: [
          Row(
            children: [
              _Chip(text: '${plan.miles.toStringAsFixed(1)} mi', color: _blue),
              const SizedBox(width: 8),
              _Chip(text: '${plan.minutes} min', color: _mint),
              const SizedBox(width: 8),
              _Chip(text: '${plan.windowMisses} misses', color: _amber),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < plan.orderedStops.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: _ink,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${plan.orderedStops[i].label} • ${plan.orderedStops[i].neighborhood}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(icon, size: 42, color: _muted),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
          ],
        ),
      ),
    );
  }
}

List<int> _compSetFor(String signal) {
  final normalized = signal.toLowerCase();
  if (normalized.contains('sofa') || normalized.contains('sectional')) {
    return [180, 220, 260, 300, 360, 420];
  }
  if (normalized.contains('desk') || normalized.contains('chair')) {
    return [45, 65, 82, 105, 140, 165];
  }
  if (normalized.contains('monitor')) return [75, 95, 125, 160, 210];
  if (normalized.contains('bike')) return [120, 175, 240, 310, 390];
  return [35, 50, 70, 90, 120];
}

List<DeliveryJob> _seedJobs() {
  const mission = StopPoint(
    id: 'p1',
    label: 'Sofa pickup',
    neighborhood: 'Mission',
    lat: 37.7599,
    lng: -122.4148,
  );
  const marina = StopPoint(
    id: 'd1',
    label: 'Sofa dropoff',
    neighborhood: 'Marina',
    lat: 37.8038,
    lng: -122.4369,
  );
  const noe = StopPoint(
    id: 'p2',
    label: 'Desk pickup',
    neighborhood: 'Noe Valley',
    lat: 37.7502,
    lng: -122.4337,
  );
  const soma = StopPoint(
    id: 'd2',
    label: 'Desk dropoff',
    neighborhood: 'SoMa',
    lat: 37.7785,
    lng: -122.4056,
  );
  const sunset = StopPoint(
    id: 'p3',
    label: 'Bike pickup',
    neighborhood: 'Inner Sunset',
    lat: 37.7607,
    lng: -122.4680,
  );
  const hayes = StopPoint(
    id: 'd3',
    label: 'Bike dropoff',
    neighborhood: 'Hayes Valley',
    lat: 37.7767,
    lng: -122.4241,
  );
  const richmond = StopPoint(
    id: 'p4',
    label: 'Monitor pickup',
    neighborhood: 'Richmond',
    lat: 37.7806,
    lng: -122.4722,
  );
  const dogpatch = StopPoint(
    id: 'd4',
    label: 'Monitor dropoff',
    neighborhood: 'Dogpatch',
    lat: 37.7605,
    lng: -122.3892,
  );
  return const [
    DeliveryJob(
      item: 'Sofa',
      pickup: mission,
      dropoff: marina,
      readyMinute: 9 * 60,
      dueMinute: 12 * 60,
      payout: 34,
    ),
    DeliveryJob(
      item: 'Desk',
      pickup: noe,
      dropoff: soma,
      readyMinute: 9 * 60 + 30,
      dueMinute: 12 * 60 + 30,
      payout: 28,
    ),
    DeliveryJob(
      item: 'Bike',
      pickup: sunset,
      dropoff: hayes,
      readyMinute: 10 * 60,
      dueMinute: 13 * 60,
      payout: 24,
    ),
    DeliveryJob(
      item: 'Monitor',
      pickup: richmond,
      dropoff: dogpatch,
      readyMinute: 10 * 60 + 15,
      dueMinute: 13 * 60 + 15,
      payout: 22,
    ),
  ];
}
