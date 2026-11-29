import 'dart:typed_data';
import 'models.dart';

/// Domain contract. Private inputs never enter the group-facing Workspace.
abstract class AppRepository {
  bool get isDemo;
  Stream<void> get changes;
  Stream<void> watchEvent(String eventId);
  Future<Workspace> loadWorkspace();
  Future<Group> createGroup(String name, String emoji, String description);
  Future<Group> joinGroup(String code);
  Future<Group> previewGroup(String code);
  Future<void> regenerateInvite(String groupId);
  Future<void> removeMember(String groupId, String memberId);
  Future<void> makeOrganizer(String groupId, String memberId);
  Future<void> leaveGroup(String groupId);
  Future<PlanEvent> createEvent({required String title, required String groupId, required int headcount, required DateTime date, required DateTime votingDeadline, required DateTime rsvpDeadline, DateTime? endDate, bool suggestIdeas = true});
  Future<List<ConstraintItem>> getMyConstraints(String eventId);
  Future<List<String>> getMyAvailability(String eventId);
  Future<Map<String,int>> getAvailabilityOverlap(String eventId);
  Future<Map<String,dynamic>> getMyBudget(String eventId);
  Future<List<String>> getMyRanking(String eventId);
  Future<void> saveConstraints(String eventId, List<ConstraintItem> items);
  Future<List<ConstraintItem>> parseConstraints(String eventId, String text);
  Future<void> saveAvailability(String eventId, List<String> slots);
  Future<void> saveBudget(String eventId, double amount, double? flexibility);
  Future<void> addIdea(String eventId, Idea idea);
  Future<void> deleteIdea(String eventId, String ideaId);
  Future<void> suggestIdeas(String eventId);
  Future<void> submitRanking(String eventId, List<String> orderedIds);
  Future<Recommendation> computeRecommendation(String eventId);
  Future<List<Recommendation>> getCompromises(String eventId);
  Future<void> acceptCompromise(String eventId, Recommendation recommendation);
  Future<List<QuickPlan>> quickPlan(String text, String? groupId);
  Future<PlanEvent> chooseQuickPlan(String planId, String groupId, {required bool lock});
  Future<WhatIfResult> whatIf(String eventId, Map<String,dynamic> changes);
  Future<void> applyWhatIf(String eventId, Map<String,dynamic> changes);
  Future<ImportJob> importChat(String eventId, String name, Uint8List bytes);
  Future<ImportJob> getImportJob(String jobId);
  Future<void> confirmImport(String eventId, String jobId, List<String> acceptedIdeaIds, Map<String,String> mapping, {List<String>? availabilityHints});
  Future<Plan> lockPlan(String eventId, {required DateTime date, required String location, required String splitMode, Map<String,double>? customShares, DateTime? rsvpDeadline});
  Future<void> unlockPlan(String eventId);
  Future<void> rsvp(String eventId, String status);
  Future<void> markPaid(String eventId, String reference);
  Future<void> confirmPayment(String eventId, String paymentId);
  Future<void> updatePayee(String eventId, String upiId);
  Future<void> nudge(String eventId);
  Future<void> setEventStatus(String eventId, EventStatus status);
  Future<void> toggleFavorite(String eventId);
  Future<void> markNotificationsRead();
  Future<void> saveProfile(String name, String upiId);
  Future<void> deleteAccount();
  Future<void> clearLocalData();
  Future<String> exportMyData();
  void dispose();
}

class AppFailure implements Exception {
  const AppFailure(this.message, {this.code = 'unknown'});
  final String message;
  final String code;
  @override String toString() => message;
}
