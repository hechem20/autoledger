import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http; 
import 'package:web3dart/web3dart.dart';
import 'dart:io'; 
import 'package:flutter/foundation.dart'; 
import 'dart:typed_data'; 
import 'dart:convert'; 

class BlockchainService {
  // ⚠️ Blockchain Settings
  static const String _rpcUrl = "https://ethereum-sepolia-rpc.publicnode.com";
  static const String _privateKey = "dae4dc217152f3928a177361d2b44b516d516cb4818402e13b48552dd4f3641a"; 
  static const String _contractAddress = "0xcCF0352Cf3Abf93E8F7572b14e9723FbB6B46909";
  
  final String userEmail;
  late Web3Client _client;

  // Constructor accepting userEmail 1337
  BlockchainService(this.userEmail) { 
    _client = Web3Client(_rpcUrl, http.Client());
  }

  Future<DeployedContract> _loadContract() async {
    String abiString = '''
      [
  {
    "anonymous": false,
    "inputs": [
      {
        "indexed": true,
        "internalType": "string",
        "name": "vin",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "uint256",
        "name": "price",
        "type": "uint256"
      },
      {
        "indexed": false,
        "internalType": "address",
        "name": "seller",
        "type": "address"
      }
    ],
    "name": "AdPosted",
    "type": "event"
  },
  {
    "anonymous": false,
    "inputs": [
      {
        "indexed": true,
        "internalType": "string",
        "name": "vin",
        "type": "string"
      }
    ],
    "name": "AdRemoved",
    "type": "event"
  },
  {
    "anonymous": false,
    "inputs": [
      {
        "indexed": true,
        "internalType": "string",
        "name": "vin",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "string",
        "name": "brand",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "string",
        "name": "model",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "uint256",
        "name": "timestamp",
        "type": "uint256"
      }
    ],
    "name": "CarRegistered",
    "type": "event"
  },
  {
    "anonymous": false,
    "inputs": [
      {
        "indexed": true,
        "internalType": "string",
        "name": "vin",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "uint256",
        "name": "newMileage",
        "type": "uint256"
      },
      {
        "indexed": false,
        "internalType": "string",
        "name": "serviceType",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "string",
        "name": "notes",
        "type": "string"
      },
      {
        "indexed": false,
        "internalType": "uint256",
        "name": "timestamp",
        "type": "uint256"
      }
    ],
    "name": "ServiceLogged",
    "type": "event"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      },
      {
        "internalType": "uint256",
        "name": "_newMileage",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "_serviceType",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_notes",
        "type": "string"
      }
    ],
    "name": "addServiceLog",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "uint256",
        "name": "",
        "type": "uint256"
      }
    ],
    "name": "allVins",
    "outputs": [
      {
        "internalType": "string",
        "name": "",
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
        "name": "",
        "type": "string"
      }
    ],
    "name": "carAds",
    "outputs": [
      {
        "internalType": "uint256",
        "name": "price",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "phone",
        "type": "string"
      },
      {
        "internalType": "uint256",
        "name": "mileage",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "description",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "image",
        "type": "string"
      },
      {
        "internalType": "bool",
        "name": "isActive",
        "type": "bool"
      },
      {
        "internalType": "address",
        "name": "seller",
        "type": "address"
      },
      {
        "internalType": "string",
        "name": "email",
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
        "name": "",
        "type": "string"
      },
      {
        "internalType": "uint256",
        "name": "",
        "type": "uint256"
      }
    ],
    "name": "carHistory",
    "outputs": [
      {
        "internalType": "uint256",
        "name": "date",
        "type": "uint256"
      },
      {
        "internalType": "uint256",
        "name": "mileage",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "serviceType",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "notes",
        "type": "string"
      },
      {
        "internalType": "address",
        "name": "mechanic",
        "type": "address"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      }
    ],
    "name": "getAd",
    "outputs": [
      {
        "internalType": "uint256",
        "name": "price",
        "type": "uint256"
      },
      {
        "internalType": "uint256",
        "name": "mileage",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "phone",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "description",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "image",
        "type": "string"
      },
      {
        "internalType": "bool",
        "name": "isActive",
        "type": "bool"
      },
      {
        "internalType": "address",
        "name": "seller",
        "type": "address"
      },
      {
        "internalType": "string",
        "name": "email",
        "type": "string"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [],
    "name": "getAllVinsCount",
    "outputs": [
      {
        "internalType": "uint256",
        "name": "",
        "type": "uint256"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      }
    ],
    "name": "getCar",
    "outputs": [
      {
        "internalType": "string",
        "name": "brand",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "model",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "color",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "fuelType",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "transmission",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "bodyType",
        "type": "string"
      },
      {
        "internalType": "uint16",
        "name": "horsePower",
        "type": "uint16"
      },
      {
        "internalType": "uint16",
        "name": "year",
        "type": "uint16"
      },
      {
        "internalType": "uint256",
        "name": "manufactureDate",
        "type": "uint256"
      },
      {
        "internalType": "address",
        "name": "manufacturer",
        "type": "address"
      },
      {
        "internalType": "uint256",
        "name": "mileage",
        "type": "uint256"
      },
      {
        "internalType": "bool",
        "name": "exists",
        "type": "bool"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      }
    ],
    "name": "getCarDetails",
    "outputs": [
      {
        "internalType": "string",
        "name": "brand",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "model",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "color",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "fuelType",
        "type": "string"
      },
      {
        "internalType": "uint16",
        "name": "horsePower",
        "type": "uint16"
      },
      {
        "internalType": "uint16",
        "name": "year",
        "type": "uint16"
      },
      {
        "internalType": "uint256",
        "name": "manufactureDate",
        "type": "uint256"
      },
      {
        "internalType": "uint256",
        "name": "mileage",
        "type": "uint256"
      },
      {
        "internalType": "bool",
        "name": "exists",
        "type": "bool"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      }
    ],
    "name": "getCarHistory",
    "outputs": [
      {
        "components": [
          {
            "internalType": "uint256",
            "name": "date",
            "type": "uint256"
          },
          {
            "internalType": "uint256",
            "name": "mileage",
            "type": "uint256"
          },
          {
            "internalType": "string",
            "name": "serviceType",
            "type": "string"
          },
          {
            "internalType": "string",
            "name": "notes",
            "type": "string"
          },
          {
            "internalType": "address",
            "name": "mechanic",
            "type": "address"
          }
        ],
        "internalType": "struct CarChain.ServiceLog[]",
        "name": "",
        "type": "tuple[]"
      }
    ],
    "stateMutability": "view",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "uint256",
        "name": "index",
        "type": "uint256"
      }
    ],
    "name": "getVinByIndex",
    "outputs": [
      {
        "internalType": "string",
        "name": "",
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
        "name": "_vin",
        "type": "string"
      },
      {
        "internalType": "uint256",
        "name": "_price",
        "type": "uint256"
      },
      {
        "internalType": "uint256",
        "name": "_mileage",
        "type": "uint256"
      },
      {
        "internalType": "string",
        "name": "_phone",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_description",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_image",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_email",
        "type": "string"
      }
    ],
    "name": "postAd",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_brand",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_model",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_color",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_fuelType",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_transmission",
        "type": "string"
      },
      {
        "internalType": "string",
        "name": "_bodyType",
        "type": "string"
      },
      {
        "internalType": "uint16",
        "name": "_horsePower",
        "type": "uint16"
      },
      {
        "internalType": "uint16",
        "name": "_year",
        "type": "uint16"
      }
    ],
    "name": "registerCar",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  },
  {
    "inputs": [
      {
        "internalType": "string",
        "name": "_vin",
        "type": "string"
      }
    ],
    "name": "removeAd",
    "outputs": [],
    "stateMutability": "nonpayable",
    "type": "function"
  }
]
    ''';

    return DeployedContract(
      ContractAbi.fromJson(abiString, "CarChain"),
      EthereumAddress.fromHex(_contractAddress),
    );
  }

