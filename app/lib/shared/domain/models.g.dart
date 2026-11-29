// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String? ?? '',
  upiId: json['upiId'] as String? ?? '',
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'upiId': instance.upiId,
    };

_Workspace _$WorkspaceFromJson(Map<String, dynamic> json) => _Workspace(
  user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
  groups:
      (json['groups'] as List<dynamic>?)
          ?.map((e) => Group.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  events:
      (json['events'] as List<dynamic>?)
          ?.map((e) => PlanEvent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  notifications:
      (json['notifications'] as List<dynamic>?)
          ?.map((e) => AppNotice.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$WorkspaceToJson(_Workspace instance) =>
    <String, dynamic>{
      'user': instance.user,
      'groups': instance.groups,
      'events': instance.events,
      'notifications': instance.notifications,
    };

_Group _$GroupFromJson(Map<String, dynamic> json) => _Group(
  id: json['id'] as String,
  name: json['name'] as String,
  emoji: json['emoji'] as String? ?? '👋',
  description: json['description'] as String? ?? '',
  inviteCode: json['inviteCode'] as String? ?? '',
  members:
      (json['members'] as List<dynamic>?)
          ?.map((e) => Member.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$GroupToJson(_Group instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'emoji': instance.emoji,
  'description': instance.description,
  'inviteCode': instance.inviteCode,
  'members': instance.members,
};

_Member _$MemberFromJson(Map<String, dynamic> json) => _Member(
  id: json['id'] as String,
  name: json['name'] as String,
  role: json['role'] as String? ?? 'member',
  responseStatus: json['responseStatus'] as String? ?? 'pending',
);

Map<String, dynamic> _$MemberToJson(_Member instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'role': instance.role,
  'responseStatus': instance.responseStatus,
};

_PlanEvent _$PlanEventFromJson(Map<String, dynamic> json) => _PlanEvent(
  id: json['id'] as String,
  groupId: json['groupId'] as String,
  title: json['title'] as String,
  emoji: json['emoji'] as String? ?? '🎳',
  category: json['category'] as String? ?? 'Activity',
  status:
      $enumDecodeNullable(_$EventStatusEnumMap, json['status']) ??
      EventStatus.collecting,
  headcount: (json['headcount'] as num?)?.toInt() ?? 5,
  date: DateTime.parse(json['date'] as String),
  votingDeadline: DateTime.parse(json['votingDeadline'] as String),
  rsvpDeadline: DateTime.parse(json['rsvpDeadline'] as String),
  location: json['location'] as String? ?? 'To be decided',
  costPerPerson: (json['costPerPerson'] as num?)?.toDouble() ?? 0,
  fitScore: (json['fitScore'] as num?)?.toDouble() ?? 0,
  checklist:
      (json['checklist'] as List<dynamic>?)?.map((e) => e as String).toSet() ??
      const {},
  ideas:
      (json['ideas'] as List<dynamic>?)
          ?.map((e) => Idea.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  recommendation: json['recommendation'] == null
      ? null
      : Recommendation.fromJson(json['recommendation'] as Map<String, dynamic>),
  plan: json['plan'] == null
      ? null
      : Plan.fromJson(json['plan'] as Map<String, dynamic>),
  rsvps:
      (json['rsvps'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
  payments:
      (json['payments'] as List<dynamic>?)
          ?.map((e) => Payment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  isFavorite: json['isFavorite'] as bool? ?? false,
  payeeUpiId: json['payeeUpiId'] as String? ?? '',
  endDate: json['endDate'] == null
      ? null
      : DateTime.parse(json['endDate'] as String),
);

Map<String, dynamic> _$PlanEventToJson(_PlanEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'groupId': instance.groupId,
      'title': instance.title,
      'emoji': instance.emoji,
      'category': instance.category,
      'status': _$EventStatusEnumMap[instance.status]!,
      'headcount': instance.headcount,
      'date': instance.date.toIso8601String(),
      'votingDeadline': instance.votingDeadline.toIso8601String(),
      'rsvpDeadline': instance.rsvpDeadline.toIso8601String(),
      'location': instance.location,
      'costPerPerson': instance.costPerPerson,
      'fitScore': instance.fitScore,
      'checklist': instance.checklist.toList(),
      'ideas': instance.ideas,
      'recommendation': instance.recommendation,
      'plan': instance.plan,
      'rsvps': instance.rsvps,
      'payments': instance.payments,
      'isFavorite': instance.isFavorite,
      'payeeUpiId': instance.payeeUpiId,
      'endDate': instance.endDate?.toIso8601String(),
    };

const _$EventStatusEnumMap = {
  EventStatus.draft: 'draft',
  EventStatus.collecting: 'collecting',
  EventStatus.voting: 'voting',
  EventStatus.recommended: 'recommended',
  EventStatus.locked: 'locked',
  EventStatus.completed: 'completed',
};

_Idea _$IdeaFromJson(Map<String, dynamic> json) => _Idea(
  id: json['id'] as String,
  title: json['title'] as String,
  category: json['category'] as String? ?? 'Activity',
  cost: (json['cost'] as num?)?.toDouble() ?? 0,
  location: json['location'] as String? ?? '',
  duration: json['duration'] as String? ?? '2 hours',
  source: json['source'] as String? ?? 'member',
  proposedBy: json['proposedBy'] as String? ?? 'You',
  notes: json['notes'] as String? ?? '',
  preferredTime: json['preferredTime'] as String? ?? '',
);

Map<String, dynamic> _$IdeaToJson(_Idea instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'category': instance.category,
  'cost': instance.cost,
  'location': instance.location,
  'duration': instance.duration,
  'source': instance.source,
  'proposedBy': instance.proposedBy,
  'notes': instance.notes,
  'preferredTime': instance.preferredTime,
};

_Recommendation _$RecommendationFromJson(Map<String, dynamic> json) =>
    _Recommendation(
      title: json['title'] as String,
      score: (json['score'] as num).toDouble(),
      costPerPerson: (json['costPerPerson'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String,
      attendeeCount: (json['attendeeCount'] as num).toInt(),
      breakdown:
          (json['breakdown'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toDouble()),
          ) ??
          const {},
      explanations:
          (json['explanations'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      runnerUps:
          (json['runnerUps'] as List<dynamic>?)
              ?.map((e) => Idea.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      stale: json['stale'] as bool? ?? false,
      deadlock: json['deadlock'] as bool? ?? false,
    );

Map<String, dynamic> _$RecommendationToJson(_Recommendation instance) =>
    <String, dynamic>{
      'title': instance.title,
      'score': instance.score,
      'costPerPerson': instance.costPerPerson,
      'date': instance.date.toIso8601String(),
      'location': instance.location,
      'attendeeCount': instance.attendeeCount,
      'breakdown': instance.breakdown,
      'explanations': instance.explanations,
      'runnerUps': instance.runnerUps,
      'stale': instance.stale,
      'deadlock': instance.deadlock,
    };

_Plan _$PlanFromJson(Map<String, dynamic> json) => _Plan(
  id: json['id'] as String,
  title: json['title'] as String,
  date: DateTime.parse(json['date'] as String),
  location: json['location'] as String,
  costPerPerson: (json['costPerPerson'] as num).toDouble(),
  fitScore: (json['fitScore'] as num).toDouble(),
  splitMode: json['splitMode'] as String? ?? 'equal',
);

Map<String, dynamic> _$PlanToJson(_Plan instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'date': instance.date.toIso8601String(),
  'location': instance.location,
  'costPerPerson': instance.costPerPerson,
  'fitScore': instance.fitScore,
  'splitMode': instance.splitMode,
};

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  userId: json['userId'] as String,
  name: json['name'] as String,
  amount: (json['amount'] as num).toDouble(),
  status: json['status'] as String? ?? 'pending',
  reference: json['reference'] as String? ?? '',
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'name': instance.name,
  'amount': instance.amount,
  'status': instance.status,
  'reference': instance.reference,
};

_AppNotice _$AppNoticeFromJson(Map<String, dynamic> json) => _AppNotice(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  route: json['route'] as String,
  read: json['read'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$AppNoticeToJson(_AppNotice instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'route': instance.route,
      'read': instance.read,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_ConstraintItem _$ConstraintItemFromJson(Map<String, dynamic> json) =>
    _ConstraintItem(
      id: json['id'] as String,
      type: json['type'] as String,
      value: json['value'] as String,
      hard: json['hard'] as bool? ?? false,
    );

Map<String, dynamic> _$ConstraintItemToJson(_ConstraintItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'value': instance.value,
      'hard': instance.hard,
    };

_QuickPlan _$QuickPlanFromJson(Map<String, dynamic> json) => _QuickPlan(
  id: json['id'] as String,
  title: json['title'] as String,
  date: DateTime.parse(json['date'] as String),
  costMin: (json['costMin'] as num).toDouble(),
  costMax: (json['costMax'] as num).toDouble(),
  travelMinutes: (json['travelMinutes'] as num).toInt(),
  score: (json['score'] as num).toDouble(),
  breakdown:
      (json['breakdown'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ) ??
      const {},
);

Map<String, dynamic> _$QuickPlanToJson(_QuickPlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'date': instance.date.toIso8601String(),
      'costMin': instance.costMin,
      'costMax': instance.costMax,
      'travelMinutes': instance.travelMinutes,
      'score': instance.score,
      'breakdown': instance.breakdown,
    };

_WhatIfResult _$WhatIfResultFromJson(Map<String, dynamic> json) =>
    _WhatIfResult(
      title: json['title'] as String,
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      recommendation: Recommendation.fromJson(
        json['recommendation'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$WhatIfResultToJson(_WhatIfResult instance) =>
    <String, dynamic>{
      'title': instance.title,
      'options': instance.options,
      'recommendation': instance.recommendation,
    };

_ImportJob _$ImportJobFromJson(Map<String, dynamic> json) => _ImportJob(
  id: json['id'] as String,
  status: json['status'] as String? ?? 'ready',
  ideas:
      (json['ideas'] as List<dynamic>?)
          ?.map((e) => Idea.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  availabilityHints:
      (json['availabilityHints'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  preferences:
      (json['preferences'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  nonResponders:
      (json['nonResponders'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  messageCount: (json['messageCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ImportJobToJson(_ImportJob instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'ideas': instance.ideas,
      'availabilityHints': instance.availabilityHints,
      'preferences': instance.preferences,
      'nonResponders': instance.nonResponders,
      'messageCount': instance.messageCount,
    };
