import 'dart:developer';

import 'package:ecom_demo/login_flow/bester_login_page.dart';
import 'package:ecom_demo/resources/app_theme.dart';
import 'package:ecom_demo/screens/webview_delete_url.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../conttroller/alert_handle_controller.dart';
import '../repository/login_api.dart';
import '../repository/otp_verify_repo.dart';
import '../resources/add_text.dart';
import '../common_repository/api_repository.dart';
import 'bester_aboutUs_page.dart';
import 'bester_contact_us_page.dart';
import 'bester_service_page.dart';

class BesterProfilePage extends StatefulWidget {
  const BesterProfilePage({Key? key}) : super(key: key);

  @override
  State<BesterProfilePage> createState() => _BesterProfilePageState();
}

class _BesterProfilePageState extends State<BesterProfilePage> {
  final userDataController = Get.put(AlertHandleController());
  Repositories repositories = Repositories();
  @override
  void initState() {
    super.initState();
    userDataController.getUserType();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    return  Scaffold(
      body:
          Obx((){
            return  Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 30,vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      addHeight(height* .1),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Image.asset("assets/images/bester.png", height: 100,),
                      ),
                      addHeight(8),
                      Text(
                          userDataController.userName.value.toString(),
                          //textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, color: AppTheme.buttonColor, fontWeight: FontWeight.w500)),
                      addHeight(15),
                      userInfo(),
                      addHeight(7),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.mail),
                          addWidth(7),
                          Flexible(
                            child: Text(
                                userDataController.email.value.toString(),

                                //textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, color:  Color(0xff191723), fontWeight: FontWeight.w400)),
                          ),
                        ],
                      ),
                      addHeight(6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.business),
                          addWidth(6),
                          Text(
                              userDataController.companyName.value.toString(),
                              //textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, color:  Color(0xff191723), fontWeight: FontWeight.w400)),
                        ],
                      ),
                      addHeight(20),
                      const Divider(
                        height: 2,
                        thickness: 1,
                      ),

                    ],
                  ),
                  addHeight(30),
                  GestureDetector(
                    onTap: (){
                      Get.to(()=>const BesterContactUsPage());
                    },
                    child: Row(
                      //mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.help_outline_outlined,
                          color: AppTheme.buttonColor,),
                        addWidth(20),
                        const Text("HELP & SUPPORT",
                            //textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color:
                            Colors.black87, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                  addHeight(30),
                  GestureDetector(
                    onTap: (){
                      Get.to(()=>const ServicePage());
                    },
                    child: Row(
                      //mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset("assets/images/briefcase.png",height: 23,width: 23, color: AppTheme.buttonColor,),
                        addWidth(20),
                        const Text("SERVICES",
                            //textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color:
                            Colors.black87, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                  addHeight(30),
                  GestureDetector(
                    onTap: (){
                      Get.to(()=>const AboutUsPage());
                      // Get.to(()=> WebViewExample(url: 'https://www.youtube.com/',));
                    },
                    child: Row(
                      //mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.account_circle_outlined,color: AppTheme.buttonColor,),
                        addWidth(20),
                        const Text("ABOUT",
                            //textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15,

                                // color:  Color(0xff6F7183),
                                color:  Colors.black87,
                                fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                  addHeight(30),
                  GestureDetector(
                    onTap: (){
                      showDialog(context: context, builder: (BuildContext context){
                        return Dialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10)
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  addHeight(10),
                                  Padding(
                                    padding: const EdgeInsets.all(30.0),
                                    child: Image.asset("assets/images/bester.png",),
                                  ),
                                  addHeight(5),
                                  const Text(
                                       "Do you want to delete your account?",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 16, color: Color(0xff303C5E),
                                          fontWeight: FontWeight.bold)),
                                  addHeight(5),
                                  const Text(
                                    "Account removal is irreversible. Once the removal process is completed, it cannot be undone. You will need to create a new account if you wish to use our app again in the future.",
                                      // "Do you want to delete your account?",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 15, color: Color(0xff303C5E),
                                          fontWeight: FontWeight.w400)),

                                  addHeight(20),
                                  //Obx((){
                                  //    return
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(50),
                                          // color: AppTheme.buttonColor
                                        ),
                                        child: ElevatedButton(
                                            onPressed: () async {
                                              SharedPreferences pref =await SharedPreferences.getInstance();
                                              deleteRepo(
                                                  deleteAccount: '1',
                                                  context: context).then((value){
                                                    if(value.success != null){
                                                      pref.clear();
                                                      Get.to(()=>const BesterLoginPage());
                                                    }else{
                                                      log(value.error.toString());
                                                    }
                                              });

                                            },
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: Size(55, 40),
                                              backgroundColor: AppTheme.buttonColor,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8), // <-- Radius
                                              ),
                                              // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: Text("YES",
                                                style:  GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.white,
                                                    letterSpacing: .5,
                                                    fontSize: 15))),
                                      ),
                                      addWidth(20),
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          // color: AppTheme.buttonColor
                                        ),
                                        child: ElevatedButton(
                                            onPressed: () {
                                              Get.back();
                                            },
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: Size(60, 40),
                                              backgroundColor: AppTheme.buttonColor,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8), // <-- Radius
                                              ),
                                              // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            child: Text("NO",
                                                style:  GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.white,
                                                    letterSpacing: .5,
                                                    fontSize: 15))),
                                      ),
                                    ],
                                  ),
                                  //}),
                                  addHeight(5),
                                ],
                              ),
                            ),
                          ),
                        );
                      });
                    },
                    child: Row(
                      //mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.delete_forever_sharp,color: AppTheme.buttonColor,),
                        addWidth(20),
                        const Text("REMOVE ACCOUNT",
                            //textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15,

                                // color:  Color(0xff6F7183),
                                color:  Colors.black87,
                                fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                  addHeight(30),
                  GestureDetector(
                    onTap: () async {
                      var fcmToekn =
                      await FirebaseMessaging.instance.getToken();
                      updateTokenRepo(
                        oldFcm: fcmToekn!, fcmToken: '',);
                      repositories.logOutUser();
                    },
                    child: Row(
                      //mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset("assets/images/logout.png",height: 23,width: 23, color: AppTheme.buttonColor,),
                        addWidth(20),
                        const Text("LOGOUT",
                            //textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15,
                                color:  Colors.black87, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),

                ],
              ),
            );
          }),

    );
  }

  Row userInfo() {
    return
      Row(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               Image.asset("assets/images/ring.png",height: 15,width: 15,),
               addWidth(8),
               Text(
                   userDataController.mobile.value.toString(),
                   //textAlign: TextAlign.center,
                   style: const TextStyle(fontSize: 16, color:  Color(0xff191723), fontWeight: FontWeight.w400)),
             ],
           );
  }
}
