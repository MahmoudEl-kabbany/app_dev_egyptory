import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/widgets/avatars.dart';
import '../data/profile_repository.dart';

VoidCallback? profileTap(BuildContext context, String? uid) {
  final session = context.watch<SessionState?>();
  final router = GoRouter.maybeOf(context);
  if (uid == null ||
      uid.isEmpty ||
      session?.status != SessionStatus.ready ||
      router == null) {
    return null;
  }
  final isSelf = session!.uid == uid;
  final isOwner = session.role == UserRole.restaurantOwner;
  if (isOwner && !isSelf) return null;
  final location = isSelf
      ? (isOwner ? AppRoutes.ownerProfile : AppRoutes.profile)
      : AppRoutes.userProfile(uid);
  return () {
    if (router.state.matchedLocation == location) return;
    if (isSelf) {
      // Switch to the Profile tab, including from full-screen trip routes.
      router.go(location);
    } else {
      router.push(location);
    }
  };
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.uid,
    this.name = '?',
    this.photoUrl,
    this.size = 28,
    this.tone = AvatarTone.navy,
    this.ring = true,
  });

  final String? uid;
  final String name;
  final String? photoUrl;
  final double size;
  final AvatarTone tone;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final viewer = context.watch<SessionState?>()?.user;
    final self = viewer?.uid == uid ? viewer : null;
    return InitialsAvatar(
      self?.displayName ?? name,
      photoUrl: self?.photoUrl ?? photoUrl,
      size: size,
      tone: tone,
      ring: ring,
      onTap: profileTap(context, uid),
    );
  }
}

/// An avatar for records that only store a user ID and a fallback name.
class PublicProfileAvatar extends StatefulWidget {
  const PublicProfileAvatar({
    super.key,
    required this.uid,
    required this.fallbackName,
  });

  final String uid;
  final String fallbackName;

  @override
  State<PublicProfileAvatar> createState() => _PublicProfileAvatarState();
}

class _PublicProfileAvatarState extends State<PublicProfileAvatar> {
  Stream<PublicProfile?>? _profile;

  void _watchProfile() {
    _profile = widget.uid.isEmpty
        ? null
        : context.read<ProfileRepository>().watchPublicProfile(widget.uid);
  }

  @override
  void initState() {
    super.initState();
    _watchProfile();
  }

  @override
  void didUpdateWidget(PublicProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) _watchProfile();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<PublicProfile?>(
    key: ValueKey(widget.uid),
    stream: _profile,
    builder: (context, snapshot) => ProfileAvatar(
      uid: widget.uid,
      name: snapshot.data?.displayName ?? widget.fallbackName,
      photoUrl: snapshot.data?.photoUrl,
    ),
  );
}