  Future<String> postAd(String vin, String price, String mileage, String phone, String description, String image) async {
    try {
      EthPrivateKey credentials = EthPrivateKey.fromHex(_privateKey);
      DeployedContract contract = await _loadContract();
      final function = contract.function('postAd');

      BigInt priceInt = BigInt.parse(price);
      BigInt mileageInt = mileage.isEmpty ? BigInt.zero : BigInt.parse(mileage);
      
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: contract,
          function: function,
          parameters: [vin, priceInt, mileageInt, phone, description, image, userEmail],
        ),
        chainId: 11155111,
      );
      return result;
    } catch (e) {
      print("Error postAd: $e");
      rethrow;
    }
  }

  Future<String> removeAd(String vin) async {
    try {
      EthPrivateKey credentials = EthPrivateKey.fromHex(_privateKey);
      DeployedContract contract = await _loadContract();
      final function = contract.function('removeAd');
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: contract,
          function: function,
          parameters: [vin],
        ),
        chainId: 11155111,
      );
      return result;
    } catch (e) {
      print("Error removeAd: $e");
      rethrow;
    }
  }

  // ✅ Get all cars, filtered by userEmail
  Future<List<Map<String, dynamic>>> getAllCarsForSale() async {
    List<Map<String, dynamic>> carsForSale = [];
    try {
      final contract = await _loadContract();
      final countResult = await _client.call(contract: contract, function: contract.function('getAllVinsCount'), params: []);
      int count = (countResult.first as BigInt).toInt();

      for (int i = 0; i < count; i++) {
        try {
          final vinResult = await _client.call(contract: contract, function: contract.function('getVinByIndex'), params: [BigInt.from(i)]);
          String vin = vinResult.first;
          final adData = await _client.call(contract: contract, function: contract.function('getAd'), params: [vin]);

          if (adData[5] == true) { 
            final carData = await _client.call(contract: contract, function: contract.function('getCar'), params: [vin]);
            
            // Check if this ad belongs to the logged-in user
            if ((carData.isNotEmpty) && (adData[7] == userEmail)) {
              carsForSale.add({
                'vin': vin,
                'brand': carData[0], 
                'model': carData[1], 
                'color': carData[2],
                'fuel': carData[3], 
                'transmission': carData[4],
                'hp': carData[6].toString(),
                'year': carData[7].toString(),
                'price': adData[0].toString(),
                'mileage': adData[1].toString(),
                'phone': adData[2],
                'desc': adData[3],
                'image': adData[4], 
                'seller': adData[6].toString(),
              });
            }
          }
        } catch (e) { continue; }
      }
    } catch (e) { print("Market Error: $e"); }
    return carsForSale;
  }

  Future<List<dynamic>> getCarDetails(String vin) async {
    try {
      final contract = await _loadContract();
      return await _client.call(contract: contract, function: contract.function('getCar'), params: [vin]);
    } catch (e) { return []; }
  }

  Future<List<dynamic>> getAd(String vin) async {
    try {
      final contract = await _loadContract();
      return await _client.call(contract: contract, function: contract.function('getAd'), params: [vin]);
    } catch (e) { return []; }
  }
}

