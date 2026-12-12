import 'dart:ui' show ImageFilter;

import 'package:bakemart/core/shared/models/shift_model.dart';
import 'package:bakemart/core/shared/models/staff_model.dart';
import 'package:bakemart/core/shared/widgets/glass_card/glass_card.dart';
import 'package:bakemart/core/theming/theming_colors.dart';
import 'package:bakemart/core/utils/extensions/context_extensions.dart';
import 'package:bakemart/core/utils/extensions/string_extension.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:wheel_picker/wheel_picker.dart';

class AddWorkerDialog extends StatefulWidget {
  final List<StaffModel> staff;
  final List<String> roles;
  final ValueChanged<ShiftModel> onAdd;

  const AddWorkerDialog({
    super.key,
    required this.staff,
    required this.roles,
    required this.onAdd,
  });

  @override
  State<AddWorkerDialog> createState() => _AddWorkerDialogState();
}

class _AddWorkerDialogState extends State<AddWorkerDialog> {
  static const double _boxHeight = 100;

  late final WheelPickerController _workerWheel;
  late final WheelPickerController _roleWheel;
  final TextEditingController _batchesController = TextEditingController(
    text: "0",
  );
  late StaffModel _selectedWorker;
  late String _selectedRole;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    final int workerIndex = widget.staff.length > 3 ? 1 : 0;
    final int roleIndex = widget.roles.length > 2 ? 1 : 0;
    _selectedWorker = widget.staff[workerIndex];
    _selectedRole = widget.roles[roleIndex];
    _workerWheel = WheelPickerController(
      itemCount: widget.staff.length,
      initialIndex: workerIndex,
    );
    _roleWheel = WheelPickerController(
      itemCount: widget.roles.length,
      initialIndex: roleIndex,
    );
  }

  @override
  void dispose() {
    _batchesController.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onAdd(
      ShiftModel(
        bakeryId: _selectedWorker.bakeryId,
        workerId: _selectedWorker.workerId,
        branchId: _selectedWorker.branchId,
        workerName: _selectedWorker.workerName,
        wage: 0,
        role: [_selectedRole],
        numberOfBatches: [
          int.tryParse(_batchesController.text.toEnglishDigits()) ?? 0,
        ],
        date: DateTime.now(),
      ),
    );
    Navigator.pop(context);
  }

  Widget _box({
    required bool isDark,
    required Widget child,
    double? width,
    bool padding = false,
  }) {
    return Container(
      width: width,
      height: _boxHeight,
      padding: padding ? .symmetric(horizontal: 5) : .zero,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? ThemingColors.darkGrey : ThemingColors.white,
        borderRadius: BorderRadius.circular(15),
        border: .all(
          width: 1,
          color: isDark
              ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
              : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
        ),
      ),
      child: child,
    );
  }

  Widget _wheelGroup({
    required int flex,
    required double arrowSize,
    required Widget box,
  }) {
    return Expanded(
      flex: flex,
      child: Row(
        children: [
          Icon(
            Icons.arrow_right,
            size: arrowSize,
            color: ThemingColors.primaryColor,
          ),
          Expanded(child: box),
          Icon(
            Icons.arrow_left,
            size: arrowSize,
            color: ThemingColors.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _backButton({double horizontal = 0}) {
    return InkWell(
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () => Navigator.pop(context),
      child: GlassCard(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.symmetric(vertical: 2, horizontal: horizontal),
        child: const Icon(
          Icons.arrow_back,
          size: 18,
          color: ThemingColors.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    const wheelStyle = WheelPickerStyle(
      itemExtent: 33,
      surroundingOpacity: 0.2,
      diameterRatio: 10,
      magnification: 1,
    );

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        titlePadding: const EdgeInsets.only(top: 20, left: 20, right: 20),
        contentPadding: const EdgeInsets.fromLTRB(0, 40, 10, 40),
        actionsPadding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(35),
          side: BorderSide(
            width: 1,
            color: isDark
                ? ThemingColors.white.withAlpha((0.4 * 255).toInt())
                : ThemingColors.black.withAlpha((0.4 * 255).toInt()),
          ),
        ),
        backgroundColor: isDark
            ? ThemingColors.black.withAlpha((0.4 * 255).toInt())
            : ThemingColors.black.withAlpha((0.04 * 255).toInt()),
        title: Container(
          padding: .symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? ThemingColors.darkGrey : ThemingColors.white,
            borderRadius: .circular(15),
            border: .all(
              width: 1,
              color: isDark
                  ? ThemingColors.white.withAlpha((0.15 * 255).toInt())
                  : ThemingColors.black.withAlpha((0.2 * 255).toInt()),
            ),
          ),
          child: Center(
            child: Text("addWorker".tr(), style: const TextStyle(fontSize: 20)),
          ),
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: _boxHeight,
          child: Row(
            children: [
              _wheelGroup(
                flex: 3,
                arrowSize: 22,
                box: _box(
                  isDark: isDark,
                  child: WheelPicker(
                    controller: _workerWheel,
                    looping: false,
                    style: wheelStyle,
                    onIndexChanged: (index, _) {
                      _selectedWorker = widget.staff[index];
                    },
                    builder: (context, index) {
                      return Center(
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 6,
                                end: 8,
                              ),
                              child: CircleAvatar(
                                radius: 13,
                                backgroundColor: ThemingColors.primaryColor
                                    .withAlpha((0.3 * 255).toInt()),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                widget.staff[index].workerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              _wheelGroup(
                flex: 2,
                arrowSize: 20,
                box: _box(
                  isDark: isDark,
                  child: WheelPicker(
                    controller: _roleWheel,
                    looping: false,
                    style: wheelStyle,
                    onIndexChanged: (index, _) {
                      _selectedRole = widget.roles[index];
                    },
                    builder: (context, index) {
                      return Center(
                        child: Text(
                          widget.roles[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  ),
                ),
              ),
              _box(
                isDark: isDark,
                width: 45,
                padding: true,
                child: Center(
                  child: TextFormField(
                    controller: _batchesController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                    onTap: () {
                      _batchesController.text = "";
                      setState(() => _isValid = false);
                    },
                    onChanged: (text) {
                      final int? input = int.tryParse(text.toEnglishDigits());
                      setState(() => _isValid = input != null && input > 0);
                    },
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5),
                        borderSide: const BorderSide(
                          color: ThemingColors.primaryColor,
                          width: 0.15,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5),
                        borderSide: const BorderSide(
                          color: ThemingColors.primaryColor,
                          width: 0.15,
                        ),
                      ),
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              if (_isValid)
                _backButton(horizontal: 10)
              else
                Expanded(child: _backButton()),
              if (_isValid) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    hoverColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: _submit,
                    child: GlassCard(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: const Icon(
                        Icons.done,
                        size: 18,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
