// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
//
// class WebViewExample extends StatelessWidget {
//   final String url;
//
//   WebViewExample({required this.url});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('WebView Example'),
//       ),
//       body: WebView(
//         initialUrl: url,
//         javascriptMode: JavascriptMode.unrestricted,
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class CustomFlutterErrorWidget extends StatelessWidget {
  const CustomFlutterErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    return Center(
      child: Column(
        children: [
          SizedBox(height: height*.3),
         const Icon(Icons.error_outline,color: Colors.red,size: 40,),
          const SizedBox(height: 20.0),
          const Text(
            "An error occurred. Please try again later",
            style: TextStyle(fontSize: 14.0),
          ),
        ],
      ),
    );
  }
}