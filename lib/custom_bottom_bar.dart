import 'dart:async';
import 'dart:developer';
import 'package:ecom_demo/push_notification/notifcation_service.dart';
import 'package:ecom_demo/resources/add_text.dart';
import 'package:ecom_demo/resources/app_theme.dart';
import 'package:ecom_demo/resources/dimension.dart';
import 'package:ecom_demo/screens/bester_homepage.dart';
import 'package:ecom_demo/screens/bester_profile_page.dart';
import 'package:ecom_demo/screens/emergency_alert_page.dart';
import 'package:ecom_demo/screens/quiz_homepage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'conttroller/alert_data_controller.dart';
import 'conttroller/alert_handle_controller.dart';
import 'conttroller/get_current_location.dart';
import 'conttroller/main_homecontroller.dart';

String forSound = "";
class MyNavigationBar extends StatefulWidget {
  MyNavigationBar ({key}) : super(key: key);

  @override
  _MyNavigationBarState createState() => _MyNavigationBarState();
}

class _MyNavigationBarState extends State<MyNavigationBar > with WidgetsBindingObserver{
  AppLifecycleState? appLifecycleState;
  final controller = Get.put(MainHomeController());
  final alertHandlerController = Get.put(AlertHandleController());
  final locationController = Get.put(LocationController());
  final emergencyDataController = Get.put(AlertDataController());
  late Timer timer = Timer(Duration.zero, () {});

