import 'package:ecom_demo/resources/add_text.dart';
import 'package:ecom_demo/resources/app_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import '../custom_bottom_bar.dart';
import '../resources/dimension.dart';

class ThankYouPage extends StatefulWidget {
  const ThankYouPage({super.key});

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Column(
        children: [
          addHeight(height * .2),
          Image.asset("assets/images/thankyou.png",
            color: AppTheme.buttonColor,
            height: height * .25,
            width: width,
          ),
          addHeight(15),
           Text("THANK YOU",style: Theme.of(context).textTheme.titleMedium,),
          addHeight(14),
           Text("Your response submitted successfully",style: Theme.of(context).textTheme.titleMedium,),
          addHeight(50),
          Container(
            padding: EdgeInsets.symmetric(vertical: 4,horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              // color: AppTheme.buttonColor
            ),
            child: ElevatedButton(
                onPressed: () {
                  Get.to(()=>MyNavigationBar());
                },
                style: ElevatedButton.styleFrom(
                  minimumSize:
                  Size(AddSize.screenWidth, AddSize.size50 * 1.1),
                  backgroundColor: AppTheme.buttonColor,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8), // <-- Radius
                  ),

                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("GO TO HOME",
                        style:  GoogleFonts.alegreyaSansSc(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: .5,
                            fontSize: 15)),
                  ],
                )),
          ),
        ],
      ),
    );
  }
}
