import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../shared/domain/app_repository.dart';
import '../../../shared/domain/models.dart';

class FirebaseAppRepository implements AppRepository {
  FirebaseAppRepository(this.db, this.functions, this.storage, this.auth) {
    _authSubscription = auth.authStateChanges().listen((_) => _bind());
    _bind();
  }

  final FirebaseFirestore db;
  final FirebaseFunctions functions;
  final FirebaseStorage storage;
  final FirebaseAuth auth;
  final _changes = StreamController<void>.broadcast();
  final _eventChanges = <String, StreamController<void>>{};
  final _subscriptions = <StreamSubscription<dynamic>>[];
  StreamSubscription<User?>? _authSubscription;
  String? _boundUid;
  @override
  bool get isDemo => false;
  @override
  Stream<void> get changes => _changes.stream;
  @override
  Stream<void> watchEvent(String id) =>
      (_eventChanges[id] ??= StreamController<void>.broadcast()).stream;

  User get _user {
    final user = auth.currentUser;
    if (user == null)
      throw const AppFailure('Sign in to continue.', code: 'unauthenticated');
    return user;
  }

  String get _uid => _user.uid;
  CollectionReference<Map<String, dynamic>> _eventSub(String id, String path) =>
      db.collection('events').doc(id).collection(path);

  void _bind() {
    final uid = auth.currentUser?.uid;
    if (uid == _boundUid) return;
    _boundUid = uid;
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    if (uid == null) return;
    for (final stream in [
      db.collection('users').doc(uid).snapshots(),
      db.collection('users').doc(uid).collection('notifications').snapshots(),
      db
          .collection('groups')
          .where('memberIds', arrayContains: uid)
          .snapshots(),
      db
          .collection('events')
          .where('participantIds', arrayContains: uid)
          .snapshots(),
    ]) {
      _subscriptions.add(
        stream.listen((_) {
          if (!_changes.isClosed) _changes.add(null);
        }),
      );
    }
  }

