import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'calendar.dart';
import 'chatbot.dart';
import 'home_page.dart';


class Profilepage extends StatefulWidget {
  const Profilepage({super.key});

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

class _ProfilepageState extends State<Profilepage> {

  // Tracks which bottom navigation item is selected.
  int _currentIndex = 3;

  // Editable profile values used by the cards and profile dialog.
  String _name = 'Name';
  String _joinDate = '2021-09-01';
  String _grade = 'Grade 12';
  Uint8List? _profileImageBytes;

  // Notes are edited directly on the profile page and remain in page state until the app is restarted.
  final TextEditingController _notesController = TextEditingController();

  // Experience is a 0–1 value so the fill and displayed percentage always stay synchronized.
  final double _experienceProgress = 0.67;

  // Opens the system gallery and stores selected image bytes.
  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _profileImageBytes = bytes;
      });
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _showEditProfileDialog() async {
    // Separate controllers so edits don't change the page until the user presses save.
    final nameController = TextEditingController(text: _name);
    final joinDateController = TextEditingController(text: _joinDate);
    final gradeController = TextEditingController(text: _grade);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: joinDateController,
                decoration: const InputDecoration(
                  labelText: 'Join Date',
                  hintText: 'MM-DD-YYYY',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: gradeController,
                decoration: const InputDecoration(
                  labelText: 'Grade',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickProfileImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose profile image'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _name = nameController.text.trim().isEmpty ? 'Name' : nameController.text.trim();
                  _joinDate = joinDateController.text.trim().isEmpty ? 'Join Date' : joinDateController.text.trim();
                  _grade = gradeController.text.trim().isEmpty ? 'Grade' : gradeController.text.trim();
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    nameController.dispose();
    joinDateController.dispose();
    gradeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: _showEditProfileDialog,
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              border: Border.all(
                                color: Colors.grey,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _showEditProfileDialog,
                              child: Stack(
                                children: [
                                  const Positioned(
                                    left: 8,
                                    top: 5,
                                    child: Text(
                                      'Name',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF555555),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        _name,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showEditProfileDialog,
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _showEditProfileDialog,
                              child: Stack(
                                children: [
                                  const Positioned(
                                    left: 8,
                                    top: 5,
                                    child: Text(
                                      'Join Date',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF555555),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        _joinDate,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showEditProfileDialog,
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              border: Border.all(
                                color: Colors.grey,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _showEditProfileDialog,
                              child: Stack(
                                children: [
                                  const Positioned(
                                    left: 8,
                                    top: 5,
                                    child: Text(
                                      'Grade',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF555555),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        _grade,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  //space betwween the details and image
                  const SizedBox(width: 20),
                  Expanded(
                    child: InkWell(
                      onTap: _pickProfileImage,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF0F3),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF8E9297),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: _profileImageBytes == null
                              ? const Icon(
                                  Icons.person,
                                  size: 118,
                                  color: Color(0xFF777B80),
                                )
                              : Image.memory(
                                  _profileImageBytes!,
                                  width: double.infinity,
                                  height: 146,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Space between top profile info and level info.
              const SizedBox(height: 20),
              Container(
                height: 70,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 42, 42, 42),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              // Animates the XP/progress fill from zero to 67%.
                              // One shared value controls both the animated fill
                              // and the percentage text shown above it.
                              TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                  begin: 0,
                                  end: _experienceProgress,
                                ),
                                duration: const Duration(seconds: 5),
                                builder: (context, value, child) {
                                  return FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: value,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.greenAccent,
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Center(
                                child: Text(
                                  '${(_experienceProgress * 100).round()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Space between exp bar and level text
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 45,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEEEEE),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Level 1',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Space between level and exp info and notes.
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: _notesController,
                  expands: true,
                  minLines: null,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: const Color(0xFFE2E2E2),
                    hintText: 'Write notes here...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          height: 50,
          color: Colors.grey,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(
                  Icons.assignment_turned_in,
                  color: _currentIndex == 0 ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  // Navigate to home page
                  setState(() {
                    _currentIndex = 0;
                  });
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const Homepage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            // Bottom navigation enters from the left for this
                            // reverse-direction transition.
                            const begin = Offset(-1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            final tween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: curve));
                            final offsetAnimation = animation.drive(tween);

                            return SlideTransition(
                              position: offsetAnimation,
                              child: child,
                            );
                          },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.calendar_month,
                  color: _currentIndex == 1 ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  // Navigate to calendar page
                  setState(() {
                    _currentIndex = 1;
                  });
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const CalendarPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            // Slides the page in from the left side.
                            const begin = Offset(-1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            final tween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: curve));
                            final offsetAnimation = animation.drive(tween);

                            return SlideTransition(
                              position: offsetAnimation,
                              child: child,
                            );
                          },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.support_agent,
                  color: _currentIndex == 2 ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  // Navigate to chatbot page
                  setState(() {
                    _currentIndex = 2;
                  });
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const Chatbot(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            // Slides the page in from the left side.
                            const begin = Offset(-1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;

                            final tween = Tween(
                              begin: begin,
                              end: end,
                            ).chain(CurveTween(curve: curve));
                            final offsetAnimation = animation.drive(tween);

                            return SlideTransition(
                              position: offsetAnimation,
                              child: child,
                            );
                          },
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.person,
                  color: _currentIndex == 3 ? Colors.white : Colors.black,
                ),
                onPressed: () {
                  // Navigate to settings page
                  setState(() {
                    _currentIndex = 3;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
