import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../providers/onboarding_provider.dart';
import '../utils/constants.dart';

class OnboardingQuestionScreen extends ConsumerStatefulWidget {
  const OnboardingQuestionScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OnboardingQuestionScreen> createState() =>
      _OnboardingQuestionScreenState();
}

class _OnboardingQuestionScreenState
    extends ConsumerState<OnboardingQuestionScreen>
    with TickerProviderStateMixin {
  // -----------------------------------------------------------------
  // Controllers & UI
  // -----------------------------------------------------------------
  final TextEditingController _textController = TextEditingController();

  // Audio recording
  late final RecorderController _recorderController;

  // Video recording
  CameraController? _cameraController;
  VideoPlayerController? _videoPlayerController;
  List<CameraDescription>? _cameras;

  // State
  bool _isRecording = false;
  String? _audioPath;
  String? _videoPath;
  bool _cameraInitialized = false;

  // -----------------------------------------------------------------
  // Lifecycle
  // -----------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _recorderController = RecorderController();
    _recorderController.checkPermission();
    _initCamera();
  }

  @override
  void dispose() {
    _textController.dispose();
    _recorderController.dispose();
    _videoPlayerController?.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  // -----------------------------------------------------------------
  // Camera
  // -----------------------------------------------------------------
  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController =
            CameraController(_cameras![0], ResolutionPreset.medium);
        await _cameraController!.initialize();
        setState(() => _cameraInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  // -----------------------------------------------------------------
  // File helpers
  // -----------------------------------------------------------------
  Future<String> _getFilePath(String ext) async {
    final dir = await getTemporaryDirectory();
    return p.join(
      dir.path,
      'onboard_${DateTime.now().millisecondsSinceEpoch}.$ext',
    );
  }

  // -----------------------------------------------------------------
  // Audio recording
  // -----------------------------------------------------------------
  Future<void> _startRecordingAudio() async {
    try {
      final path = await _getFilePath('m4a');
      await _recorderController.record(path: path);
      setState(() {
        _isRecording = true;
        _audioPath = path;
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<void> _stopRecordingAudio({required bool save}) async {
    try {
      final path = await _recorderController.stop();
      setState(() {
        _isRecording = false;
        if (save && path != null) {
          _audioPath = path;
          ref.read(onboardingProvider.notifier).setAudioPath(_audioPath);
        } else {
          _audioPath = null;
          ref.read(onboardingProvider.notifier).setAudioPath(null);
        }
      });
    } catch (e) {
      debugPrint('Error stopping recording: $e');
    }
  }

  // -----------------------------------------------------------------
  // Video recording
  // -----------------------------------------------------------------
  Future<void> _startVideoRecordingFlow() async {
    if (!_cameraInitialized || _cameraController == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera not ready')),
      );
      return;
    }

    final path = await _getFilePath('mp4');
    await _cameraController!.startVideoRecording();

    bool stopped = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(Constants.panel),
        title: const Text('Recording video...'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12),
            Text('Tap Stop when done.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (!stopped) {
                final xFile = await _cameraController!.stopVideoRecording();
                await xFile.saveTo(path);
                stopped = true;
                if (mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Stop'),
          ),
          TextButton(
            onPressed: () async {
              if (!stopped) {
                await _cameraController!.stopVideoRecording();
                stopped = true;
              }
              if (mounted) Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (stopped) {
      _videoPath = path;
      ref.read(onboardingProvider.notifier).setVideoPath(_videoPath);
      await _initVideoPlayer();
    }
  }

  Future<void> _initVideoPlayer() async {
    if (_videoPath == null) return;

    _videoPlayerController = VideoPlayerController.file(File(_videoPath!));
    await _videoPlayerController!.initialize();
    setState(() {});
  }

  // -----------------------------------------------------------------
  // Delete helpers
  // -----------------------------------------------------------------
  void _deleteAudio() {
    if (_audioPath != null) {
      try {
        final f = File(_audioPath!);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
    setState(() => _audioPath = null);
    ref.read(onboardingProvider.notifier).setAudioPath(null);
  }

  void _deleteVideo() {
    if (_videoPath != null) {
      try {
        final f = File(_videoPath!);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }
    setState(() => _videoPath = null);
    ref.read(onboardingProvider.notifier).setVideoPath(null);
  }

  // -----------------------------------------------------------------
  // Submit
  // -----------------------------------------------------------------
  void _onSubmit() {
    ref.read(onboardingProvider.notifier).setQuestionText(_textController.text);
    ref.read(onboardingProvider.notifier).logState();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Submitted'),
        content: const Text('Your answers were logged to console.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  bool get _hasAssetOrText =>
      _audioPath != null ||
          _videoPath != null ||
          _textController.text.trim().isNotEmpty;

  // -----------------------------------------------------------------
  // UI
  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final themeText = GoogleFonts.inter(color: Colors.white);

    return Scaffold(
      backgroundColor: const Color(Constants.bg),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Container(
          height: 6,
          width: double.infinity,
          margin: const EdgeInsets.only(right: 32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white12,
          ),
          child: const FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.7,
            child: ColoredBox(
              color: Colors.blueAccent,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question title
                Text(
                  'Why do you want to host with us?',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Text input
                TextField(
                  controller: _textController,
                  maxLines: 6,
                  maxLength: 600,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(Constants.panel),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    hintText: '/ Start typing here',
                    hintStyle: const TextStyle(color: Colors.white54),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Live waveform while recording
                if (_isRecording)
                  Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(Constants.panel),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: AudioWaveforms(
                        size: Size(MediaQuery.of(context).size.width - 64, 48),
                        recorderController: _recorderController,
                        waveStyle: const WaveStyle(
                          waveColor: Colors.white,
                          extendWaveform: true,
                          showMiddleLine: false,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                // Audio recorded indicator
                if (_audioPath != null)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(Constants.panel),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.audiotrack, color: Colors.white70),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Audio recorded', style: themeText)),
                        IconButton(
                          onPressed: _deleteAudio,
                          icon: const Icon(Icons.delete, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                // Video recorded indicator
                if (_videoPath != null)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(Constants.panel),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.videocam, color: Colors.white70),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Video recorded', style: themeText)),
                        IconButton(
                          onPressed: _deleteVideo,
                          icon: const Icon(Icons.delete, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 18),

                // Action buttons
                Row(
                  children: [
                    // Mic button (only when not recorded)
                    if (_audioPath == null)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(Constants.panel),
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(12),
                          elevation: 0,
                        ),
                        onPressed: _isRecording
                            ? () => _stopRecordingAudio(save: true)
                            : _startRecordingAudio,
                        child: Icon(
                          _isRecording ? Icons.stop : Icons.mic,
                          color: Colors.white,
                        ),
                      ),
                    const SizedBox(width: 12),

                    // Video button (only when not recorded)
                    if (_videoPath == null)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(Constants.panel),
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(12),
                          elevation: 0,
                        ),
                        onPressed: _startVideoRecordingFlow,
                        child: const Icon(Icons.videocam, color: Colors.white),
                      ),
                    const Spacer(),

                    // Next button
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                      width: MediaQuery.of(context).size.width *
                          (_hasAssetOrText ? 0.48 : 0.32),
                      height: 52,
                      decoration: BoxDecoration(
                        color: _hasAssetOrText
                            ? Colors.white
                            : Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextButton(
                        onPressed: _hasAssetOrText ? _onSubmit : null,
                        child: Text(
                          'Next',
                          style: TextStyle(
                            color: _hasAssetOrText
                                ? Colors.black
                                : Colors.white38,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Video preview (if recorded)
                if (_videoPlayerController != null &&
                    _videoPlayerController!.value.isInitialized)
                  AspectRatio(
                    aspectRatio: _videoPlayerController!.value.aspectRatio,
                    child: VideoPlayer(_videoPlayerController!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
