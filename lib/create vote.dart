import 'dart:io';
import 'package:eventmanagementapp/providers/vote%20provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class VoteScreen extends StatelessWidget {
  const VoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VoteProvider(),
      child: const _VoteScreenContent(),
    );
  }
}

class _VoteScreenContent extends StatelessWidget {
  const _VoteScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Vote',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        titleSpacing: 0,
      ),
      body: const _VoteBody(),
    );
  }
}

class _VoteBody extends StatelessWidget {
  const _VoteBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VoteProvider>();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question field
                const _SectionLabel(text: 'Question'),
                const SizedBox(height: 8),
                _InputField(
                  controller: provider.questionController,
                  hintText: 'Made in Melanin! Black History Month Social',
                ),
                const SizedBox(height: 24),

                // Options
                const _SectionLabel(text: 'Options'),
                const SizedBox(height: 8),
                _InputField(
                  controller: provider.option1Controller,
                  hintText: 'Option 1',
                ),
                const SizedBox(height: 12),
                _InputField(
                  controller: provider.option2Controller,
                  hintText: 'Option 2',
                ),
                const SizedBox(height: 24),

                // Upload Image
                const _SectionLabel(text: 'Upload Image'),
                const SizedBox(height: 8),
                const _ImageUploadBox(),
              ],
            ),
          ),
        ),

        // Vote Button
        Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            top: 12,
          ),
          child: const _VoteButton(),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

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

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;

  const _InputField({
    required this.controller,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFAAAAAA),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCC2222), width: 1.5),
        ),
      ),
    );
  }
}

class _ImageUploadBox extends StatelessWidget {
  const _ImageUploadBox();

  Future<void> _pickImage(BuildContext context) async {
    final provider = context.read<VoteProvider>();
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      provider.setImage(picked.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VoteProvider>();
    final imagePath = provider.imagePath;

    return GestureDetector(
      onTap: () => _pickImage(context),
      child: Container(
        width: 130,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: imagePath != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
              Positioned(
                top: 6,
                right: 6,
                child: GestureDetector(
                  onTap: () => provider.clearImage(),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(3),
                    child: const Icon(Icons.close,
                        color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.upload, size: 32, color: Colors.black54),
            SizedBox(height: 6),
            Text(
              'Upload',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VoteProvider>();

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: provider.isLoading
            ? null
            : () async {
          await provider.submitVote();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Vote submitted successfully!'),
                backgroundColor: Color(0xFFCC2222),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFCC2222),
          disabledBackgroundColor: const Color(0xFFCC2222).withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: provider.isLoading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : const Text(
          'Vote',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}