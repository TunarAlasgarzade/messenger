import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:messenger/components/my_textfield.dart';
import 'package:messenger/components/profile_options_sheet.dart';
import 'package:messenger/pages/login_page.dart';
import 'package:messenger/services/auth_service.dart';
import 'package:messenger/services/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _picker = ImagePicker();
  final userEmail = FirebaseAuth.instance.currentUser!.email;
  final _authService = AuthService();
  final _profileService = ProfileService();
  bool _isPasswordVisible = false;
  bool _isDeleting = false;
  String? _profilePhoto;

  void showProfileOptions() {
    showModalBottomSheet(
      context: context, 
      builder: (context) => ProfileOptionsSheet(
        onCameraTap: () {
          Navigator.pop(context);
          pickProfilePhoto(ImageSource.camera);
        },
        onGalleryTap: () {
          Navigator.pop(context);
          pickProfilePhoto(ImageSource.gallery);
        },
      ),
      useSafeArea: true,
    );
  }

  Future<void> pickProfilePhoto(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source
    );

    if (image != null) {
      final uploadData = await _profileService.getUploadSignature();
      if (uploadData != null) {
        final String signature = uploadData["signature"];
        final int timestamp = uploadData["timestamp"];
        final String folder = uploadData["folder"];
        await _profileService.uploadProfilePhoto(image, signature, timestamp, folder);
        await loadProfilePhoto();
      }
    }
  }

  Future<void> loadProfilePhoto() async {
    final profilePhoto = await _profileService.getProfilePhoto();

    if (mounted) {
      setState(() {
        _profilePhoto = profilePhoto;
      });
    }
  }

  Future<void> deleteAccount(StateSetter setDialogState) async {
    if (_passwordController.text.trim().isEmpty) return;
    try {
      setDialogState(() {
        _isDeleting = true;
      });
      await _authService.deleteAccount(_passwordController.text);
      _passwordController.clear();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setDialogState(() {
        _isDeleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst("Exception: ", ""), 
            style: TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.bold
            )
          ), 
          backgroundColor: Colors.red,
        )
      );
    }
  }

  @override
  void initState() {
    super.initState();
    loadProfilePhoto();
  }
  
  @override
  void dispose() {
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text("Profile", style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  GestureDetector(
                    onTap: _profilePhoto != null 
                      ? () => showDialog(
                          context: context, 
                          builder: (context) => Dialog(
                            child: InteractiveViewer(
                              child: Image.network(_profilePhoto!)
                            ),
                          ),
                        ) 
                      : showProfileOptions,
                    child: CircleAvatar(
                      radius: 100,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      backgroundImage: _profilePhoto != null ? NetworkImage(_profilePhoto!) : null,
                      child: _profilePhoto == null 
                      ? Icon(Icons.person, color: Colors.white, size: 70) 
                      : null
                    ),
                  ),
                  if (_profilePhoto != null)
                  GestureDetector(
                    onTap: showProfileOptions,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Icon(Icons.edit, color: Colors.white),
                    ),
                  )
                ]
              ),
              SizedBox(height: 8),
              StreamBuilder<String?>(
                stream: _profileService.getDisplayName(),
                builder: (context, snapshot) {
                  return ListTile(
                    leading: Icon(Icons.person_outline),
                    title: Text("Display Name"),
                    subtitle: Text(
                      snapshot.data == null 
                        ? "Add display name" 
                        : snapshot.data.toString(), 
                      style: TextStyle(
                        color: snapshot.data == null 
                          ? Theme.of(context).colorScheme.primary 
                          : null,
                        fontWeight: snapshot.data == null ? FontWeight.bold : null
                      ),
                    ),
                    onTap: () {
                      _displayNameController.text = snapshot.data ?? "";
                      showDialog(
                        context: context, 
                        builder: (context) => AlertDialog(
                          title: Text(
                            snapshot.data == null 
                            ? "Add Display Name" 
                            : "Edit Display Name"
                          ),
                          content: MyTextfield(
                            controller: _displayNameController, 
                            obscureText: false, 
                            hintText: "Display Name"
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context), 
                              child: Text(
                                "Cancel", style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            ),
                            TextButton(
                              onPressed: () {
                                if (_displayNameController.text.isEmpty) {
                                  Navigator.pop(context);
                                  _profileService.deleteDisplayName();
                                } else if (_displayNameController.text.trim().isEmpty) {
                                  return;
                                } else {
                                  Navigator.pop(context);
                                  _profileService.setDisplayName(
                                    _displayNameController.text.trim(),
                                  );
                                }
                              },
                              child: Text(
                                "Save", style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            ),
                          ],
                        ),
                      );
                    }
                  );
                }
              ),
              ListTile(
                leading: Icon(Icons.email_outlined),
                title: Text("Email"),
                subtitle: SelectableText(userEmail ?? "No email"),
              ),
              ListTile(
                leading: Icon(Icons.lock_reset),
                title: Text("Reset Password"),
                onTap: () => showDialog(
                  context: context, 
                  builder: (context) => AlertDialog(
                    title: Text("Reset Password"),
                    content: Text("A password reset link will be sent to your email address $userEmail. Are you sure?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context), 
                        child: Text("Cancel", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _authService.resetPassword(userEmail.toString());
                        }, 
                        child: Text("Send", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                      )
                    ],
                  )
                )
              ),
              Visibility(
                visible: _profilePhoto != null,
                child: ListTile(
                  leading: Icon(Icons.no_photography_outlined),
                  title: Text("Delete Profile Photo"),
                  onTap: () {
                    showDialog(
                      context: context, 
                      builder: (context) => AlertDialog(
                        title: Text("Delete Profile Photo?"),
                        content: Text("Are you sure you want to delete profile photo?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context), 
                            child: Text("Cancel", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                          ),
                          TextButton(
                            onPressed: () async {
                              await _profileService.deleteProfilePhoto();
                              if (context.mounted) {
                                Navigator.pop(context);
                                setState(() {
                                  _profilePhoto = null;
                                });
                              }
                            }, 
                            child: Text("Delete", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                          )
                        ],
                      )
                    );
                  }
                ),
              ),
              ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                onTap: () {
                  showDialog(
                    context: context, 
                    builder: (context) => AlertDialog(
                      title: Text("Logout?"),
                      content: Text("Are you sure you want to logout?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context), 
                          child: Text("Cancel", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _authService.logout();
                            Navigator.pushReplacement(
                              context, MaterialPageRoute(
                                builder: (context) => LoginPage()
                              )
                            );
                          }, 
                          child: Text("Logout", style: TextStyle(color: Theme.of(context).colorScheme.primary))
                        )
                      ],
                    )
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_forever, color: Colors.red),
                title: Text("Delete Account", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                onTap: () => showDialog(
                  context: context, 
                  builder: (context) => _deleteAccountDialog(context),
                )
              ),
            ],
          ),
        )
      ),
    );
  }

  Widget _deleteAccountDialog(BuildContext context) {
    return AlertDialog(
      title: Text("Delete Account?"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Are you sure you want to delete your account?"),
          SizedBox(height: 12),
          Text("The following data will be deleted:"),
          _buildDataItem(
            "Your account.",
            Icons.delete_outline,
            Colors.red,
          ),
          _buildDataItem(
            "Your profile information and profile photo.",
            Icons.delete_outline,
            Colors.red,
          ),
          _buildDataItem(
            "Your contacts and blocked contacts.",
            Icons.delete_outline,
            Colors.red,
          ),
          SizedBox(height: 12),
          Text("The following data will NOT be deleted:"),
          _buildDataItem(
            "Your chat rooms.",
            Icons.check_circle_outline,
            Colors.green,
          ),
          _buildDataItem(
            "Your messages.",
            Icons.check_circle_outline,
            Colors.green,
          ),
          _buildDataItem(
            "Photos and audio files shared in chats.",
            Icons.check_circle_outline,
            Colors.green,
          ),
          SizedBox(height: 12),
          Text(
            "This action is permanent. Your account information cannot be recovered.", 
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel", style: TextStyle(color: Colors.green))
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
              context: this.context, 
              builder: (context) => _confirmPasswordDialog(),
            );
          },
          child: Text("Delete Account", style: TextStyle(color: Colors.red))
        ),
      ],
    );
  }

  Widget _confirmPasswordDialog() {
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text("Confirm Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Enter your password to permanently delete your account."),
              SizedBox(height: 20),
              MyTextfield(
                controller: _passwordController, 
                obscureText: !_isPasswordVisible, 
                hintText: "Password",
                suffixIcon: IconButton(
                  onPressed: () {
                    setDialogState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  }, 
                  icon: Icon(
                    _isPasswordVisible 
                      ? Icons.visibility_off
                      : Icons.visibility
                  )
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (!_isDeleting) {
                  Navigator.pop(context); 
                  _passwordController.clear();
                }
              },
              child: Text("Cancel", style: TextStyle(color: Colors.green)),
            ),
            TextButton(
              onPressed: _isDeleting ? null : () => deleteAccount(setDialogState),
              child: _isDeleting 
              ? CircularProgressIndicator() 
              : Text("Delete Account", style: TextStyle(color: Colors.red)),
            )
          ],
        );
      }
    );
  }

  Widget _buildDataItem(String text, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}