import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/student_photo_service.dart';

/// Round student avatar: shows the photo when there is one, otherwise the
/// first letter of the name. Wrapped in a gold-to-teal gradient ring.
class StudentPhotoAvatar extends StatelessWidget {
  final String name;
  final String photoUrl;
  final double radius;
  final Color backgroundColor;
  final Color letterColor;
  final List<Color> ringColors;
  final double ringWidth;
  final TextStyle? letterStyle;

  const StudentPhotoAvatar({
    super.key,
    required this.name,
    required this.photoUrl,
    required this.radius,
    required this.backgroundColor,
    required this.letterColor,
    required this.ringColors,
    this.ringWidth = 2,
    this.letterStyle,
  });

  String get _letter => name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

  @override
  Widget build(BuildContext context) {
    final letter = Text(
      _letter,
      style: (letterStyle ?? const TextStyle(fontWeight: FontWeight.w700))
          .copyWith(color: letterColor, fontSize: radius * 0.8),
    );

    return Container(
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: ringColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor,
        child: photoUrl.isEmpty
            ? letter
            : ClipOval(
          child: Image.network(
            photoUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            // If the image can't load, fall back to the letter.
            errorBuilder: (_, __, ___) => Center(child: letter),
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : SizedBox(
              width: radius,
              height: radius,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: letterColor),
            ),
          ),
        ),
      ),
    );
  }
}

/// Profile photo with a camera button, for the student or instructor
/// profile. Defaults are for students; instructors pass
/// `collection: 'instructors', field: 'profileImageUrl',
/// folder: 'instructor_photos'`.
/// Listens to the Firestore document so a new photo shows straight away.
/// Tap the photo to see it bigger; tap the camera to add, change or remove.
class StudentPhotoEditor extends StatefulWidget {
  final String studentId;
  final String name;
  final String initialPhotoUrl;
  final double radius;
  final Color backgroundColor;
  final Color letterColor;
  final Color accentColor;
  final List<Color> ringColors;
  final TextStyle? letterStyle;
  final String collection;
  final String field;
  final String folder;

  const StudentPhotoEditor({
    super.key,
    required this.studentId,
    required this.name,
    required this.initialPhotoUrl,
    required this.backgroundColor,
    required this.letterColor,
    required this.accentColor,
    required this.ringColors,
    this.radius = 30,
    this.letterStyle,
    this.collection = 'students',
    this.field = 'photoUrl',
    this.folder = 'student_photos',
  });

  @override
  State<StudentPhotoEditor> createState() => _StudentPhotoEditorState();
}

class _StudentPhotoEditorState extends State<StudentPhotoEditor> {
  bool _busy = false;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _upload() async {
    setState(() => _busy = true);
    final result = await StudentPhotoService.pickAndUpload(
      widget.studentId,
      collection: widget.collection,
      field: widget.field,
      folder: widget.folder,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case StudentPhotoResult.uploaded:
        _snack('Photo updated');
        break;
      case StudentPhotoResult.tooLarge:
        _snack('Photo is too large. Please choose one under 5 MB.');
        break;
      case StudentPhotoResult.failed:
        _snack('Could not upload the photo. Please try again.');
        break;
      case StudentPhotoResult.cancelled:
        break;
    }
  }

  Future<void> _remove() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove photo'),
        content: Text('Remove the photo of ${widget.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    final done = await StudentPhotoService.remove(
      widget.studentId,
      collection: widget.collection,
      field: widget.field,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(done ? 'Photo removed' : 'Could not remove the photo.');
  }

  void _showOptions(String photoUrl) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_library_outlined,
                  color: widget.accentColor),
              title: Text(photoUrl.isEmpty ? 'Add photo' : 'Change photo'),
              onTap: () {
                Navigator.pop(ctx);
                _upload();
              },
            ),
            if (photoUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove photo'),
                onTap: () {
                  Navigator.pop(ctx);
                  _remove();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _viewLarge(String photoUrl) {
    if (photoUrl.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.network(photoUrl, fit: BoxFit.contain),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(widget.collection)
          .doc(widget.studentId)
          .snapshots(),
      builder: (context, snap) {
        final photoUrl = snap.hasData && snap.data!.exists
            ? (snap.data!.data()?[widget.field] as String? ?? '')
            : widget.initialPhotoUrl;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () =>
              photoUrl.isEmpty ? _showOptions(photoUrl) : _viewLarge(photoUrl),
              child: StudentPhotoAvatar(
                name: widget.name,
                photoUrl: photoUrl,
                radius: widget.radius,
                backgroundColor: widget.backgroundColor,
                letterColor: widget.letterColor,
                ringColors: widget.ringColors,
                ringWidth: 3,
                letterStyle: widget.letterStyle,
              ),
            ),
            if (_busy)
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black45,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: -4,
              bottom: -4,
              child: Material(
                color: widget.accentColor,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _busy ? null : () => _showOptions(photoUrl),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.camera_alt, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}