  Future<Map<String, dynamic>> _profile() async {
    final user = _user;
    final ref = db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      final now = FieldValue.serverTimestamp();
      await ref.set({
        'name': user.displayName ?? user.email?.split('@').first ?? 'Member',
        'email': user.email,
        'phone': user.phoneNumber,
        'upiId': null,
        'isAnonymous': user.isAnonymous,
        'groupIds': <String>[],
        'settings': {
          'pushEnabled': true,
          'emailEnabled': true,
          'locale': 'en-IN',
        },
        'createdAt': now,
        'updatedAt': now,
      });
      return (await ref.get()).data() ?? {};
    }
    return snap.data() ?? {};
  }

  DateTime _date(dynamic value, [DateTime? fallback]) => value is Timestamp
      ? value.toDate()
      : value is DateTime
      ? value
      : fallback ?? DateTime.now();
  double _money(dynamic paise) => (paise as num? ?? 0).toDouble() / 100;
  int _paise(double rupees) => (rupees * 100).round();

  Future<T> _call<T>(String name, [Map<String, dynamic>? data]) async {
    try {
      final result = await functions.httpsCallable(name).call<T>(data ?? {});
      return result.data;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'not-found' || e.code == 'unavailable') {
        throw AppFailure(
          'The Firebase backend function "$name" is not available. Deploy the AgreeGo Cloud Functions to enable this action.',
          code: e.code,
        );
      }
      throw AppFailure(
        e.message ?? 'Firebase function "$name" failed.',
        code: e.code,
      );
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _event(String id) async {
    final snap = await db.collection('events').doc(id).get();
    if (!snap.exists)
      throw const AppFailure(
        'This event could not be found.',
        code: 'not_found',
      );
    return snap;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _groupDoc(String id) async {
    final snap = await db.collection('groups').doc(id).get();
    if (!snap.exists)
      throw const AppFailure(
        'This group could not be found.',
        code: 'not_found',
      );
    return snap;
  }

  Group _groupFrom(
    String id,
    Map<String, dynamic> data,
    List<Member> members,
  ) => Group(
    id: id,
    name: data['name'] as String? ?? 'Group',
    emoji: data['emoji'] as String? ?? '👋',
    description: data['description'] as String? ?? '',
    inviteCode: data['inviteCode'] as String? ?? '',
    members: members,
  );

  Future<Group> _readGroup(DocumentSnapshot<Map<String, dynamic>> snap) async {
    final memberDocs = await snap.reference.collection('members').get();
    final members = memberDocs.docs.map((doc) {
      final m = doc.data();
      final role = m['role'] == 'owner'
          ? 'organizer'
          : m['role'] as String? ?? 'member';
      return Member(
        id: doc.id,
        name: m['displayName'] as String? ?? 'Member',
        role: role,
        responseStatus: m['status'] as String? ?? 'active',
      );
    }).toList();
    return _groupFrom(snap.id, snap.data() ?? {}, members);
  }

  @override
  Future<Workspace> loadWorkspace() async {
    final user = _user;
    final profile = await _profile();
    final groupsSnap = await db
        .collection('groups')
        .where('memberIds', arrayContains: user.uid)
        .get();
    final groups = await Future.wait(groupsSnap.docs.map(_readGroup));
    final eventSnaps = await db
        .collection('events')
        .where('participantIds', arrayContains: user.uid)
        .get();
    final events = await Future.wait(eventSnaps.docs.map(_readEvent));
    final noticesSnap = await db
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();
    final notices = noticesSnap.docs.map((doc) {
      final d = doc.data();
      final eventId = d['eventId'] as String?;
      return AppNotice(
        id: doc.id,
        title: d['title'] as String? ?? '',
        body: d['body'] as String? ?? '',
        route: eventId == null ? '/notifications' : '/events/$eventId',
        read: d['isRead'] as bool? ?? false,
        createdAt: _date(d['createdAt']),
      );
    }).toList();
    return Workspace(
      user: UserProfile(
        id: user.uid,
        name:
            profile['name'] as String? ??
            user.displayName ??
            user.email ??
            'Member',
        phone: profile['phone'] as String? ?? user.phoneNumber ?? '',
        upiId: profile['upiId'] as String? ?? '',
      ),
      groups: groups,
      events: events,
      notifications: notices,
    );
  }

  Future<PlanEvent> _readEvent(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) async {
    final d = snap.data() ?? {};
    final id = snap.id;
    final ideasSnap = await _eventSub(id, 'ideas').get();
    final ideas = ideasSnap.docs.map((doc) {
      final i = doc.data();
      final location = i['location'];
      final durationMinutes = i['durationMinutes'] as num?;
      final source = i['source'] as String? ?? 'member';
      return Idea(
        id: doc.id,
        title: i['title'] as String? ?? '',
        category: _ideaCategory(i['category'] as String? ?? 'other'),
        cost: _money(i['estCostPerHead']),
        location: location is Map
            ? location['name'] as String? ?? ''
            : location as String? ?? '',
        duration: durationMinutes == null
            ? ''
            : '${(durationMinutes / 60).toStringAsFixed(durationMinutes % 60 == 0 ? 0 : 1)} hours',
        source: source == 'ai_suggested' || source == 'ai_compromise'
            ? 'ai'
            : source,
        proposedBy: i['proposedBy'] as String? ?? '',
        notes: i['description'] as String? ?? '',
      );
    }).toList();
    final scoreDocs = await _eventSub(id, 'scores').get();
    final scoreById = {for (final doc in scoreDocs.docs) doc.id: doc.data()};
    final participantDocs = await _eventSub(id, 'participants').get();
    final participantNames = {
      for (final doc in participantDocs.docs)
        doc.id: doc.data()['displayName'] as String? ?? 'Member',
    };
    ideas.sort(
      (a, b) => ((scoreById[b.id]?['groupFitScore'] as num?) ?? 0).compareTo(
        (scoreById[a.id]?['groupFitScore'] as num?) ?? 0,
      ),
    );
    final planDocs = await _eventSub(id, 'plans').get();
    final lockedId = d['lockedPlanId'] as String?;
    final planId = lockedId ?? d['recommendedPlanId'] as String?;
    final planDoc =
        planDocs.docs.where((doc) => doc.id == planId).firstOrNull ??
        (planId == null ? planDocs.docs.firstOrNull : null);
    Plan? plan;
    var rsvps = <String, String>{};
    var payments = <Payment>[];
    String payee = '';
    if (planDoc != null) {
      final planData = planDoc.data();
      plan = Plan(
        id: planDoc.id,
        title: planData['title'] as String? ?? 'Plan',
        date: _date(planData['startAt']),
        location:
            (planData['venue'] as Map<String, dynamic>?)?['name'] as String? ??
            d['locationHint'] as String? ??
            'To be decided',
        costPerPerson: _money(planData['costPerHead']),
        fitScore: (planData['fitScore'] as num? ?? 0).toDouble(),
        splitMode: planData['splitType'] as String? ?? 'equal',
      );
      final rsvpDocs = await planDoc.reference.collection('rsvps').get();
      rsvps = {
        for (final r in rsvpDocs.docs)
          r.id: r.data()['status'] as String? ?? 'pending',
      };
      final paymentRef = planDoc.reference.collection('payments');
      final List<DocumentSnapshot<Map<String, dynamic>>> paymentDocs;
      if (d['organizerId'] == _uid) {
        paymentDocs = (await paymentRef.get()).docs;
      } else {
        final ownPayment = await paymentRef.doc(_uid).get();
        paymentDocs = ownPayment.exists ? [ownPayment] : [];
      }
      payments = paymentDocs.map((doc) {
        final paymentData = doc.data() ?? <String, dynamic>{};
        return Payment(
          id: doc.id,
          userId: paymentData['userId'] as String? ?? doc.id,
          name:
              participantNames[paymentData['userId'] as String? ?? doc.id] ??
              'Member',
          amount: _money(paymentData['amount']),
          status: paymentData['status'] as String? ?? 'pending',
          reference: paymentData['upiRefId'] as String? ?? '',
        );
      }).toList();
      payee = planData['payeeUpiId'] as String? ?? '';
    }
    final userId = _uid;
    final myConstraints = await _eventSub(
      id,
      'constraints',
    ).where('userId', isEqualTo: userId).get();
    final availability = await _eventSub(id, 'availability').doc(userId).get();
    final vote = await _eventSub(id, 'votes').doc(userId).get();
    final dRange = d['dateRange'] as Map<String, dynamic>? ?? {};
    final status = _status(d);
    final topIdea = d['topIdeaId'] as String?;
    final topScore = (d['topFitScore'] as num? ?? 0).toDouble();
    Recommendation? recommendation;
    if (topIdea != null && ideas.any((i) => i.id == topIdea)) {
      final selected = ideas.firstWhere((i) => i.id == topIdea);
      final score = scoreById[topIdea] ?? {};
      final bestSlot = score['bestSlot'] as Map<String, dynamic>? ?? {};
      recommendation = Recommendation(
        title: selected.title,
        score: topScore,
        costPerPerson: plan?.costPerPerson ?? selected.cost,
        date: plan?.date ?? _date(bestSlot['start'], _date(dRange['start'])),
        location: plan?.location == 'To be decided'
            ? selected.location
            : plan?.location ?? selected.location,
        attendeeCount: (score['attendableCount'] as num? ?? 0).toInt(),
        breakdown: (score['breakdown'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as num).toDouble()),
        ),
        explanations: (score['explanation'] as List? ?? [])
            .map((e) => e is Map ? e['text'] as String? ?? '' : e.toString())
            .toList(),
        runnerUps: ideas.where((i) => i.id != topIdea).take(3).toList(),
        deadlock: d['isDeadlocked'] as bool? ?? false,
      );
    }
    final constraints = myConstraints.docs.map((doc) {
      final c = doc.data();
      return ConstraintItem(
        id: doc.id,
        type: _constraintType(c['type'] as String? ?? 'custom'),
        value: _constraintValueText(c['value']),
        hard: c['strength'] == 'hard',
      );
    }).toList();
    final myAvail = availability.data()?['slots'] as List? ?? [];
    final ranking = vote.data()?['rankedIdeaIds'] as List? ?? [];
    return PlanEvent(
      id: id,
      groupId: d['groupId'] as String? ?? '',
      title: d['title'] as String? ?? 'Event',
      status: status,
      headcount: (d['participantCount'] as num? ?? 1).toInt(),
      date: plan?.date ?? _date(dRange['start']),
      endDate: dRange['end'] == null ? null : _date(dRange['end']),
      votingDeadline: _date(d['votingDeadline']),
      rsvpDeadline: _date(d['rsvpDeadline']),
      location: d['locationHint'] as String? ?? 'To be decided',
      ideas: ideas,
      recommendation: recommendation,
      plan: plan,
      rsvps: rsvps,
      payments: payments,
      isFavorite:
          ((await db.collection('users').doc(userId).get())
                          .data()?['favoriteEventIds']
                      as List? ??
                  [])
              .contains(id),
      payeeUpiId: payee,
      costPerPerson: plan?.costPerPerson ?? recommendation?.costPerPerson ?? 0,
      fitScore: topScore,
      checklist: {
        if (constraints.isNotEmpty) 'constraints',
        if (myAvail.isNotEmpty) 'availability',
        if (ranking.isNotEmpty) 'vote',
      },
    );
  }

  EventStatus _status(Map<String, dynamic> event) => switch (event['status']) {
    'draft' => EventStatus.draft,
    'voting' =>
      event['recommendedPlanId'] == null
          ? EventStatus.voting
          : EventStatus.recommended,
    'locked' => EventStatus.locked,
    'completed' => EventStatus.completed,
    _ => EventStatus.collecting,
  };

  String _ideaCategory(String value) => switch (value) {
    'food' => 'food',
    'movie' => 'movie',
    'sports' => 'sports',
    'adventure' => 'adventure',
    'trip' => 'trip',
    'concert' => 'music',
    'games' => 'games',
    'outdoor' => 'outdoor',
    'chill' => 'chill',
    _ => 'other',
  };

  String _firestoreCategory(String value) => switch (value) {
    'food' => 'food',
    'movie' => 'movie',
    'sports' => 'sports',
    'adventure' => 'adventure',
    'trip' => 'trip',
    'music' || 'concert' => 'concert',
    'games' => 'games',
    'outdoor' => 'outdoor',
    'chill' => 'chill',
    _ => 'other',
  };

  String _constraintType(String type) => switch (type) {
    'budget_max' => 'budget',
    'time_window' => 'time',
    'category_include' || 'category_exclude' => 'category',
    'travel_max' => 'travel',
    _ => type,
  };

  String _firestoreConstraintType(String type) => switch (type) {
    'budget' => 'budget_max',
    'time' => 'time_window',
    'category' => 'category_include',
    'travel' => 'travel_max',
    'attendance' => 'custom',
    _ => type,
  };

  String _constraintValueText(dynamic raw) {
    if (raw is Map) {
      if (raw['text'] is String) return raw['text'] as String;
      if (raw['amount'] is num) return _money(raw['amount']).toString();
      if (raw['time'] is String) return raw['time'] as String;
      if (raw['minutes'] is num) return '${raw['minutes']} minutes';
      if (raw['diet'] is String) return raw['diet'] as String;
      if (raw['tag'] is String) return raw['tag'] as String;
    }
    return raw is String ? raw : jsonEncode(raw ?? {});
  }

  @override
  Future<Group> createGroup(
    String name,
    String emoji,
    String description,
  ) async {
    if (name.trim().length < 2)
      throw const AppFailure(
        'Give your group a name with at least 2 characters.',
      );
    final profile = await _profile();
    final ref = db.collection('groups').doc();
    final batch = db.batch();
    final now = FieldValue.serverTimestamp();
    batch.set(ref, {
      'name': name.trim(),
      'description': description.trim(),
      'emoji': emoji,
      'ownerId': _uid,
      'memberCount': 1,
      'memberIds': [_uid],
      'inviteCode': '',
      'createdAt': now,
      'updatedAt': now,
      'deletedAt': null,
    });
    batch.set(ref.collection('members').doc(_uid), {
      'uid': _uid,
      'displayName':
          profile['name'] ?? _user.displayName ?? _user.email ?? 'Member',
      'avatarUrl': _user.photoURL,
      'role': 'owner',
      'status': 'active',
      'joinedVia': 'created',
      'joinedAt': now,
      'leftAt': null,
    });
    batch.set(db.collection('users').doc(_uid), {
      'groupIds': FieldValue.arrayUnion([ref.id]),
      'updatedAt': now,
    }, SetOptions(merge: true));
    await batch.commit();
    return _readGroup(await ref.get());
  }

  @override
  Future<Group> previewGroup(String code) async {
    try {
      final d = await db
          .collection('invites')
          .doc(code.trim().toUpperCase())
          .get();
      if (!d.exists || d.data()?['isActive'] != true)
        throw const AppFailure(
          'This invite is invalid or has expired.',
          code: 'invalid_invite',
        );
      final groupId = d.data()!['groupId'] as String;
      return _readGroup(await _groupDoc(groupId));
    } on FirebaseException catch (e) {
      throw AppFailure(
        e.message ?? 'Could not read this invite.',
        code: e.code,
      );
    }
  }

  @override
  Future<Group> joinGroup(String code) async {
    await _call<dynamic>('joinWithInvite', {'code': code.trim().toUpperCase()});
    final w = await loadWorkspace();
    return w.groups.firstWhere(
      (g) => g.inviteCode.toUpperCase() == code.trim().toUpperCase(),
      orElse: () => throw const AppFailure(
        'You joined, but the group could not be reloaded.',
      ),
    );
  }

  @override
  Future<void> regenerateInvite(String groupId) =>
      _call<void>('createGroupInvite', {'groupId': groupId});
  @override
  Future<void> removeMember(String groupId, String memberId) => _call<void>(
    'removeGroupMember',
    {'groupId': groupId, 'memberId': memberId},
  );
  @override
  Future<void> makeOrganizer(String groupId, String memberId) => _call<void>(
    'makeGroupOrganizer',
    {'groupId': groupId, 'memberId': memberId},
  );
  @override
  Future<void> leaveGroup(String groupId) =>
      _call<void>('leaveGroup', {'groupId': groupId});

  @override
  Future<PlanEvent> createEvent({
    required String title,
    required String groupId,
    required int headcount,
    required DateTime date,
    required DateTime votingDeadline,
    required DateTime rsvpDeadline,
    DateTime? endDate,
    bool suggestIdeas = true,
  }) async {
    if (title.trim().isEmpty || headcount < 1)
      throw const AppFailure('Add an event title and at least one person.');
    final group = await _groupDoc(groupId);
    final members = List<String>.from(
      group.data()?['memberIds'] as List? ?? [_uid],
    );
    if (!members.contains(_uid))
      throw const AppFailure(
        'You must be a group member to create an event.',
        code: 'permission-denied',
      );
    final ref = db.collection('events').doc();
    final now = FieldValue.serverTimestamp();
    final batch = db.batch();
    batch.set(ref, {
      'groupId': groupId,
      'title': title.trim(),
      'organizerId': _uid,
      'status': 'draft',
      'createdFrom': 'manual',
      'participantIds': members,
      'participantCount': members.length,
      'dateRange': {
        'start': Timestamp.fromDate(date),
        'end': endDate == null ? null : Timestamp.fromDate(endDate),
      },
      'locationHint': null,
      'budgetHint': {'min': null, 'max': null},
      'currency': 'INR',
      'weights': {
        'availability': .3,
        'budget': .25,
        'preference': .2,
        'travel': .1,
        'fairness': .15,
      },
      'votingDeadline': Timestamp.fromDate(votingDeadline),
      'rsvpDeadline': Timestamp.fromDate(rsvpDeadline),
      'topIdeaId': null,
      'topFitScore': null,
      'isDeadlocked': false,
      'recommendedPlanId': null,
      'lockedPlanId': null,
      'engineStatus': 'idle',
      'stats': {'ideaCount': 0, 'voteCount': 0, 'constraintSubmittedCount': 0},
      'createdAt': now,
      'updatedAt': now,
    });
    batch.set(ref.collection('participants').doc(_uid), {
      'uid': _uid,
      'displayName': _user.displayName ?? _user.email ?? 'Member',
      'avatarUrl': _user.photoURL,
      'role': 'organizer',
      'status': 'joined',
      'hasSubmittedConstraints': false,
      'hasSubmittedAvailability': false,
      'hasVoted': false,
      'isPlaceholder': false,
      'joinedAt': now,
    });
    await batch.commit();
    return _readEvent(await ref.get());
  }

  @override
  Future<List<ConstraintItem>> getMyConstraints(String id) async {
    final docs = await _eventSub(
      id,
      'constraints',
    ).where('userId', isEqualTo: _uid).get();
    return docs.docs.map((doc) {
      final d = doc.data();
      return ConstraintItem(
        id: doc.id,
        type: _constraintType(d['type'] as String? ?? 'custom'),
        value: _constraintValueText(d['value']),
        hard: d['strength'] == 'hard',
      );
    }).toList();
  }

  @override
  Future<List<String>> getMyAvailability(String id) async {
    final d = (await _eventSub(id, 'availability').doc(_uid).get()).data();
    final saved = d?['appSlots'] as List?;
    if (saved != null) return List<String>.from(saved);
    return _slotLabels(d?['slots'] as List? ?? []);
  }

  @override
  Future<Map<String, int>> getAvailabilityOverlap(String id) async {
    final docs = await _eventSub(id, 'availability').get();
    final counts = <String, int>{};
    for (final doc in docs.docs) {
      final data = doc.data();
      final saved = data['appSlots'] as List?;
      final slots = saved == null
          ? _slotLabels(data['slots'] as List? ?? [])
          : List<String>.from(saved);
      for (final slot in slots) {
        counts[slot] = (counts[slot] ?? 0) + 1;
      }
    }
    return counts;
  }

  List<String> _slotLabels(List<dynamic> slots) {
    final labels = <String>[];
    for (final raw in slots) {
      if (raw is! Map) continue;
      final slot = Map<String, dynamic>.from(raw);
      final start = slot['start'];
      final date = start is Timestamp
          ? start.toDate()
          : start is DateTime
          ? start
          : null;
      if (date == null) continue;
      final period = switch (date.hour) {
        >= 6 && < 12 => 'morning',
        >= 12 && < 17 => 'afternoon',
        >= 17 && < 21 => 'evening',
        _ => 'night',
      };
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}:$period';
      labels.add(key);
    }
    return labels;
  }

  @override
  Future<Map<String, dynamic>> getMyBudget(String id) async {
    final docs = await _eventSub(id, 'constraints')
        .where('userId', isEqualTo: _uid)
        .where('type', isEqualTo: 'budget_max')
        .get();
    if (docs.docs.isEmpty) return {};
    final data = docs.docs.first.data();
    final value = data['value'] as Map<String, dynamic>? ?? {};
    return {
      'amount': _money(value['amount']),
      'flexibility': value['flexibility'],
    };
  }

  @override
  Future<List<String>> getMyRanking(String id) async {
    final d = (await _eventSub(id, 'votes').doc(_uid).get()).data();
    return List<String>.from(d?['rankedIdeaIds'] as List? ?? []);
  }

  @override
  Future<void> saveConstraints(String id, List<ConstraintItem> items) async {
    final ref = _eventSub(id, 'constraints');
    final existing = await ref.where('userId', isEqualTo: _uid).get();
    final batch = db.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final item in items) {
      dynamic value;
      try {
        value = jsonDecode(item.value);
      } on FormatException {
        value = {'text': item.value};
      }
      if (value is! Map) value = {'text': value};
      final type = _firestoreConstraintType(item.type);
      if (type == 'budget_max' && value['amount'] == null) {
        final amount = double.tryParse(
          item.value.replaceAll(RegExp(r'[^0-9.]'), ''),
        );
        if (amount != null) value = {'amount': _paise(amount)};
      }
      batch.set(ref.doc(item.id.isEmpty ? null : item.id), {
        'userId': _uid,
        'type': type,
        'operator': switch (type) {
          'budget_max' || 'travel_max' => 'lte',
          'category_include' => 'in',
          _ => 'eq',
        },
        'value': value,
        'strength': item.hard ? 'hard' : 'soft',
        'sourceText': item.value,
        'source': 'manual',
        'visibility': 'private',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  @override
  Future<List<ConstraintItem>> parseConstraints(String id, String text) async {
    if (text.trim().isEmpty)
      throw const AppFailure('Describe what works for you.');
    final data = await _call<dynamic>('parseConstraintText', {
      'eventId': id,
      'text': text.trim(),
    });
    final list = data is List
        ? data
        : (data as Map)['constraints'] as List? ?? [];
    return list.map((raw) {
      final d = Map<String, dynamic>.from(raw as Map);
      return ConstraintItem(
        id: d['id'] as String? ?? '',
        type: _constraintType(d['type'] as String? ?? 'custom'),
        value: _constraintValueText(d['value']),
        hard: d['strength'] == 'hard',
      );
    }).toList();
  }

  @override
  Future<void> saveAvailability(String id, List<String> slots) async {
    if (slots.isEmpty) throw const AppFailure('Choose at least one time slot.');
    final parsed = slots.map(_slotRange).toList();
    await _eventSub(id, 'availability').doc(_uid).set({
      'userId': _uid,
      'slots': parsed,
      'appSlots': slots,
      'source': 'manual',
      'sourceText': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Map<String, dynamic> _slotRange(String key) {
    final parts = key.split(':');
    if (parts.length != 2)
      throw const AppFailure('Availability slot has an invalid format.');
    final day = DateTime.tryParse(parts.first);
    const ranges = {
      'morning': [6, 12],
      'afternoon': [12, 17],
      'evening': [17, 21],
      'night': [21, 24],
    };
    final range = ranges[parts.last];
    if (day == null || range == null)
      throw const AppFailure('Availability slot has an invalid date or time.');
    return {
      'start': Timestamp.fromDate(
        DateTime(day.year, day.month, day.day, range[0]),
      ),
      'end': Timestamp.fromDate(
        DateTime(day.year, day.month, day.day).add(
          Duration(
            days: range[1] == 24 ? 1 : 0,
            hours: range[1] == 24 ? 0 : range[1],
          ),
        ),
      ),
      'level': 'free',
      'label': key,
    };
  }

  @override
  Future<void> saveBudget(String id, double amount, double? flexibility) async {
    if (!amount.isFinite || amount < 0)
      throw const AppFailure('Enter a valid budget.');
    await saveConstraints(id, [
      ...(await getMyConstraints(id)).where((c) => c.type != 'budget'),
      ConstraintItem(
        id: 'budget_$_uid',
        type: 'budget_max',
        value: jsonEncode({
          'amount': _paise(amount),
          'flexibility': flexibility,
        }),
        hard: true,
      ),
    ]);
  }

  @override
  Future<void> addIdea(String id, Idea idea) async {
    if (idea.title.trim().isEmpty || idea.cost < 0)
      throw const AppFailure('Add a title and a valid cost.');
    final ref = _eventSub(id, 'ideas').doc(idea.id.isEmpty ? null : idea.id);
    final duration = RegExp(r'\d+(?:\.\d+)?').firstMatch(idea.duration);
    final durationMinutes = duration == null
        ? null
        : ((double.parse(duration.group(0)!) *
                  (idea.duration.toLowerCase().contains('hour') ? 60 : 1))
              .round());
    await ref.set({
      'title': idea.title.trim(),
      'category': _firestoreCategory(idea.category),
      'estCostPerHead': _paise(idea.cost),
      'location': {'name': idea.location, 'address': null, 'geo': null},
      'durationMinutes': durationMinutes,
      'source': 'member',
      'proposedBy': _uid,
      'description': idea.notes,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteIdea(String id, String ideaId) =>
      _eventSub(id, 'ideas').doc(ideaId).delete();
  @override
  Future<void> suggestIdeas(String id) async {
    await _call<dynamic>('suggestIdeas', {'eventId': id});
  }

  @override
  Future<void> submitRanking(String id, List<String> orderedIds) async {
    if (orderedIds.length < 2 || orderedIds.toSet().length != orderedIds.length)
      throw const AppFailure('Rank at least two different ideas.');
    await _eventSub(id, 'votes').doc(_uid).set({
      'userId': _uid,
      'rankedIdeaIds': orderedIds,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<Recommendation> computeRecommendation(String id) async {
    final initial = await _event(id);
    final initialData = initial.data() ?? {};
    final snap = initialData['recommendedPlanId'] != null
        ? initial
        : await initial.reference
              .snapshots()
              .firstWhere((event) => event.data()?['recommendedPlanId'] != null)
              .timeout(
                const Duration(seconds: 20),
                onTimeout: () => throw const AppFailure(
                  'The decision engine has not produced a result yet. Check that its Firestore triggers are deployed, then try again.',
                  code: 'engine_pending',
                ),
              );
    final fresh = await _readEvent(snap);
    if (fresh.recommendation == null)
      throw const AppFailure('The engine did not produce a recommendation.');
    return fresh.recommendation!;
  }

  @override
  Future<List<Recommendation>> getCompromises(String id) async {
    final data = await _call<dynamic>('resolveDeadlock', {'eventId': id});
    final list = data is List
        ? data
        : (data as Map)['recommendations'] as List? ?? [];
    return list
        .map(
          (v) => Recommendation.fromJson(Map<String, dynamic>.from(v as Map)),
        )
        .toList();
  }

  @override
  Future<void> acceptCompromise(String id, Recommendation recommendation) =>
      _call<void>('acceptCompromise', {
        'eventId': id,
        'recommendation': recommendation.toJson(),
      });
  @override
  Future<List<QuickPlan>> quickPlan(String text, String? groupId) async {
    final data = await _call<dynamic>('quickPlan', {
      'text': text,
      'groupId': groupId,
    });
    final list = data is List ? data : (data as Map)['plans'] as List? ?? [];
    return list
        .map((v) => QuickPlan.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList();
  }

  @override
  Future<PlanEvent> chooseQuickPlan(
    String planId,
    String groupId, {
    required bool lock,
  }) async {
    final result = await _call<dynamic>('chooseQuickPlan', {
      'planId': planId,
      'groupId': groupId,
      'lock': lock,
    });
    final id = result is Map ? result['eventId'] as String? : result as String?;
    if (id == null)
      throw const AppFailure('The server did not return the created event.');
    return _readEvent(await _event(id));
  }

  @override
  Future<WhatIfResult> whatIf(String id, Map<String, dynamic> changes) async {
    final data = await _call<dynamic>('runWhatIf', {
      'eventId': id,
      'overrides': changes,
    });
    return WhatIfResult.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<void> applyWhatIf(String id, Map<String, dynamic> changes) async {
    await whatIf(id, changes);
  }

  @override
  Future<ImportJob> importChat(String id, String name, Uint8List bytes) async {
    if (!RegExp(r'\.(txt|zip)$', caseSensitive: false).hasMatch(name) ||
        bytes.isEmpty ||
        bytes.length > 10 * 1024 * 1024)
      throw const AppFailure(
        'Choose a non-empty .txt or .zip file smaller than 10 MB.',
      );
    final ext = name.split('.').last.toLowerCase();
    final importRef = db.collection('chatImports').doc();
    final storagePath = 'chat-imports/$_uid/${importRef.id}.$ext';
    await storage.ref(storagePath).putData(bytes);
    await importRef.set({
      'uploadedBy': _uid,
      'groupId': null,
      'eventId': id,
      'storagePath': storagePath,
      'fileName': name,
      'fileType': ext,
      'status': 'uploaded',
      'rawTextDeleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 7)),
      ),
    });
    final result = await _call<dynamic>('importChat', {
      'importId': importRef.id,
    });
    final jobId = result is Map
        ? result['jobId'] as String? ?? importRef.id
        : importRef.id;
    return getImportJob(jobId);
  }

  @override
  Future<ImportJob> getImportJob(String jobId) async {
    final snap = await db.collection('chatImports').doc(jobId).get();
    if (!snap.exists) {
      throw const AppFailure(
        'This import could not be found. Please upload it again.',
      );
    }
    final data = snap.data() ?? {};
    final extracted = data['extracted'] as Map<String, dynamic>? ?? {};
    final rawIdeas = extracted['ideas'] as List? ?? [];
    final ideas = rawIdeas.asMap().entries.map((entry) {
      final raw = entry.value;
      final idea = Map<String, dynamic>.from(raw as Map);
      return Idea(
        id: idea['id'] as String? ?? 'import_${entry.key}',
        title: idea['title'] as String? ?? '',
        category: idea['category'] as String? ?? 'Activity',
        cost: _money(idea['estCostPerHead']),
        location: idea['location'] as String? ?? '',
        source: 'chat_import',
        proposedBy: idea['mentionedBy'] as String? ?? 'Imported chat',
        notes: idea['sourceMessage'] as String? ?? '',
      );
    }).toList();
    final availability = (extracted['availability'] as List? ?? [])
        .map(
          (raw) => raw is Map ? raw['text'] as String? ?? '' : raw.toString(),
        )
        .where((value) => value.isNotEmpty)
        .toList();
    return ImportJob(
      id: snap.id,
      status: data['status'] as String? ?? 'uploaded',
      ideas: ideas,
      availabilityHints: availability,
      preferences: (extracted['preferences'] as List? ?? [])
          .map(
            (raw) => raw is Map ? raw['text'] as String? ?? '' : raw.toString(),
          )
          .where((value) => value.isNotEmpty)
          .toList(),
      nonResponders: List<String>.from(
        extracted['unresolvedNames'] as List? ?? [],
      ),
      messageCount: (data['messageCount'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<void> confirmImport(
    String id,
    String jobId,
    List<String> acceptedIdeaIds,
    Map<String, String> mapping, {
    List<String>? availabilityHints,
  }) async {
    await _call<dynamic>('confirmImport', {
      'eventId': id,
      'importId': jobId,
      'acceptedIdeaIds': acceptedIdeaIds,
      'mapping': mapping,
      'availabilityHints': availabilityHints,
    });
  }

  @override
  Future<Plan> lockPlan(
    String id, {
    required DateTime date,
    required String location,
    required String splitMode,
    Map<String, double>? customShares,
    DateTime? rsvpDeadline,
  }) async {
    final event = (await _event(id)).data() ?? {};
    final planId = event['recommendedPlanId'] as String?;
    if (planId == null) {
      throw const AppFailure('There is no recommended plan to lock yet.');
    }
    final candidate = await _eventSub(id, 'plans').doc(planId).get();
    final candidateData = candidate.data() ?? {};
    final candidateDate = _date(candidateData['startAt'], date);
    final candidateLocation =
        (candidateData['venue'] as Map<String, dynamic>?)?['name'] as String? ??
        '';
    if (!candidateDate.isAtSameMomentAs(date) ||
        (candidateLocation.isNotEmpty &&
            candidateLocation != location.trim())) {
      throw const AppFailure(
        'The configured lockPlan(planId) backend locks the recommended date and venue; it does not accept date or venue overrides.',
      );
    }
    if (splitMode != 'equal' || customShares?.isNotEmpty == true) {
      throw const AppFailure(
        'Custom payment splits are not supported by the configured lockPlan(planId) backend.',
      );
    }
    await _call<dynamic>('lockPlan', {'planId': planId});
    final locked = await _eventSub(id, 'plans').doc(planId).get();
    final data = locked.data();
    if (!locked.exists || data == null) {
      throw const AppFailure('The backend did not save the locked plan.');
    }
    return Plan(
      id: planId,
      title: data['title'] as String? ?? 'Plan',
      date: _date(data['startAt'], date),
      location:
          (data['venue'] as Map<String, dynamic>?)?['name'] as String? ??
          location,
      costPerPerson: _money(data['costPerHead']),
      fitScore: (data['fitScore'] as num? ?? 0).toDouble(),
      splitMode: data['splitType'] as String? ?? 'equal',
    );
  }

  @override
  Future<void> unlockPlan(String id) =>
      _call<void>('unlockPlan', {'eventId': id});
  @override
  Future<void> rsvp(String id, String status) async {
    final d = (await _event(id)).data() ?? {};
    final planId = d['lockedPlanId'] as String?;
    if (planId == null)
      throw const AppFailure('RSVP opens after the plan is locked.');
    await db
        .collection('events')
        .doc(id)
        .collection('plans')
        .doc(planId)
        .collection('rsvps')
        .doc(_uid)
        .set({
          'userId': _uid,
          'status': status.toLowerCase(),
          'respondedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  @override
  Future<void> markPaid(String id, String reference) async {
    final d = (await _event(id)).data() ?? {};
    final planId = d['lockedPlanId'] as String?;
    if (planId == null)
      throw const AppFailure('Payments open after the plan is locked.');
    await db
        .collection('events')
        .doc(id)
        .collection('plans')
        .doc(planId)
        .collection('payments')
        .doc(_uid)
        .update({
          'status': 'marked_paid',
          'upiRefId': reference.trim(),
          'markedPaidAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  @override
  Future<void> confirmPayment(String id, String paymentId) async {
    final d = (await _event(id)).data() ?? {};
    final planId = d['lockedPlanId'] as String?;
    if (planId == null) throw const AppFailure('There is no locked plan.');
    await db
        .collection('events')
        .doc(id)
        .collection('plans')
        .doc(planId)
        .collection('payments')
        .doc(paymentId)
        .update({
          'status': 'confirmed',
          'confirmedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  @override
  Future<void> updatePayee(String id, String upiId) async {
    await _call<dynamic>('updatePayee', {'eventId': id, 'upiId': upiId});
  }

  @override
  Future<void> nudge(String id) async {
    await _call<dynamic>('sendEventNudge', {'eventId': id});
  }

  @override
  Future<void> setEventStatus(String id, EventStatus status) async {
    if (status == EventStatus.collecting ||
        status == EventStatus.recommended ||
        status == EventStatus.locked) {
      throw const AppFailure(
        'This event status is managed by the plan workflow.',
      );
    }
    final snap = await _event(id);
    final current = snap.data() ?? {};
    if (current['status'] == 'locked' && status != EventStatus.completed) {
      throw const AppFailure('Unlock the plan before changing its status.');
    }
    if (status == EventStatus.voting) {
      final ideas = await _eventSub(
        id,
        'ideas',
      ).where('status', isEqualTo: 'active').get();
      if (ideas.docs.length < 2) {
        throw const AppFailure('Add at least two ideas before opening voting.');
      }
    }
    await db.collection('events').doc(id).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final ref = db.collection('users').doc(_uid);
    final doc = await ref.get();
    final ids = List<String>.from(
      doc.data()?['favoriteEventIds'] as List? ?? [],
    );
    await ref.set({
      'favoriteEventIds': ids.contains(id)
          ? FieldValue.arrayRemove([id])
          : FieldValue.arrayUnion([id]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markNotificationsRead() async {
    final docs = await db
        .collection('users')
        .doc(_uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .get();
    final batch = db.batch();
    for (final doc in docs.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  @override
  Future<void> saveProfile(String name, String upiId) async {
    if (name.trim().isEmpty) throw const AppFailure('Please enter your name.');
    await _profile();
    await db.collection('users').doc(_uid).set({
      'name': name.trim(),
      'upiId': upiId.trim(),
      'email': _user.email,
      'phone': _user.phoneNumber,
      'isAnonymous': _user.isAnonymous,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _user.updateDisplayName(name.trim());
  }

  @override
  Future<void> deleteAccount() async {
    await _call<dynamic>('deleteAccount', {});
    await _user.delete();
  }

  @override
  Future<void> clearLocalData() async {
    /* Firestore is the source of truth; nothing is cached locally. */
  }
  @override
  Future<String> exportMyData() async {
    final uid = _uid;
    final profile = await db.collection('users').doc(uid).get();
    final workspace = await loadWorkspace();
    final constraints = <String, List<Map<String, dynamic>>>{};
    for (final event in workspace.events) {
      constraints[event.id] =
          (await _eventSub(
                event.id,
                'constraints',
              ).where('userId', isEqualTo: uid).get()).docs
              .map((d) => d.data())
              .toList();
    }
    return const JsonEncoder.withIndent('  ').convert({
      'profile': profile.data(),
      'groups': workspace.groups
          .map((g) => {'id': g.id, 'name': g.name})
          .toList(),
      'constraints': constraints,
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    for (final stream in _eventChanges.values) {
      stream.close();
    }
    _changes.close();
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