  manageNotification() async {
    print("function call");
    NotificationService().createNotificationChannel();
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      NotificationService().showNotification(message );
      print("Foreground message received: ${message.notification?.body}");
      if (message.data.isNotEmpty) {
        emergencyDataController.getEmergencyData();
        log("Payload data: ${message.data}");
        log("Payload data: ${message.notification!.title.toString()}");
        log("Payload data: ${message.notification!.body.toString()}");
        showDialog(context: context, builder: (BuildContext context){
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50)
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
                    addHeight(10),
                    Text(message.notification!.title.toString().capitalizeFirst.toString(),
                        //textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16, color: Color(0xff303C5E),
                            fontWeight: FontWeight.bold)),
                    addHeight(5),
                    Text(message.notification!.body.toString().capitalizeFirst.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15, color: Colors.black54,
                            fontWeight: FontWeight.w600)),

                    addHeight(30),
                    //Obx((){
                  //    return
                  Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          // color: AppTheme.buttonColor
                        ),
                        child: ElevatedButton(
                            onPressed: () {
                              emergencyDataController.getEmergencyData();
                              Get.back();
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize:
                              Size(AddSize.screenWidth, AddSize.size50 * 1.1),
                              backgroundColor: AppTheme.buttonColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8), // <-- Radius
                              ),
                              // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("OK",
                                    style:  GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                        letterSpacing: .5,
                                        fontSize: 15)),
                              ],
                            )),
                      ),
                    //}),
                    addHeight(5),
                  ],
                ),
              ),
            ),
          );
        });
        // Handle payload data here
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("App opened by notification: ${message.notification?.title}");
      print("App opened by notification: ${message.notification?.body}");
      if (message.data.isNotEmpty) {
        final forNavigate = message.data['screen_name'];
        if (forNavigate == "alerts") {
          if (alertHandlerController.userType.value == "0") {
            if (controller.adminIndex.value != 0) {
              controller.adminIndex.value = 0;
            }
          } else if (alertHandlerController.userType.value == "1") {
            if (controller.currentIndex.value != 0) {
              controller.currentIndex.value = 0;
            }
          }
        }
      } else {
        print("Data is empty");
      }
    });
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message!.data.isNotEmpty) {
        forSound = message.data['sound'];
        final forNavigate = message.data['screen_name'];
        if(forNavigate == "alerts"){
          if (alertHandlerController.userType.value == "0") {
            if (controller.adminIndex.value != 0) {
              controller.adminIndex.value = 0;
            }
          } else if (alertHandlerController.userType.value == "1") {
            if (controller.currentIndex.value != 0) {
              controller.currentIndex.value = 0; //
            }
          }
        }else{
         // Get.to(()=>const EmergencyAlertPage());
        }
      }else{
        print("BODY IS EMPTY");
      }
    });
  }

  checkUserForTimer(){
    if(alertHandlerController.userType.value == "0" && controller.adminIndex.value == 0){
      timer = Timer.periodic(const Duration(seconds: 10), (timer) {
        emergencyDataController.getEmergencyData();
      });
      setState(() {});
    }else{
    }
  }

  @override
  void initState() {
    super.initState();
    checkUserForTimer();
    manageNotification();
    alertHandlerController.getUserType();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      appLifecycleState = state;
    });

    switch (state) {
      case AppLifecycleState.resumed:
        if(controller.adminIndex.value == 0) {
          setState(() {});
        }
        print("App is in the foreground");
        break;
      case AppLifecycleState.inactive:
        timer.cancel();
        print("App is inactive");

        break;
      case AppLifecycleState.paused:
        timer.cancel();
        print("App is in the background");
        break;
      case AppLifecycleState.detached:
      // App is detached, this is an unusual state and might require special handling
        print("App is detached");
        break;
      case AppLifecycleState.hidden:
      // TODO: Handle this case.
    }
  }

  @override
  Widget build(BuildContext context) {
    return
    Obx((){
      return SafeArea(
        minimum: EdgeInsets.zero,
        child: Scaffold(
            bottomNavigationBar: Obx(() {
              return
                BottomAppBar(
                    color: Colors.white,
                    shape: const CircularNotchedRectangle(),
                    clipBehavior: Clip.hardEdge,
                    elevation: 0,
                    child: Theme(
                        data: ThemeData(
                            splashColor: Colors.transparent,
                            bottomNavigationBarTheme:
                            const BottomNavigationBarThemeData(backgroundColor: Colors.white, elevation: 1)),
                        child:
                        alertHandlerController.userType.value == "1" ?
                        BottomNavigationBar(
                          unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
                          selectedLabelStyle:
                          const TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: Colors.black),
                          items: [
                            BottomNavigationBarItem(
                              icon: GestureDetector(
                                onTap: () {
                                  controller.onItemTap(0);
                                  log(controller.currentIndex.value.toString());
                                },
                                child:   Image.asset("assets/images/home.png",
                                  height: 30,width: 30,
                                  color: controller.currentIndex.value == 0 ?
                                  const Color(0xff296A9C) :Colors.grey  ,),
                              ),
                              label: 'HOME',
                            ),
                            // BottomNavigationBarItem(
                            //   icon: InkWell(
                            //     onTap: () async {
                            //       controller.onItemTap(1);
                            //       log(controller.currentIndex.value.toString());
                            //     },
                            //     child:
                            //     Image.asset("assets/images/warning.png",
                            //       height: 30,width: 30,
                            //       color: controller.currentIndex.value == 1 ?
                            //       const Color(0xffDB3022) :Colors.grey  ,),
                            //   ),
                            //   label: 'ALERTS',
                            // ),
                            BottomNavigationBarItem(
                              icon: InkWell(
                                onTap: () async {
                                  controller.onItemTap(1);
                                  log(controller.currentIndex.value.toString());

                                },
                                child:  Image.asset("assets/images/user.png",
                                  height: 30,width: 30,
                                  color: controller.currentIndex.value == 1 ?
                                  const Color(0xff296A9C) :Colors.grey,),
                              ),
                              label: 'PROFILE',
                            ),
                          ],
                          type: BottomNavigationBarType.fixed,
                          currentIndex: controller.currentIndex.value,
                          selectedItemColor: Color(0xff296A9C),
                          iconSize: 30,
                          onTap: controller.onItemTap,
                          elevation: 10,

                        ):
                        BottomNavigationBar(
                          unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w400),
                          selectedLabelStyle:
                          const TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: Colors.black),
                          items: [
                            BottomNavigationBarItem(
                              icon: InkWell(
                                onTap: () async {
                                  controller.onItemTap1(0);
                                  log(controller.adminIndex.value.toString());
                                  checkUserForTimer();
                                  setState(() {});

                                  //print("VALLLUUU"+controller.onItemTap(1));
                                },
                                child:
                                Image.asset("assets/images/warning.png",
                                  height: 30,width: 30,
                                  color: controller.adminIndex.value == 0 ?
                                  const Color(0xffDB3022) :Colors.grey  ,),
                              ),
                              label: 'ALERTS',
                            ),
                            BottomNavigationBarItem(
                              icon: InkWell(
                                onTap: () async {
                                  controller.onItemTap1(1);
                                  log(controller.adminIndex.value.toString());
                                  log("Timer closed now");
                                  timer.cancel();
                                  setState(() {});
                                  //print("VALLLUUU"+controller.onItemTap(1));
                                },
                                child:  Image.asset("assets/images/user.png",
                                  height: 30,width: 30,
                                  color: controller.adminIndex.value == 1 ?
                                  const Color(0xffDB3022) :Colors.grey  ,),
                              ),
                              label: 'PROFILE',
                            ),
                          ],
                          type: BottomNavigationBarType.fixed,
                          currentIndex: controller.adminIndex.value,
                          selectedItemColor: Color(0xffDB3022),
                          iconSize: 30,
                          onTap: controller.onItemTap1,
                          elevation: 10,


                        )
                    ));
            }),
            body:
            alertHandlerController.userType.value == "1" ?
            Center(
              child: Obx(() {
                return IndexedStack(
                  index: controller.currentIndex.value,
                  children: const [
                    QuizHomePage(),
                    // BesterHomePage(),
                    // EmergencyAlertPage(),
                    BesterProfilePage(),

                  ],
                );
              }),
            ):Center(
              child: Obx(() {
                return IndexedStack(
                  index: controller.adminIndex.value,
                  children: const [
                    EmergencyAlertPage(),
                    BesterProfilePage(),

                  ],
                );
              }),
            )
        ),
      );
    });

  }
}
