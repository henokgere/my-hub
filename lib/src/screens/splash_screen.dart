import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rive/rive.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navTimer;
  Timer? _hoverTimer;
  Timer? _gunTimer;
  Timer? _boomTimer;

  StateMachineController? _controller;
  SMIInput<bool>? _hover;
  SMIInput<bool>? _guns;
  SMITrigger? _blowUp;

  @override
  void initState() {
    super.initState();

    // Navigation timer
    _navTimer = Timer(const Duration(seconds: 10), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    });
  }

  void _onRiveInit(Artboard artboard) {
    try {
      _controller =
          StateMachineController.fromArtboard(artboard, 'State Machine 1');
      if (_controller == null) {
        debugPrint('No state machine named "State Machine 1" found');
        // fallback: play first animation
        if (artboard.animations.isNotEmpty) {
          artboard
              .addController(SimpleAnimation(artboard.animations.first.name));
        }
        return;
      }

      artboard.addController(_controller!);

      // --- DEBUG: list all inputs so you can confirm exact names/types ---
      debugPrint('Rive inputs:');
      for (final i in _controller!.inputs) {
        debugPrint(' - ${i.name} (type: ${i.runtimeType})');
      }

      // --- find inputs by the exact names you saw in debug log ---
      _hover = _controller!.findInput<bool>('hover (step 1)');
      _guns = _controller!.findInput<bool>('Guns (step 2)');
      _blowUp = _controller!.findInput<bool>('Blow up (step 3)') as SMITrigger?;

      debugPrint(
          'found hover: ${_hover != null}, guns: ${_guns != null}, blowUp trigger: ${_blowUp != null}');

      // // If the state machine requires hover first, set it (so gun input is accepted).
      if (_hover != null) {
        _hoverTimer = Timer(const Duration(seconds: 5), () {
          debugPrint('[${DateTime.now()}] -> Setting Hover = true (5s)');
          _hover!.value = true;
        });
      }

      // Schedule the Guns toggle only after we've confirmed _guns exists
      if (_guns != null) {
        _gunTimer = Timer(const Duration(seconds: 5), () {
          debugPrint('[${DateTime.now()}] -> Setting Guns = true (5s)');
          _guns!.value = true;
        });
      } else {
        debugPrint(
            'Guns input not found — check the exact name from the debug log above.');
      }

      // Schedule the BlowUp trigger using correct trigger type
      if (_blowUp != null) {
        _boomTimer = Timer(const Duration(seconds: 7), () {
          debugPrint('[${DateTime.now()}] -> Firing BlowUp trigger (7s)');
          _blowUp!.fire();
        });
      } else {
        debugPrint(
            'Blow up trigger not found — check the exact name from the debug log above.');
      }
    } catch (e, st) {
      debugPrint('Rive init error: $e\n$st');
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _hoverTimer?.cancel();
    _gunTimer?.cancel();
    _boomTimer?.cancel();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 320,
                height: 320,
                child: RiveAnimation.asset(
                  'assets/rive/robot.riv',
                  fit: BoxFit.contain,
                  onInit: _onRiveInit,
                  stateMachines: const ['State Machine 1'],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'my-hub',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
