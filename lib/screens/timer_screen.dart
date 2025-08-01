import 'dart:async';
import 'package:ecom_demo/resources/add_text.dart';
import 'package:flutter/material.dart';

class OfferPage extends StatefulWidget {
  final int duration;
  const OfferPage({super.key, required this.duration});

  @override
  State<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<OfferPage> {
   int remainingTime = 0;
  late Timer timer;

  @override
  void initState() {
    super.initState();
    offerData(widget.duration);
  }

  offerData(int duration){
    setState(() {
      remainingTime = duration;
    });
    timer = Timer.periodic(const Duration(seconds: 1),(timer){
      setState(() {
        if (remainingTime > 0) {
          remainingTime--;
        } else {
          timer.cancel();
        }
      });
    },);
  }
   String formatTime(int seconds) {
     final hours = seconds ~/ 3600;
     final minutes = (seconds % 3600) ~/ 60;
     final remainingSeconds = seconds % 60;
     return '${hours.toString().padLeft(2, '0')}:'
         '${minutes.toString().padLeft(2, '0')}:'
         '${remainingSeconds.toString().padLeft(2, '0')}';
   }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: backAppBar2(title: "Offer Zone", context: context),
        body:  Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
                child:
                remainingTime != 0 ?
                Text("Sale will end ${formatTime(remainingTime)}"):
                const Text("Sale End "),
              ),
            )
          ],
        ),
    );
  }
}
