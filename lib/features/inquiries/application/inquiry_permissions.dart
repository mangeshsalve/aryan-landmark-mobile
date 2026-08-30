import '../../auth/data/models/app_user.dart';
import '../data/models/inquiry.dart';

/// Mirrors the backend's `PATCH /inquiries/{id}` authorization exactly
/// (openapi.yaml Phase 18A): ADMIN may edit any inquiry; EMPLOYEE may edit
/// only the inquiry currently assigned to them
/// (`assignedToUserId == currentUser.id`) — an unassigned inquiry
/// (`assignedToUserId == null`) can never satisfy that equality, so an
/// EMPLOYEE cannot edit it either, matching documented backend behavior
/// without special-casing it.
///
/// Always computed fresh from whatever [inquiry]/[currentUser] are
/// currently loaded — never cached — so it updates correctly the instant
/// a reassignment reloads the inquiry (CLAUDE.md Phase 18B Part 3). This
/// is UX only; the backend remains the actual security boundary
/// (CLAUDE.md section 12).
bool canEditInquiry(Inquiry inquiry, AppUser? currentUser) {
  if (currentUser == null) return false;
  if (currentUser.isAdmin) return true;
  return currentUser.role == AppUserRole.employee &&
      inquiry.assignedToUserId != null &&
      inquiry.assignedToUserId == currentUser.id;
}
