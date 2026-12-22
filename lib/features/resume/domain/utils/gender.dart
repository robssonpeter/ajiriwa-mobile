/// Gender as the profile stores it: 1 is male, 2 is female, and anything else is "not set".
///
/// The profile offers exactly these two choices. An unset gender stays unset: it must never be
/// read as, or saved as, one of them.
String? genderFromServer(Object? value) {
  switch (value?.toString().trim()) {
    case '1':
      return 'male';
    case '2':
      return 'female';
    default:
      return null;
  }
}

/// The number to send for [gender] ('male' or 'female'), or null when it is not set.
int? genderToServer(String? gender) {
  switch (gender) {
    case 'male':
      return 1;
    case 'female':
      return 2;
    default:
      return null;
  }
}
