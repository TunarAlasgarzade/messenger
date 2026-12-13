import 'package:flutter/material.dart';

class ProfileOptionsSheet extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  const ProfileOptionsSheet({
    super.key,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 8),
        Container(
          width: 33.5,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(height: 5),
        ListTile(
          leading: Icon(Icons.camera_alt),
          title: Text("Camera"),
          subtitle: Text("Take a photo"),
          onTap: onCameraTap,
        ),
        ListTile(
          leading: Icon(Icons.image),
          title: Text("Gallery"),
          subtitle: Text("Choose a photo"),
          onTap: onGalleryTap,
        ),
      ],
    );
  }
}