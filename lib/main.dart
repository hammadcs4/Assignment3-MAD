import 'package:flutter/material.dart';

void main() {
  runApp(SmartHomeApp());
}

class SmartHomeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Smart Home Dashboard",
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.light,
        cardColor: Colors.white,
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue,
          elevation: 2,
        ),
      ),
      home: DashboardScreen(),
    );
  }
}

// Device Model
class Device {
  String name;
  String type;
  String room;
  bool isOn;
  double value;

  Device({
    required this.name,
    required this.type,
    required this.room,
    this.isOn = false,
    this.value = 50,
  });
}

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Device> devices = [
    Device(name: "Living Room Light", type: "Light", room: "Living Room", isOn: false),
    Device(name: "Bedroom Fan", type: "Fan", room: "Bedroom", isOn: true),
    Device(name: "Main AC", type: "AC", room: "Hall", isOn: false),
    Device(name: "Front Camera", type: "Camera", room: "Gate", isOn: true),
  ];

  // Device Type Icons
  IconData getIcon(String type) {
    switch (type) {
      case "Light":
        return Icons.lightbulb_outline;
      case "Fan":
        return Icons.toys;
      case "AC":
        return Icons.ac_unit;
      case "Camera":
        return Icons.videocam;
      default:
        return Icons.device_unknown;
    }
  }

  // Add a new device
  void showAddDeviceDialog() {
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController roomCtrl = TextEditingController();
    String selectedType = "Light";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Device"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: "Device Name"),
              ),
              SizedBox(height: 10),
              DropdownButtonFormField(
                value: selectedType,
                items: ["Light", "Fan", "AC", "Camera"]
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (value) {
                  selectedType = value.toString();
                },
                decoration: InputDecoration(labelText: "Device Type"),
              ),
              SizedBox(height: 10),
              TextField(
                controller: roomCtrl,
                decoration: InputDecoration(labelText: "Room Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  devices.add(Device(
                    name: nameCtrl.text,
                    type: selectedType,
                    room: roomCtrl.text,
                  ));
                });
                Navigator.pop(context);
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount = MediaQuery.of(context).size.width > 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: Text("Smart Home Dashboard"),
        leading: Icon(Icons.menu),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(child: Icon(Icons.person)),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: GridView.builder(
          itemCount: devices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.9,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            Device device = devices[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeviceDetailsScreen(
                      device: device,
                      icon: getIcon(device.type),
                    ),
                  ),
                ).then((_) => setState(() {}));
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 150),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: device.isOn ? Colors.blue.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 5,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(getIcon(device.type), size: 40),
                    SizedBox(height: 10),
                    Text(device.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Switch(
                      value: device.isOn,
                      onChanged: (v) {
                        setState(() {
                          device.isOn = v;
                        });
                      },
                    ),
                    Text(device.isOn ? "Status: ON" : "Status: OFF"),
                  ],
                ),
              ),
            );
          },
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddDeviceDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}

// Device Details Screen
class DeviceDetailsScreen extends StatefulWidget {
  final Device device;
  final IconData icon;

  DeviceDetailsScreen({required this.device, required this.icon});

  @override
  _DeviceDetailsScreenState createState() => _DeviceDetailsScreenState();
}

class _DeviceDetailsScreenState extends State<DeviceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(widget.icon, size: 120),
            SizedBox(height: 20),
            Text(
              widget.device.isOn ? "Device is ON" : "Device is OFF",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            Slider(
              value: widget.device.value,
              min: 0,
              max: 100,
              onChanged: (value) {
                setState(() {
                  widget.device.value = value;
                });
              },
            ),
            Text("Value: ${widget.device.value.toStringAsFixed(0)}"),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Save & Back"),
            ),
          ],
        ),
      ),
    );
  }
}
