import 'package:permission_handler/permission_handler.dart';

// Function to request storage permissions
Future<void> requestStoragePermission() async {
  var status = await Permission.storage.status;

  if (!status.isGranted) {
    // Request permission
    status = await Permission.storage.request();

    // If the user denied the permission, you can handle it accordingly
    if (status.isDenied) {
      // Optionally show a dialog explaining why the permission is needed
      print("Storage permission is denied. Please allow it in settings.");
    } else if (status.isPermanentlyDenied) {
      // The user opted to never again see the permission request dialog.
      // You can send them to the app settings.
      openAppSettings();
    }
  }
}

Future<void> requestPermissions() async {
  var status = await Permission.camera.status;
  if (!status.isGranted) {
    await Permission.camera.request();
  }

  status = await Permission.storage.status;
  if (!status.isGranted) {
    await Permission.storage.request();
  }
}
