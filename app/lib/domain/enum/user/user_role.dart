enum UserRole {
  doctor,
  admin;

  static UserRole? fromString(String? value) {
    if (value == null) return null;
    return UserRole.values.where((e) => e.name.toLowerCase() == value.toLowerCase()).firstOrNull;
  }
}