class SellerDashboard extends StatefulWidget {
  final String email; 

  const SellerDashboard({Key? key, required this.email}) : super(key: key);

  @override
  _SellerDashboardState createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard> {
  bool _isScanning = false;
  bool _isLoading = false;
  String? _scannedVIN;
  
  File? _selectedImage;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  
  List<dynamic>? _fullCarData;
  bool _hasActiveAd = false;

  List<Map<String, dynamic>> _marketList = [];
  bool _isMarketLoading = true;

  final _priceController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descController = TextEditingController();
  final imagecontroller = TextEditingController();
  final kilomeragecontroller = TextEditingController(); 
  final addressecontroller = TextEditingController(); 
  late BlockchainService _blockchainService;

  @override
  void initState() {
    super.initState();
    // Initialize service with the passed email
    _blockchainService = BlockchainService(widget.email); 
    _loadMarketData();
  }

  void _loadMarketData() async {
    List<Map<String, dynamic>> list = await _blockchainService.getAllCarsForSale();
    setState(() {
      _marketList = list;
      _isMarketLoading = false;
    });
  }

  // ✅ Image Upload (ImgBB)
  Future<String?> _uploadImageToHosting(Uint8List imageBytes) async {
    try {
      String base64Image = base64Encode(imageBytes);

      String apiKey = "YOUR_API_KEY_HERE"; 
      
      if (apiKey == "YOUR_API_KEY_HERE") {
         return "https://i.ibb.co/xKxySPgz/bmw-x5-hybride.jpg"; // Fallback image
      }

      Uri url = Uri.parse("https://api.imgbb.com/1/upload?key=$apiKey");

      final response = await http.post(url, body: {
        "image": base64Image,
      });

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse['data']['url'];
      } else {
        print("❌ Upload failed: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Error: $e");
      return null;
    }
  }

  // ✅ Pick Image
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() => _isLoading = true);
        Uint8List? imageBytes;

        if (kIsWeb) {
          imageBytes = await pickedFile.readAsBytes();
          setState(() { _webImage = imageBytes; _selectedImage = null; });
        } else {
          imageBytes = await File(pickedFile.path).readAsBytes();
          setState(() { _selectedImage = File(pickedFile.path); _webImage = null; });
        }

