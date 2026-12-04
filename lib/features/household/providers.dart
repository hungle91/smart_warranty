import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'application/manage_members.dart';
import 'data/drift_member_repository.dart';
import 'domain/household_member.dart';
import 'domain/member_repository.dart';

final memberRepositoryProvider = Provider<MemberRepository>(
  (ref) => DriftMemberRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);

final manageMembersProvider = Provider<ManageMembers>(
  (ref) => ManageMembers(ref.watch(memberRepositoryProvider)),
);

final membersProvider = StreamProvider<List<HouseholdMember>>(
  (ref) => ref.watch(memberRepositoryProvider).watchAll(),
);
