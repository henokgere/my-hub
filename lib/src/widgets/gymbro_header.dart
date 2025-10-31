import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

class GymbroHeader extends StatefulWidget {
  final int state;
  final bool takeNote;
  final double width;
  final double height;

  const GymbroHeader({
    super.key,
    this.state = 0,
    this.takeNote = false,
    this.width = 200,
    this.height = 200,
  });

  @override
  State<GymbroHeader> createState() => _GymbroHeaderState();
}

class _GymbroHeaderState extends State<GymbroHeader> {
  Artboard? _artboard;
  SMINumber? _jymboStateInput;
  SMITrigger? _takeNoteTrigger;

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'MAIN');

    if (controller == null) {
      debugPrint('No state machine found in Rive file');
      return;
    }

    artboard.addController(controller);

    debugPrint('Rive inputs:');
    for (final i in controller.inputs) {
      debugPrint(' - ${i.name} (${i.runtimeType})');
    }

    _jymboStateInput = controller.findInput<double>('JymboState') as SMINumber?;
    _takeNoteTrigger = controller.findInput<bool>('takeNote') as SMITrigger?;

    if (_jymboStateInput == null) {
      debugPrint('No input named JymboState found');
    }
    if (_takeNoteTrigger == null) {
      debugPrint('No trigger named takeNote found');
    }

    // Safely set the state value
    if (_jymboStateInput != null) {
      _jymboStateInput!.value = widget.state.toDouble();
    }

    // Fire the note trigger if requested
    if (widget.takeNote && _takeNoteTrigger != null) {
      _takeNoteTrigger!.fire();
    }

    setState(() {
      _artboard = artboard;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      alignment: Alignment.center,
      child: _artboard == null
          ? RiveAnimation.asset(
              'assets/rive/gymbro.riv',
              onInit: _onRiveInit,
              fit: BoxFit.contain,
            )
          : Rive(
              artboard: _artboard!,
              fit: BoxFit.contain,
            ),
    );
  }
}