        if (imageBytes != null) {
          String? uploadedUrl = await _uploadImageToHosting(imageBytes);
          if (uploadedUrl != null) {
            imagecontroller.text = uploadedUrl;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Image uploaded successfully!"), backgroundColor: Colors.green));
          } else {
            imagecontroller.text = "https://i.ibb.co/xKxySPgz/bmw-x5-hybride.jpg"; 
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed, default image used"), backgroundColor: Colors.orange));
          }
        }
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isScanning) {
      return Scaffold(
        appBar: AppBar(title: Text("Scan QR"), leading: IconButton(icon: Icon(Icons.close), onPressed: () => setState(() => _isScanning = false))),
        body: MobileScanner(
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              _handleScannedCode(barcodes.first.rawValue);
            }
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Sell My Car"),
        backgroundColor: Colors.teal[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: () {
            setState(() => _isMarketLoading = true);
            _loadMarketData();
          })
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_scannedVIN == null)
              _buildHomeWithList()
            else
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildSalesForm(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeWithList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildScanCard(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Text("Vehicles for Sale", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal[900])),
        ),
        if (_isMarketLoading)
          Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
        else if (_marketList.isEmpty)
          Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No cars for sale.", style: TextStyle(color: Colors.grey))))
        else
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _marketList.length,
            itemBuilder: (ctx, i) {
              final car = _marketList[i];
              return CarListingCard(
                car: car,
                onEdit: () {
                  setState(() {
                    _scannedVIN = car['vin'];
                    _hasActiveAd = true;
                    _priceController.text = car['price'];
                    _phoneController.text = car['phone'];
                    _descController.text = car['desc'];
                    imagecontroller.text = car['image'];
                    kilomeragecontroller.text = car['mileage']; 
                    addressecontroller.text = car['seller'];
                    _handleScannedCode(car['vin']); 
                  });
                },
                onDelete: () => _confirmDelete(car['vin'], isSold: false),
                onSold: () => _confirmDelete(car['vin'], isSold: true),
              );
            },
          ),
      ],
    );
  }

  Widget _buildSalesForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_fullCarData != null)
          CarDetailsCard(carData: _fullCarData!, vin: _scannedVIN!),

        SizedBox(height: 25),

        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
          child: SwitchListTile(
            title: Text(_hasActiveAd ? "Ad Online" : "Ad Offline", style: TextStyle(fontWeight: FontWeight.bold, color: _hasActiveAd ? Colors.green : Colors.grey)),
            subtitle: Text(_hasActiveAd ? "The car is visible on the market" : "Activate to sell"),
            value: _hasActiveAd,
            activeColor: Colors.green,
            onChanged: (bool value) {
              if (_hasActiveAd && !value) {
                _markAsSold();
              } else if (!_hasActiveAd && value) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Fill in details and click 'PUBLISH'")));
              }
            },
          ),
        ),

        SizedBox(height: 15),
        Text("Ad Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
    
        TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Price (TND)", prefixIcon: Icon(Icons.monetization_on), border: OutlineInputBorder())),
        SizedBox(height: 10),
        TextField(controller: kilomeragecontroller, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Current Km", prefixIcon: Icon(Icons.speed), border: OutlineInputBorder())),
        SizedBox(height: 10),
        TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: "Phone", prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
        SizedBox(height: 10),
        
        // --- IMAGE SELECTOR ---
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey),
              image: _getDisplayImage(),
            ),
            child: (_selectedImage == null && _webImage == null && imagecontroller.text.isEmpty)
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo, size: 40, color: Colors.grey[600]),
                      Text("Tap to add a photo", style: TextStyle(color: Colors.grey[600])),
                    ],
                  )
                : null,
          ),
        ),
        
        SizedBox(height: 15), 
        TextField(controller: addressecontroller, maxLines: 3, decoration: InputDecoration(labelText: "Address", prefixIcon: Icon(Icons.note), border: OutlineInputBorder())),
        SizedBox(height: 10),
        TextField(controller: _descController, maxLines: 3, decoration: InputDecoration(labelText: "Description", prefixIcon: Icon(Icons.note), border: OutlineInputBorder())),

        SizedBox(height: 30),

        if (_isLoading)
          Center(child: CircularProgressIndicator())
        else
          Column(
            children: [
              SizedBox(width: double.infinity, child: ElevatedButton(
                child: Text(_hasActiveAd ? "UPDATE INFO" : "PUBLISH AD", style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[700], foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 15)),
                onPressed: _postAd,
              )),

              if (_hasActiveAd)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SizedBox(width: double.infinity, child: OutlinedButton(
                    child: Text("Delete Ad", style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red)),
                    onPressed: () => _deleteAd(isSold: false),
                  )),
                ),

              TextButton(child: Text("Cancel"), onPressed: () => setState(() { _scannedVIN = null; _fullCarData = null; }))
            ],
          )
      ],
    );
  }

  DecorationImage? _getDisplayImage() {
    if (_webImage != null) return DecorationImage(image: MemoryImage(_webImage!), fit: BoxFit.cover);
    if (_selectedImage != null) return DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover);
    if (imagecontroller.text.isNotEmpty && imagecontroller.text.startsWith('http')) {
      return DecorationImage(image: NetworkImage(imagecontroller.text), fit: BoxFit.cover);
    }
    return null;
  }

  void _confirmDelete(String vin, {required bool isSold}) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isSold ? "Confirm Sale" : "Delete Ad"),
        content: Text(isSold ? "Have you sold this vehicle? It will be removed from the list." : "Do you really want to delete this ad?"),
        actions: [
          TextButton(child: Text("Cancel"), onPressed: () => Navigator.pop(ctx, false)),
          TextButton(child: Text("Confirm", style: TextStyle(color: isSold ? Colors.green : Colors.red, fontWeight: FontWeight.bold)), onPressed: () => Navigator.pop(ctx, true)),
        ],
      )
    );
    if (confirm == true) _processDirectRemoval(vin, isSold);
  }

  void _processDirectRemoval(String vin, bool isSold) async {
    setState(() => _isLoading = true);
    try {
      await _blockchainService.removeAd(vin);
      _showSuccess(isSold ? "Congratulations! Vehicle sold." : "Ad deleted.");
      _loadMarketData();
    } catch (e) { _showError("Error: $e"); } 
    finally { setState(() => _isLoading = false); }
  }

  void _markAsSold() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Mark as Sold?"),
        content: Text("This will remove the ad from the public list."),
        actions: [
          TextButton(child: Text("Cancel"), onPressed: () => Navigator.pop(ctx, false)),
          TextButton(child: Text("YES, SOLD", style: TextStyle(fontWeight: FontWeight.bold)), onPressed: () => Navigator.pop(ctx, true)),
        ],
      )
    );
    if (confirm == true) _deleteAd(isSold: true);
    else setState(() {});
  }

  Future<void> _handleScannedCode(String? code) async {
    if (code == null) return;
    setState(() { _isScanning = false; _isLoading = true; });

    try {
      String vin = code.contains("VIN:") ? code.split("VIN:")[1].split("|")[0] : code;
      if (code.contains("/")) vin = code.split("/").last;
      vin = vin.trim();

      List<dynamic> carData = await _blockchainService.getCarDetails(vin);
      List<dynamic> adData = await _blockchainService.getAd(vin);

      if (carData.isNotEmpty && carData.length > 8) {
        setState(() {
          _scannedVIN = vin;
          _fullCarData = carData;

          if (adData.isNotEmpty && adData.length >= 6 && adData[5] == true) {
            _hasActiveAd = true;
            _priceController.text = adData[0].toString();
            kilomeragecontroller.text = adData[1].toString(); 
            _phoneController.text = adData[2];
            imagecontroller.text = adData[4]; 
            
            // Old address logic
            String fullDesc = adData[3];
            if (fullDesc.contains("| Loc:")) {
              var parts = fullDesc.split("| Loc:");
              _descController.text = parts[0].trim();
              addressecontroller.text = parts[1].trim(); 
            } else {
              _descController.text = fullDesc;
              addressecontroller.text = "";
            }
          } else {
            _hasActiveAd = false;
            _priceController.clear();
            kilomeragecontroller.text = carData[10].toString(); // Default mileage from car
            _phoneController.clear();
            _descController.clear();
            addressecontroller.clear();
            imagecontroller.clear();
            _webImage = null;
            _selectedImage = null;
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        _showError("Vehicle not found.");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Error: $e");
    }
  }

  void _postAd() async {
    if (_priceController.text.isEmpty) { _showError("Please enter a price."); return; }
    setState(() => _isLoading = true);
    
    // Combine address with description
    String finalDesc = _descController.text;
    if (addressecontroller.text.isNotEmpty) {
      finalDesc += " | Loc: " + addressecontroller.text;
    }

    try {
      await _blockchainService.postAd(
        _scannedVIN!, 
        _priceController.text,
        kilomeragecontroller.text, 
        _phoneController.text, 
        finalDesc,
        imagecontroller.text
      );
      _showSuccess("Ad published/updated!");
      _loadMarketData();
      setState(() { _hasActiveAd = true; _isLoading = false; _scannedVIN = null; });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Error: $e");
    }
  }

  void _deleteAd({bool isSold = false}) async {
    setState(() => _isLoading = true);
    try {
      await _blockchainService.removeAd(_scannedVIN!);
      _showSuccess(isSold ? "Congratulations on the sale!" : "Ad deleted");
      _loadMarketData();
      setState(() { _scannedVIN = null; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError("Error: $e");
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));

  Widget _buildScanCard() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.4), blurRadius: 10, offset: Offset(0, 5))]),
      child: Column(
        children: [
          Icon(Icons.qr_code_scanner, size: 60, color: Colors.white),
          SizedBox(height: 10),
          Text("Sell Your Car", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text("Scan VIN to start", style: TextStyle(color: Colors.white70)),
          SizedBox(height: 20),
          ElevatedButton.icon(
            icon: Icon(Icons.camera_alt, color: Colors.teal),
            label: Text("SCAN", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12)),
            onPressed: () => setState(() => _isScanning = true),
          )
        ],
      ),
    );
  }
}

