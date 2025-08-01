import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/otpverify_model.dart';
import '../resources/api_urls.dart';
import '../screens/thank_you_page.dart';

// Future<void> sendQuizResultData1({
//   required dynamic answerList,
//   required int quizID,
//   required String fieldName1,
//   required RxMap<dynamic, List<File>> selectedImg,
//   required BuildContext context,
// }) async {
//   var map = <String, String>{};
//   map['quesAnswer'] = answerList;
//   map['quizcat_id'] = quizID.toString();
//   log("Sending fields: $map");
//
//   SharedPreferences pref = await SharedPreferences.getInstance();
//   OtpVerifyModel? user = OtpVerifyModel.fromJson(jsonDecode(pref.getString("user_info")!));
//
//   final headers = {
//     HttpHeaders.contentTypeHeader: 'application/json',
//     HttpHeaders.acceptHeader: 'application/json',
//     HttpHeaders.authorizationHeader: "Bearer ${user.success!.token.toString()}"
//   };
//
//   log('REQUEST ::${jsonEncode(map)}');
//
//   http.Response response = await http.post(
//     Uri.parse(ApiUrls.quizResultUrl),
//     body: jsonEncode(map),
//     headers: headers,
//   );
//
//   log("RESPONSE.... ${response.body}");
//
//   if (response.statusCode == 200) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('DATA STORED',style: TextStyle(color: Colors.white),)),
//     );
//
//   } else if (response.statusCode == 400) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Error: ${response.body}')),
//     );
//   } else {
//     throw Exception('Failed to send data: ${response.body}');
//   }
// }



Future<void> sendQuizResultData({
  required dynamic answerList,
  required int quizID,
  required String fieldName1,
  required RxMap<dynamic, List<File>> selectedImg,
  required BuildContext context,
}) async {
  var map = <String, String>{};
  map['quesAnswer'] = answerList;
  map['quizcat_id'] = quizID.toString();
  log("Sending fields: $map");

  try {
    var request = http.MultipartRequest('POST', Uri.parse(ApiUrls.quizResultUrl));
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? userInfo = pref.getString("user_info");

    if (userInfo == null) {
      log("User info not found");
      return;
    }

    OtpVerifyModel? user = OtpVerifyModel.fromJson(jsonDecode(userInfo));
    String? token = user.success?.token;

    if (token == null) {
      log("User token is missing");
      return;
    }

    final headers = {
      HttpHeaders.acceptHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer $token',
    };
    log("Headers: $headers");
    request.headers.addAll(headers);
    // request.fields['data'] = jsonEncode(map);

    request.fields.addAll(map); // Add fields to the request
    log("Fields added to request: ${request.fields}"); // Log fields

    log("IMG ${selectedImg.toString()}");
    for (var entry in selectedImg.entries) {
      String key = entry.key.toString();
      request.fields['image_id'] = key;// Use the key for the image field name
      List<File> fileList = entry.value;
      log('Image KEY: $key');
      log('Image VALUE: $fileList');
      for (File image in fileList) {
        if (image.path.isNotEmpty) {
          log('Image path: ${image.path}');
          request.files.add(await multipartFile('$fieldName1[$key]', image,));
        }
      }
    }
    log("Sending request to: ${ApiUrls.quizResultUrl}");
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    log("Response status code: ${response.statusCode}"); // Log the status code
    log("Response body: $responseBody"); // Log the response body

    if (response.statusCode == 200) {
      Get.offAll(() => const ThankYouPage());
      log("Images sent successfully.");
    } else {
      log("Error: $responseBody");
    }
  } catch (e) {
    log("Exception caught: ${e.toString()}");
  }
}



Future<http.MultipartFile> multipartFile(String? fieldName, File file1,) async {
  return http.MultipartFile(
    fieldName ?? 'file',
    http.ByteStream(Stream.castFrom(file1.openRead())),
    await file1.length(),
    filename: file1.path.split('/').last,
  );
}
