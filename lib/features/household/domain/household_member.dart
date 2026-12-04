import '../../taxonomy/domain/classifier.dart';

const memberNameMaxLength = classifierNameMaxLength;
const memberRoleMaxLength = classifierNameMaxLength;

enum MemberError { nameRequired, nameTooLong, nameDuplicate, roleTooLong }

class HouseholdMember {
  const HouseholdMember({required this.id, required this.name, this.role});

  final String id;
  final String name;
  final String? role;
}

List<MemberError> validateMember(
  String name,
  String? role,
  Iterable<String> otherNames,
) {
  final trimmed = name.trim();
  final key = trimmed.toLowerCase();
  return [
    if (trimmed.isEmpty) MemberError.nameRequired,
    if (trimmed.length > memberNameMaxLength) MemberError.nameTooLong,
    if (otherNames.any((n) => n.toLowerCase() == key))
      MemberError.nameDuplicate,
    if ((role?.trim().length ?? 0) > memberRoleMaxLength)
      MemberError.roleTooLong,
  ];
}