// ✅ Corrected Details Card
class CarDetailsCard extends StatelessWidget {
  final List<dynamic> carData;
  final String vin;
  const CarDetailsCard({Key? key, required this.carData, required this.vin}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (carData.length < 8) return Card(child: Padding(padding: EdgeInsets.all(16), child: Text("Incomplete Data")));
    
    String brand = carData[0];
    String model = carData[1];
    String color = carData[2];
    String fuel = carData[3];
    String transmission = carData[4]; 
    String hp = carData[6].toString(); 
    String year = carData[7].toString(); 

    return Card(
      elevation: 5, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(15), width: double.infinity, color: Colors.teal[800],
            child: Column(
              children: [
                Text("$brand $model", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
                  child: Text("VIN: $vin", style: TextStyle(color: Colors.white, fontSize: 12, letterSpacing: 1)),
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _detailItem(Icons.palette, "Color", color),
                    _detailItem(Icons.flash_on, "Power", "$hp HP"), 
                    _detailItem(Icons.event_seat, "Seats", "5"),
                  ],
                ),
                Divider(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _detailItem(Icons.local_gas_station, "Fuel", fuel),
                    _detailItem(Icons.calendar_today, "Year", year), 
                    _detailItem(Icons.settings, "Gearbox", transmission), 
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _detailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.teal, size: 28),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}

class CarListingCard extends StatelessWidget {
  final Map<String, dynamic> car;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSold;

  const CarListingCard({Key? key, required this.car, required this.onEdit, required this.onDelete, required this.onSold}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String? imageUrl = car['image'];
    bool hasValidImage = imageUrl != null && imageUrl.isNotEmpty && imageUrl.startsWith('http');

    return Card(
      elevation: 4, margin: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Container(
            height: 140, width: double.infinity, padding: EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              image: hasValidImage ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover) : null,
            ),
            child: hasValidImage ? null : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.directions_car, size: 50, color: Colors.white54), Text("No Image", style: TextStyle(color: Colors.white70))]),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text("${car['brand']} ${car['model']}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                  Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(10)), child: Text("${car['price']} DT", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold))),
                ]),
                SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _iconText(Icons.speed, "${car['mileage']} km"),
                  _iconText(Icons.calendar_today, "${car['year']}"),
                  _iconText(Icons.local_gas_station, "${car['fuel']}"),
                ]),
                SizedBox(height: 10),
                Text("Note: ${car['desc']}", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey[700], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              TextButton.icon(icon: Icon(Icons.edit, size: 18, color: Colors.blue), label: Text("Edit", style: TextStyle(color: Colors.blue)), onPressed: onEdit),
              ElevatedButton.icon(icon: Icon(Icons.check, size: 18), label: Text("SOLD"), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), minimumSize: Size(0, 36)), onPressed: onSold),
              IconButton(icon: Icon(Icons.delete, size: 20, color: Colors.red), onPressed: onDelete, tooltip: "Delete"),
            ]),
          )
        ],
      ),
    );
  }
  Widget _iconText(IconData icon, String text) {
    return Row(children: [Icon(icon, size: 16, color: Colors.grey), SizedBox(width: 4), Text(text, style: TextStyle(fontSize: 13, color: Colors.black87))]);
  }
}