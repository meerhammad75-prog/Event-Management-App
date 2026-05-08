import 'dart:io';
import 'package:eventmanagementapp/providers/create%20event%20provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'home.dart';
import 'model/events.dart';

class CreateEventScreen extends StatelessWidget {
  /// Called with the new [Event] after the user taps "Create Event".
  /// HomeScreen passes this to add the event into its live list.
  final void Function(Event event)? onEventCreated;

   CreateEventScreen({super.key, this.onEventCreated});

  // ── Date Picker ────────────────────────────────────────────────────────────
  Future<void> _pickDate(BuildContext context, CreateEventProvider p) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: p.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFCF3232),
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) p.setDate(picked);
  }

  // ── Time Picker ────────────────────────────────────────────────────────────
  Future<void> _pickTime(
      BuildContext context, CreateEventProvider p, {bool isEnd = false}) async {
    final initial = isEnd
        ? (p.selectedEndTime ?? TimeOfDay.now())
        : (p.selectedTime ?? TimeOfDay.now());

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFCF3232),
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      isEnd ? p.setEndTime(picked) : p.setTime(picked);
    }
  }

  // ── Image Picker ───────────────────────────────────────────────────────────
  Future<void> _showImageOptions(
      BuildContext context, CreateEventProvider p) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: Color(0xFFCF3232)),
              title: const Text('Take a photo'),
              onTap: () async {
                Navigator.pop(context);
                await _getImage(context, p, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: Color(0xFFCF3232)),
              title: const Text('Choose from gallery'),
              onTap: () async {
                Navigator.pop(context);
                await _getImage(context, p, ImageSource.gallery);
              },
            ),
            if (p.imagePath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove image',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  p.clearImage();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(
      BuildContext context, CreateEventProvider p, ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (picked != null) p.setImagePath(picked.path);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick image: $e')),
        );
      }
    }
  }
  final themeNotifier = ValueNotifier(ThemeMode.light);

  // ── Submit ─────────────────────────────────────────────────────────────────
  void _submit(BuildContext context, CreateEventProvider p) {
    if (!p.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(p.error ?? 'Please fill all fields'),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }
    final event = p.submitEvent();
    onEventCreated?.call(event);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Event created successfully!'),
        backgroundColor: Color(0xFFCF3232),
      ),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          themeNotifier: ValueNotifier(ThemeMode.light),
        ),
      ),
    );  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _formatDate(DateTime? d) =>
      d == null ? '' : '${d.day}/${d.month}/${d.year}';

  String _formatTime(TimeOfDay? t) {
    if (t == null) return '';
    final h = t.hour > 12
        ? t.hour - 12
        : (t.hour == 0 ? 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Scoped provider — lives only while this screen is open
      create: (_) => CreateEventProvider(),
      child: Consumer<CreateEventProvider>(
        builder: (context, p, _) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context
              ),
            ),
            title: const Text(
              'Create Event',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ────────────────────────────────────────────────
                _Label('Title'),
                const SizedBox(height: 8),
                _Field(
                  controller: p.titleController,
                  hint: 'Made in Melanin! Black History Month Social',
                ),

                const SizedBox(height: 20),

                // ── Date & Time ──────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('Date'),
                          const SizedBox(height: 8),
                          _Tappable(
                            value: _formatDate(p.selectedDate),
                            hint: 'DD/MM/YYYY',
                            icon: Icons.calendar_today_outlined,
                            onTap: () => _pickDate(context, p),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('Time'),
                          const SizedBox(height: 8),
                          _Tappable(
                            value: _formatTime(p.selectedTime),
                            hint: '12:00 PM',
                            icon: Icons.access_time_outlined,
                            onTap: () => _pickTime(context, p),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Location ─────────────────────────────────────────────
                _Label('Location'),
                const SizedBox(height: 8),
                _Field(
                  controller: p.locationController,
                  hint: '1901 Thornridge Cir. Shiloh, Hawaii 81063',
                ),

                const SizedBox(height: 20),

                // ── Event Detail ─────────────────────────────────────────
                _Label('Event Detail'),
                const SizedBox(height: 8),
                _Field(
                  controller: p.detailController,
                  hint:
                  'Lorem ipsum dolor sit amet consectetur. Lectus viverra '
                      'fermentum natoque nibh enim aliquam tincidunt eu purus...',
                  maxLines: 6,
                  minLines: 5,
                ),

                const SizedBox(height: 20),

                // ── Upload Image ─────────────────────────────────────────
                _Label('Upload Image'),
                const SizedBox(height: 8),
                _ImageBox(
                  imagePath: p.imagePath,
                  onTap: () => _showImageOptions(context, p),
                ),

                const SizedBox(height: 40),

                // ── Create Event Button ───────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _submit(context, p),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFCF3232),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Create Event',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Reusable Widgets ───────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int? maxLines;
  final int? minLines;

  const _Field({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.minLines,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: Color(0xFFCF3232), width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}

class _Tappable extends StatelessWidget {
  final String value;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;

  const _Tappable({
    required this.value,
    required this.hint,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value.isEmpty ? hint : value,
                style: TextStyle(
                  fontSize: 13,
                  color: value.isEmpty ? Colors.grey[400] : Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(icon, size: 18, color: Colors.grey[500]),
          ],
        ),
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onTap;

  const _ImageBox({this.imagePath, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: imagePath != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(File(imagePath!), fit: BoxFit.cover),
              Positioned(
                top: 4, right: 4,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.edit,
                      color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.upload_outlined,
                size: 30, color: Colors.grey[500]),
            const SizedBox(height: 6),
            Text(
              'Upload',
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}