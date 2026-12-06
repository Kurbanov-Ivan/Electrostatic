import 'package:flutter/material.dart';
import 'physics.dart';

enum _ActivePopup { none, viewMode, viewOptions, examples }

class MainInterface extends StatefulWidget {
  final PhysicSimulation physic;

  const MainInterface(this.physic, {super.key});

  @override
  State<MainInterface> createState() => MainInterfaceState();
}

class MainInterfaceState extends State<MainInterface> {
  late int _selectedIndex;
  late int _selectedAddSubMode;
  int _selectedViewMode = 0;

  late bool _showForces;
  late bool _showField;
  late bool _showSplitValues;

  _ActivePopup _activePopup = _ActivePopup.none;

  static const double _sliderMin = -1.0;
  static const double _sliderMax = 1.0;
  static const int _sliderDivisions = 40;

  double _editSliderValue = 0.0;
  late double _addSliderValue;

  static const Color _panelBgColor = Color(0xFFF6F6F7);
  static const Color _panelBorderColor = Color(0xFFEBEBED);
  static const Color _primaryDark = Color.fromRGBO(64, 64, 64, 1);
  static const double _rowWidth = 422.0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.physic.editMode.index;
    _showForces = widget.physic.showForce;
    _showField = widget.physic.showStrength;
    _showSplitValues = widget.physic.showPotential;
    _selectedAddSubMode = widget.physic.selectObjectType;
    _addSliderValue = widget.physic.selectQ.clamp(_sliderMin, _sliderMax);
  }

  void setEditSliderValue(double value) {
    setState(() {
      _editSliderValue = value.clamp(_sliderMin, _sliderMax);
    });
  }

  String _getAssetPath(String name, bool isActive) {
    return isActive
        ? 'assets/images/${name}_press.png'
        : 'assets/images/$name.png';
  }

  String get _currentViewModeIconName {
    switch (_selectedViewMode) {
      case 1:
        return 'fi_grad';
      case 2:
        return 'fi';
      case 0:
      default:
        return 'e';
    }
  }

  void _handleModeChanged(int id) {
    final modes = EditMode.values;
    if (id >= 0 && id < modes.length) {
      widget.physic.switchEditMode(modes.elementAt(id));
    }
  }

  void _togglePopup(_ActivePopup popup) {
    final bool isOpening = _activePopup != popup;
    setState(() {
      _activePopup = isOpening ? popup : _ActivePopup.none;
      if (isOpening && _selectedIndex != 0) {
        _selectedIndex = 0;
        _handleModeChanged(0);
      }
    });
  }

  void _closePopup() {
    if (_activePopup != _ActivePopup.none) {
      setState(() {
        _activePopup = _ActivePopup.none;
      });
    }
  }

  void _handleDeletePressed() {
    widget.physic.deleteObject();
  }

  void _handleExampleSelected(int exampleIndex) {
    widget.physic.loadExample(exampleIndex);
    _closePopup();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = _selectedIndex == 1;
    final bool isAddMode = _selectedIndex == 2;
    final bool hasPopup = _activePopup != _ActivePopup.none;

    return Stack(
      children: [
        if (hasPopup)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _closePopup,
            ),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (isEditMode) ...[
                        _buildEditRow(),
                        const SizedBox(height: 10),
                      ],
                      if (isAddMode) ...[
                        _buildAddRow(),
                        const SizedBox(height: 10),
                      ],
                      if (_activePopup == _ActivePopup.viewMode) ...[
                        _buildViewModePopup(),
                        const SizedBox(height: 10),
                      ],
                      if (_activePopup == _ActivePopup.viewOptions) ...[
                        _buildViewOptionsPopup(),
                        const SizedBox(height: 10),
                      ],
                      if (_activePopup == _ActivePopup.examples) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: _buildExamplesPopup(),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _buildBottomRow(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditRow() {
    return SizedBox(
      width: _rowWidth,
      child: Row(
        children: [
          Expanded(
            child: _buildSliderPanel(
              value: _editSliderValue,
              onChanged: (v) {
                setState(() => _editSliderValue = v);
                widget.physic.onSelectQ(v);
              },
            ),
          ),
          const SizedBox(width: 10),
          _buildPanelContainer(
            child: _buildSquareButton(
              icon: Icons.delete_outline,
              label: 'Удалить',
              onTap: _handleDeletePressed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRow() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 256,
          child: _buildSliderPanel(
            value: _addSliderValue,
            onChanged: (v) {
              setState(() => _addSliderValue = v);
              widget.physic.onSelectQ(v);
            },
          ),
        ),
        const SizedBox(height: 10),
        _buildPanelContainer(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSquareButton(
                isToggle: true,
                isActive: _selectedAddSubMode == 0,
                icon: Icons.circle,
                label: 'Точка',
                onTap: () {
                  setState(() => _selectedAddSubMode = 0);
                  widget.physic.selectObjectType = 0;
                },
              ),
              const SizedBox(width: 4),
              _buildSquareButton(
                isToggle: true,
                isActive: _selectedAddSubMode == 1,
                icon: Icons.horizontal_rule,
                label: 'Линия',
                onTap: () {
                  setState(() => _selectedAddSubMode = 1);
                  widget.physic.selectObjectType = 1;
                },
              ),
              const SizedBox(width: 4),
              _buildSquareButton(
                isToggle: true,
                isActive: _selectedAddSubMode == 2,
                icon: Icons.circle_outlined,
                label: 'Сфера',
                onTap: () {
                  setState(() => _selectedAddSubMode = 2);
                  widget.physic.selectObjectType = 2;
                },
              ),
              const SizedBox(width: 4),
              _buildSquareButton(
                isToggle: true,
                isActive: _selectedAddSubMode == 3,
                icon: Icons.control_point,
                label: 'Пробный',
                onTap: () {
                  setState(() => _selectedAddSubMode = 3);
                  widget.physic.selectObjectType = 3;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildViewModePopup() {
    return _buildPanelContainer(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSquareButton(
            isToggle: true,
            isActive: _selectedViewMode == 0,
            assetPath: _getAssetPath('e', _selectedViewMode == 0),
            onTap: () {
              setState(() => _selectedViewMode = 0);
              widget.physic.setViewMode(ViewMode.strength);
            },
          ),
          const SizedBox(width: 4),
          _buildSquareButton(
            isToggle: true,
            isActive: _selectedViewMode == 1,
            assetPath: _getAssetPath('fi_grad', _selectedViewMode == 1),
            onTap: () {
              setState(() => _selectedViewMode = 1);
              widget.physic.setViewMode(ViewMode.potential);
            },
          ),
          const SizedBox(width: 4),
          _buildSquareButton(
            isToggle: true,
            isActive: _selectedViewMode == 2,
            assetPath: _getAssetPath('fi', _selectedViewMode == 2),
            onTap: () {
              setState(() => _selectedViewMode = 2);
              widget.physic.setViewMode(ViewMode.potentialLine);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildViewOptionsPopup() {
    return _buildPanelContainer(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSquareButton(
            isToggle: true,
            isActive: _showForces,
            assetPath: _getAssetPath('f', _showForces),
            onTap: () {
              setState(() => _showForces = !_showForces);
              widget.physic.showForce = _showForces;
              widget.physic.updateViewParametrs();
            },
          ),
          const SizedBox(width: 4),
          _buildSquareButton(
            isToggle: true,
            isActive: _showField,
            assetPath: _getAssetPath('e', _showField),
            onTap: () {
              setState(() => _showField = !_showField);
              widget.physic.showStrength = _showField;
              widget.physic.updateViewParametrs();
            },
          ),
          const SizedBox(width: 4),
          _buildSquareButton(
            isToggle: true,
            isActive: _showSplitValues,
            assetPath: _getAssetPath('fi', _showSplitValues),
            onTap: () {
              setState(() => _showSplitValues = !_showSplitValues);
              widget.physic.showPotential = _showSplitValues;
              widget.physic.updateViewParametrs();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExamplesPopup() {
    return _buildPanelContainer(
      child: SizedBox(
        width: 210,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextMenuButton('Один заряд', () => _handleExampleSelected(0)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Два заряда', () => _handleExampleSelected(1)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Пластина', () => _handleExampleSelected(2)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Конденсатор', () => _handleExampleSelected(3)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Сфера', () => _handleExampleSelected(4)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Три заряда', () => _handleExampleSelected(5)),
            const SizedBox(height: 4),
            _buildTextMenuButton('Четыре заряда', () => _handleExampleSelected(6)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomRow() {
    final bool isViewModeOpen = _activePopup == _ActivePopup.viewMode;
    final bool isViewOptionsOpen = _activePopup == _ActivePopup.viewOptions;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPanelContainer(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildModeToggle(0, 'move', 'Двигать'),
              const SizedBox(width: 4),
              _buildModeToggle(1, 'edit', 'Правка'),
              const SizedBox(width: 4),
              _buildModeToggle(2, 'add', 'Добавить'),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _buildPanelContainer(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSquareButton(
                assetPath: _getAssetPath(_currentViewModeIconName, isViewModeOpen),
                label: 'Режим',
                isActive: isViewModeOpen,
                onTap: () => _togglePopup(_ActivePopup.viewMode),
              ),
              const SizedBox(width: 4),
              _buildSquareButton(
                assetPath: _getAssetPath('v', isViewOptionsOpen),
                label: 'Вид',
                isActive: isViewOptionsOpen,
                onTap: () => _togglePopup(_ActivePopup.viewOptions),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _buildPanelContainer(
          child: _buildSquareButton(
            icon: Icons.more_horiz,
            label: 'Примеры',
            isActive: _activePopup == _ActivePopup.examples,
            onTap: () => _togglePopup(_ActivePopup.examples),
          ),
        ),
      ],
    );
  }
  Widget _buildTextMenuButton(String title, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _panelBorderColor, width: 1),
          ),
          alignment: Alignment.centerLeft,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _primaryDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliderPanel({
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    final double clampedValue = value.clamp(_sliderMin, _sliderMax);
    final double snappedValue = (clampedValue * 20).round() / 20.0;

    return Container(
      height: 72,
      padding: const EdgeInsets.only(left: 8, right: 14),
      decoration: BoxDecoration(
        color: _panelBgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _panelBorderColor, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _primaryDark,
                inactiveTrackColor: _panelBorderColor,
                thumbColor: _primaryDark,
                overlayColor: _primaryDark.withValues(alpha: 0.12),
                trackHeight: 4.0,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
                tickMarkShape: SliderTickMarkShape.noTickMark,
              ),
              child: Slider(
                value: snappedValue,
                min: _sliderMin,
                max: _sliderMax,
                divisions: _sliderDivisions,
                onChanged: (rawValue) {
                  final double rounded = (rawValue * 20).round() / 20.0;
                  onChanged(rounded);
                },
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 62,
            child: Text(
              '${snappedValue.toStringAsFixed(2)} Кл',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _panelBgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _panelBorderColor, width: 1),
      ),
      child: child,
    );
  }

  Widget _buildModeToggle(int index, String iconName, String label) {
    final bool isActive = _selectedIndex == index;
    return _buildSquareButton(
      isToggle: true,
      isActive: isActive,
      assetPath: _getAssetPath(iconName, isActive),
      label: label,
      onTap: () {
        _closePopup();
        if (_selectedIndex != index) {
          setState(() => _selectedIndex = index);
          _handleModeChanged(index);
        }
      },
    );
  }

  Widget _buildSquareButton({
    String? assetPath,
    IconData? icon,
    String? label,
    required VoidCallback onTap,
    bool isActive = false,
    bool isToggle = false,
  }) {
    final Color bgColor = isActive
        ? _primaryDark
        : (isToggle ? Colors.transparent : Colors.white);
    final Color fgColor = isActive ? Colors.white : _primaryDark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(13),
          border: isToggle && !isActive
              ? null
              : Border.all(
                  color: isActive ? _primaryDark : _panelBorderColor,
                  width: 1,
                ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetPath != null)
              Image.asset(
                assetPath,
                width: label == null ? 26 : 22,
                height: label == null ? 26 : 22,
              )
            else if (icon != null)
              Icon(icon, size: label == null ? 26 : 22, color: fgColor),
            if (label != null) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
