import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/validators.dart';
import '../../data/models/client_model.dart';
import '../../data/models/ward_model.dart';
import '../controllers/grievance_form_controller.dart';
import '../widgets/photo_picker_field.dart';


class GrievanceFormScreen extends GetView<GrievanceFormController> {
  const GrievanceFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Grievance')),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: controller.nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Citizen Name',
                border: OutlineInputBorder(),
              ),
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                border: OutlineInputBorder(),
              ),
              validator: Validators.mobile,
            ),
            const SizedBox(height: 8),
            Obx(
                  () => DropdownButtonFormField<ClientModel>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Client',
                  border: OutlineInputBorder(),
                ),
                items: controller.clients
                    .map((c) => DropdownMenuItem(
                  value: c,
                  child: Text('${c.name} (${c.constituency})'),
                ))
                    .toList(),
                onChanged: controller.selectClient,
                validator: (v) => Validators.required(v, 'a client'),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final client = controller.selectedClient.value;
              return DropdownButtonFormField<WardModel>(
                // New key = fresh field, so the old ward is cleared
                key: ValueKey(client?.id),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Ward',
                  border: OutlineInputBorder(),
                ),
                items: (client?.wards ?? [])
                    .map((w) => DropdownMenuItem(
                  value: w,
                  child: Text(w.name),
                ))
                    .toList(),
                onChanged: (w) => controller.selectedWard.value = w,
                validator: (v) => Validators.required(v, 'a ward'),
              );
            }),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Issue Category',
                border: OutlineInputBorder(),
              ),
              items: GrievanceFormController.categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => controller.category.value = v,
              validator: (v) => Validators.required(v, 'a category'),
            ),
            const SizedBox(height: 16),
            FormField<String>(
              validator: (v) => Validators.required(v, 'a sentiment'),
              builder: (state) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sentiment',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: GrievanceFormController.sentiments
                        .map(
                          (s) => ChoiceChip(
                        label: Text(s),
                        selected: state.value == s,
                        onSelected: (_) {
                          state.didChange(s);
                          controller.sentiment.value = s;
                        },
                      ),
                    )
                        .toList(),
                  ),
                  if (state.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        state.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const PhotoPickerField(),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.notesController,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: Validators.notes,
            ),
            const SizedBox(height: 16),
            Obx(
                  () => FilledButton(
                onPressed:
                controller.isSaving.value ? null : controller.submit,
                child: controller.isSaving.value
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Save Grievance'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}