import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:ocr/parser/document_parser.dart';

import '../model/bank_details_model.dart';
import '../model/card_detail_model.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart'; // Gallery upload mate

enum ScanMode { card, passbook }

class ScannerScreen extends StatefulWidget {

  final ScanMode initialMode;
  const ScannerScreen({super.key, required this.initialMode});

  @override
  _ScannerScreenState createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  bool _isProcessing = false;
  final ParserLogic _parser = ParserLogic();
  late ScanMode _currentMode;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras[0], ResolutionPreset.high);
    await _controller!.initialize();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _uploadFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _processImage(image.path);
    }
  }

  Future<void> _scanDocument() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() => _isProcessing = true);
    try {
      final XFile image = await _controller!.takePicture();
      await _processImage(image.path);
    } catch (e) {
      _showError("Capture Error: $e");
    } finally {
      setState(() => _isProcessing = false);
    }
  }


  Future<void> _processImage(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    String rawText = recognizedText.text;
    textRecognizer.close();

    if (rawText.trim().isEmpty) {
      _showError("No text found in scan.");
      return;
    }

    if (_currentMode == ScanMode.card) {
      var details = _parser.parseCard(rawText);
      _showCardResult(details);
    } else {
      BankDetails bankDetails = _parser.parsePassbook(rawText);
      _showBankResult(bankDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text("Document Scanner"),
        actions: [
          DropdownButton<ScanMode>(
            value: _currentMode,
            items: [
              DropdownMenuItem(value: ScanMode.card, child: Text("Card"), ),
              DropdownMenuItem(value: ScanMode.passbook, child: Text("Passbook")),
            ],
            onChanged: (val) => setState(() => _currentMode = val!),
          ),
        ],
      ),
      body: Stack(
        children: [
          CameraPreview(_controller!),

          Center(
            child: Container(
              width: 320,
              height: _currentMode == ScanMode.card ? 200 : 400,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueAccent, width: 3),
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_currentMode == ScanMode.passbook)
            FloatingActionButton.small(
              heroTag: "gallery",
              onPressed: _uploadFromGallery,
              child: Icon(Icons.image),
            ),
          SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: "scan",
            onPressed: _isProcessing ? null : _scanDocument,
            label: Text(_isProcessing ? "Processing..." : "Scan ${_currentMode.name.toUpperCase()}"),
            icon: Icon(Icons.camera),
          ),
        ],
      ),
    );
  }

  void _showCardResult(CardDetails details) {
    String masked = details.cardNumber.length > 4
        ? "XXXX XXXX XXXX ${details.cardNumber.substring(details.cardNumber.length - 4)}"
        : details.cardNumber;

    _showResultSheet(
      title: "Card Details",
      children: [
        ListTile(
          leading: const Icon(Icons.credit_card),
          title: const Text("Number"),
          subtitle: Text(masked),
        ),
        ListTile(
          leading: const Icon(Icons.calendar_today),
          title: const Text("Expiry"),
          subtitle: Text(details.expiryDate),
        ),
      ],
    );
  }

  void _showBankResult(BankDetails details) {
    _showResultSheet(
      title: "Bank Details",
      children: [
        ListTile(
          leading: const Icon(Icons.person),
          title: const Text("A/C Holder"),
          subtitle: Text(details.holderName),
        ),
        ListTile(
          leading: const Icon(Icons.account_balance_wallet),
          title: const Text("Account No"),
          subtitle: Text(details.accountNumber),
        ),
        ListTile(
          leading: const Icon(Icons.code),
          title: const Text("IFSC Code"),
          subtitle: Text(details.ifscCode),
        ),
      ],
    );
  }

  void _showResultSheet({required String title, required List<Widget> children}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(c).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                width: 40,
                height: 5,

                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              ...children,
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
