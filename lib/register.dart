import 'dart:convert'; // For Base64 conversion on Web
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http; // Alias http for Web/Web3 use
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:typed_data';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nomprenom = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  // Default role in English to match the dropdown 1337
  String selectedRole = "Manufacturer";
  bool isLoading = false; 

  // AI Variables
  XFile? _documentImage;
  bool _isVerifyingAI = false;
  bool _isIdentityVerified = false;
  String _aiFeedback = "";

  // RPC Config
  String get rpcUrl {
    if (kIsWeb) return "https://ethereum-sepolia-rpc.publicnode.com";
    return "http://10.0.2.2:7545";
  }
//final String rpcUrl = "https://ethereum-sepolia-rpc.publicnode.com";
  final String contractAddress = "0x1F4B081353d7F4D390aEF8D6eC42D9cdf4ddc537";
  final String privateKey = "dae4dc217152f3928a177361d2b44b516d516cb4818402e13b48552dd4f3641a";

  Future<void> _pickDocument() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _documentImage = image;
        _isIdentityVerified = false;
        _aiFeedback = "";
      });
      _verifyDocumentWithRealHybridAI(image);
    }
  }

  // --- Hybrid AI Function (Real for Web & Mobile) ---
  Future<void> _verifyDocumentWithRealHybridAI(XFile imageFile) async {
    setState(() => _isVerifyingAI = true);
    String scannedText = "";

    try {
      // 1. Web Scenario (Real AI via API)
      if (kIsWeb) {
        // Use Free OCR API because ML Kit doesn't work on Web
        scannedText = await _analyzeImageOnWeb(imageFile);
      } 
      // 2. Mobile Scenario (Real AI via Google ML Kit)
      else {
        final inputImage = InputImage.fromFilePath(imageFile.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        scannedText = recognizedText.text;
        textRecognizer.close();
      }

      print("Extracted Text: $scannedText");

      // --- Verification Algorithm ---
      bool isValid = false;
      String lowerText = scannedText.toLowerCase();
      
      // Keywords (kept mixed languages to detect local documents)
      if (
          lowerText.contains("formation") || 
          lowerText.contains("attestation") || 
          lowerText.contains("industrielle") ||  
          lowerText.contains("mecanique") || 
          lowerText.contains("constructeur")
          ) {
        isValid = true;
      }

      setState(() {
        _isVerifyingAI = false;
        _isIdentityVerified = isValid;
        _aiFeedback = isValid 
            ? "Document verified successfully ✅" 
            : "Failed: No clear official data found in image ❌";
      });

    } catch (e) {
      print("AI Error: $e");
      setState(() {
        _isVerifyingAI = false;
        _aiFeedback = "Connection error with verification service: $e";
      });
    }
  }

  // --- Web Helper Function (OCR API) ---
 Future<String> _analyzeImageOnWeb(XFile image) async {
  try {
    print("🌐 Starting Web OCR...");

    // 1. Read bytes
    Uint8List bytes = await image.readAsBytes();

    // 🔍 SIZE OPTIMIZATION: If > 1MB, free API might reject.
    print("📏 Image Size: ${(bytes.lengthInBytes / 1024).toStringAsFixed(2)} KB");

    // 2. Convert Base64
    String base64Image = "data:image/jpeg;base64," + base64Encode(bytes);

    // 3. URL with PROXY to avoid CORS errors
    var url = Uri.parse('https://corsproxy.io/?https://api.ocr.space/parse/image');

    var response = await http.post(url, body: {
      'base64Image': base64Image,
      'apikey': 'helloworld', 
      'language': 'fre',     
      'isOverlayRequired': 'false',
      'OCREngine': '1',       
      'scale': 'true', 
      'detectOrientation': 'true',
    });

    print("📡 HTTP Status: ${response.statusCode}");

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);

      // Check for API errors
      if (jsonResponse['IsErroredOnProcessing'] == true) {
         String errorMsg = jsonResponse['ErrorMessage'].toString();
         print("❌ API Error: $errorMsg");
         
         if (errorMsg.contains("file size")) {
           print("💡 TIP: Image is too large for the free key.");
         }
         return "";
      }

      if (jsonResponse['ParsedResults'] != null && jsonResponse['ParsedResults'].isNotEmpty) {
        return jsonResponse['ParsedResults'][0]['ParsedText'];
      }
    } else {
      print("❌ Network Error: ${response.body}");
    }
  } catch (e) {
    print("❌ Web OCR Exception: $e");
  }
  return "";
}

  Future<void> registerUser(String nom, String email, String password, String role) async {
    setState(() => isLoading = true);
    try {
      final client = Web3Client(rpcUrl, http.Client()); 
      final credentials = EthPrivateKey.fromHex(privateKey);

      final String contractAbi = '''
      [
  {
    "inputs": [
      {
        "internalType": "uint256",
        "name": "",
        "type": "uint256"
      }
    ],
    "name": "ItemsInInventory",
    "outputs": [
      {
        "internalType": "string",
        "name": "email",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "password",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "role",
        "type": "string"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "email",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "password",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "role",
        "type": "string"
      }
    ],
    "name": "addItem",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "email",
        "type": "string"
      }
    ],
    "name": "getUser",
    "outputs": [
      {
        "internalType": "string[]",
        "name": "",
        "type": "string[]"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  }
]
      ''';

      final contract = DeployedContract(
        ContractAbi.fromJson(contractAbi, "Auth"),
        EthereumAddress.fromHex(contractAddress),
      );

      final function = contract.function("addItem");

      final transaction = Transaction.callContract(
        contract: contract,
        function: function,
        parameters: [email, password, role],
        maxGas: 1000000,
      );

      final txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: 11155111,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration Successful!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // English Logic: Check against English role names
    bool needsVerification = (selectedRole == 'Manufacturer' || selectedRole == 'Mechanic');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("AutoLedger AI"), backgroundColor: Colors.blue),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (kIsWeb) 
                  Text("Web Mode (Online AI) 🌐", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                
                SizedBox(height: 20),
                TextField(
                  controller: nomprenom,
                  decoration: InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  // English Roles
                  items: ["Manufacturer", "Seller", "Mechanic"]
                      .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value!;
                      _isIdentityVerified = false;
                      _documentImage = null;
                      _aiFeedback = "";
                    });
                  },
                  decoration: InputDecoration(labelText: "Role", border: OutlineInputBorder()),
                ),
                SizedBox(height: 24),

                if (needsVerification) ...[
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      border: Border.all(color: Colors.blue),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text("Smart Document Verification", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        if (_documentImage == null)
                          ElevatedButton.icon(
                            onPressed: _pickDocument,
                            icon: Icon(Icons.upload),
                            label: Text("Scan Official Document"),
                          )
                        else
                          Column(
                            children: [
                              Text("Analyzing...", style: TextStyle(fontStyle: FontStyle.italic)),
                              SizedBox(height: 10),
                              if (_isVerifyingAI)
                                CircularProgressIndicator()
                              else
                                Text(
                                  _aiFeedback,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _isIdentityVerified ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                ],

                ElevatedButton(
                  onPressed: (isLoading || (needsVerification && !_isIdentityVerified))
                      ? null
                      : () {
                          registerUser(
                            nomprenom.text,
                            emailController.text,
                            passwordController.text,
                            selectedRole,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    minimumSize: Size(double.infinity, 50),
                  ),
                  child: isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Sign Up", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}