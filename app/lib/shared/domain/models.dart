import 'package:freezed_annotation/freezed_annotation.dart';
part 'models.freezed.dart';
part 'models.g.dart';
enum EventStatus { draft, collecting, voting, recommended, locked, completed }
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({required String id, required String name, @Default('') String phone, @Default('') String upiId}) = _UserProfile;
  factory UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);
}
@freezed
abstract class Workspace with _$Workspace {
  const factory Workspace({required UserProfile user, @Default([]) List<Group> groups, @Default([]) List<PlanEvent> events, @Default([]) List<AppNotice> notifications}) = _Workspace;
  factory Workspace.fromJson(Map<String, dynamic> json) => _$WorkspaceFromJson(json);
}
@freezed
abstract class Group with _$Group {
  const factory Group({required String id, required String name, @Default('👋') String emoji, @Default('') String description, @Default('') String inviteCode, @Default([]) List<Member> members}) = _Group;
  factory Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);
}
@freezed
abstract class Member with _$Member {
  const factory Member({required String id, required String name, @Default('member') String role, @Default('pending') String responseStatus}) = _Member;
  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
}
@freezed
abstract class PlanEvent with _$PlanEvent {
  const factory PlanEvent({
    required String id, required String groupId, required String title,
    @Default('🎳') String emoji, @Default('Activity') String category,
    @Default(EventStatus.collecting) EventStatus status, @Default(5) int headcount,
    required DateTime date, required DateTime votingDeadline, required DateTime rsvpDeadline,
    @Default('To be decided') String location, @Default(0) double costPerPerson,
    @Default(0) double fitScore, @Default({}) Set<String> checklist,
    @Default([]) List<Idea> ideas, Recommendation? recommendation, Plan? plan,
    @Default({}) Map<String,String> rsvps, @Default([]) List<Payment> payments,
    @Default(false) bool isFavorite, @Default('') String payeeUpiId, DateTime? endDate,
  }) = _PlanEvent;
  factory PlanEvent.fromJson(Map<String, dynamic> json) => _$PlanEventFromJson(json);
}
@freezed
abstract class Idea with _$Idea {
  const factory Idea({required String id, required String title, @Default('Activity') String category, @Default(0) double cost, @Default('') String location, @Default('2 hours') String duration, @Default('member') String source, @Default('You') String proposedBy, @Default('') String notes, @Default('') String preferredTime}) = _Idea;
  factory Idea.fromJson(Map<String, dynamic> json) => _$IdeaFromJson(json);
}
@freezed
abstract class Recommendation with _$Recommendation {
  const factory Recommendation({required String title, required double score, required double costPerPerson, required DateTime date, required String location, required int attendeeCount, @Default({}) Map<String,double> breakdown, @Default([]) List<String> explanations, @Default([]) List<Idea> runnerUps, @Default(false) bool stale, @Default(false) bool deadlock}) = _Recommendation;
  factory Recommendation.fromJson(Map<String, dynamic> json) => _$RecommendationFromJson(json);
}
@freezed
abstract class Plan with _$Plan {
  const factory Plan({required String id, required String title, required DateTime date, required String location, required double costPerPerson, required double fitScore, @Default('equal') String splitMode}) = _Plan;
  factory Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);
}
@freezed
abstract class Payment with _$Payment {
  const factory Payment({required String id, required String userId, required String name, required double amount, @Default('pending') String status, @Default('') String reference}) = _Payment;
  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
}
@freezed
abstract class AppNotice with _$AppNotice {
  const factory AppNotice({required String id, required String title, required String body, required String route, @Default(false) bool read, required DateTime createdAt}) = _AppNotice;
  factory AppNotice.fromJson(Map<String, dynamic> json) => _$AppNoticeFromJson(json);
}
@freezed
abstract class ConstraintItem with _$ConstraintItem {
  const factory ConstraintItem({required String id, required String type, required String value, @Default(false) bool hard}) = _ConstraintItem;
  factory ConstraintItem.fromJson(Map<String, dynamic> json) => _$ConstraintItemFromJson(json);
}
@freezed
abstract class QuickPlan with _$QuickPlan {
  const factory QuickPlan({required String id, required String title, required DateTime date, required double costMin, required double costMax, required int travelMinutes, required double score, @Default({}) Map<String,double> breakdown}) = _QuickPlan;
  factory QuickPlan.fromJson(Map<String, dynamic> json) => _$QuickPlanFromJson(json);
}
@freezed
abstract class WhatIfResult with _$WhatIfResult {
  const factory WhatIfResult({required String title, @Default([]) List<Map<String,dynamic>> options, required Recommendation recommendation}) = _WhatIfResult;
  factory WhatIfResult.fromJson(Map<String, dynamic> json) => _$WhatIfResultFromJson(json);
}
@freezed
abstract class ImportJob with _$ImportJob {
  const factory ImportJob({required String id, @Default('ready') String status, @Default([]) List<Idea> ideas, @Default([]) List<String> availabilityHints, @Default([]) List<String> preferences, @Default([]) List<String> nonResponders, @Default(0) int messageCount}) = _ImportJob;
  factory ImportJob.fromJson(Map<String, dynamic> json) => _$ImportJobFromJson(json);
}
