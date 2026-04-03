import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../states/polls_state.dart';

class PollEditPage extends StatefulWidget {
  const PollEditPage({super.key});

  @override
  State<PollEditPage> createState() => _PollEditPageState();
}

class _PollEditPageState extends State<PollEditPage> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late List<TextEditingController> choiceControllers;
  File? selectedImage;
  String? error;
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  int choiceCount = 2;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController();
    descriptionController = TextEditingController();
    choiceControllers = List.generate(2, (_) => TextEditingController());
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    for (var controller in choiceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateRequired(String? value) {
    return value == null || value.isEmpty ? 'Ce champ est obligatoire.' : null;
  }

  void _addChoice() {
    setState(() {
      choiceControllers.add(TextEditingController());
      choiceCount++;
    });
  }

  void _removeChoice(int index) {
    if (choiceCount > 2) {
      setState(() {
        choiceControllers[index].dispose();
        choiceControllers.removeAt(index);
        choiceCount--;
      });
    }
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedImage = File(result.files.single.path!);
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final choices =
        choiceControllers.map((c) => c.text).where((c) => c.isNotEmpty).toList();

    if (choices.length < 2) {
      setState(() {
        error = 'Vous devez avoir au moins 2 choix.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
    });

    // Créer le sondage d'abord
    final result = await context.read<PollsState>().createPoll(
          titleController.text,
          descriptionController.text,
          choices,
        );

    if (!mounted) {
      return;
    }

    if (result.isSuccess && selectedImage != null) {
      // Si une image a été sélectionnée, la mettre à jour
      final imageResult =
          await context.read<PollsState>().updatePollImage(
                result.value!.id,
                selectedImage!,
              );

      if (!mounted) {
        return;
      }

      if (imageResult.isSuccess) {
        Navigator.pushNamedAndRemoveUntil(context, '/polls', (_) => false);
      } else {
        setState(() {
          error = 'Erreur lors de l\'upload de l\'image';
          isLoading = false;
        });
      }
    } else if (result.isSuccess) {
      Navigator.pushNamedAndRemoveUntil(context, '/polls', (_) => false);
    } else {
      setState(() {
        error = result.failure;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.1,
          vertical: 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre du sondage',
                  border: OutlineInputBorder(),
                ),
                validator: _validateRequired,
                enabled: !isLoading,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: _validateRequired,
                enabled: !isLoading,
              ),
              const SizedBox(height: 24),
              Text('Image (optionnel)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              if (selectedImage != null)
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(selectedImage!, fit: BoxFit.cover),
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ElevatedButton.icon(
                            onPressed: () => setState(() => selectedImage = null),
                            icon: const Icon(Icons.delete),
                            label: const Text('Supprimer'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.errorContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                InkWell(
                  onTap: isLoading ? null : _pickImage,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: theme.colorScheme.outline,
                        strokeAlign: BorderSide.strokeAlignCenter,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported_outlined,
                            size: 48, color: theme.colorScheme.outline),
                        const SizedBox(height: 8),
                        Text(
                          'Cliquez pour sélectionner une image',
                          style: theme.textTheme.bodyMedium!
                              .copyWith(color: theme.colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Choix', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              ...List.generate(choiceCount, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: choiceControllers[index],
                          decoration: InputDecoration(
                            labelText: 'Choix ${index + 1}',
                            border: const OutlineInputBorder(),
                          ),
                          validator: _validateRequired,
                          enabled: !isLoading,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (choiceCount > 2)
                        IconButton(
                          onPressed: isLoading ? null : () => _removeChoice(index),
                          icon: const Icon(Icons.delete),
                          tooltip: 'Supprimer',
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: isLoading ? null : _addChoice,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un choix'),
              ),
              const SizedBox(height: 24),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    error!,
                    style: theme.textTheme.labelMedium!
                        .copyWith(color: theme.colorScheme.error),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Créer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
