import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:overcast/features/groups/models/group_model.dart';
import 'package:overcast/features/groups/models/member_model.dart';
import 'package:overcast/features/groups/repositories/group_repository.dart';

final groupsListProvider = FutureProvider<List<GroupModel>>((ref) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.getGroups();
});

final groupDetailProvider =
    FutureProvider.family<GroupModel, String>((ref, groupId) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.getGroup(groupId);
});

final groupMembersProvider =
    FutureProvider.family<List<MemberModel>, String>((ref, groupId) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.getMembers(groupId);
});
