/// Pages anyone can open without signing in: the jobs list and a job's details. Everything else
/// (applying, saving, the dashboard, profile, ...) needs an account.
bool isGuestBrowsable(String location) {
  final path = Uri.tryParse(location)?.path ?? location;
  return path == '/jobs' || path.startsWith('/job/');
}
