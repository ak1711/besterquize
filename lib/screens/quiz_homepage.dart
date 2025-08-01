import 'dart:convert';
import 'package:ecom_demo/common_repository/api_repository.dart';
import 'package:ecom_demo/resources/add_text.dart';
import 'package:ecom_demo/resources/api_urls.dart';
import 'package:ecom_demo/resources/app_theme.dart';
import 'package:ecom_demo/screens/quiz_form_page.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../conttroller/alert_data_controller.dart';
import '../conttroller/alert_handle_controller.dart';
import '../models/quiz_category_model.dart';

class QuizHomePage extends StatefulWidget {
  const QuizHomePage({Key? key}) : super(key: key);

  @override
  State<QuizHomePage> createState() => _QuizHomePageState();
}

class _QuizHomePageState extends State<QuizHomePage> {
  final userDataController= Get.put(AlertHandleController());
  final emergencyDataController = Get.put(AlertDataController());

  getFcmToken() async {
    var fcmToken = await FirebaseMessaging.instance.getToken();
    print("FCM TOKEN IS $fcmToken");
  }
  QuizCategoryModel quizCategoryModel = QuizCategoryModel();
  Repositories repositories = Repositories();

  getQuizCategoryList(){
    repositories.getApi(url: ApiUrls.quizCategoryUrl).then((value) async{
      quizCategoryModel = QuizCategoryModel.fromJson(jsonDecode(value));
      setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    userDataController.getUserType();
    getQuizCategoryList();
    getFcmToken();

  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Scaffold(
      body:
      SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
            padding: const EdgeInsets.all(15.0),
            child:
            Column(
              children: [
                // addHeight(50),
                Padding(
                  padding: const EdgeInsets.only(left: 100.0,right: 100,top: 40,bottom: 20),
                  child: Image.asset("assets/images/bester.png",  ),
                ),
                addHeight(10),
                quizCategoryModel.success != null ? quizCategoryModel.success!.isNotEmpty?
                ListView.builder(
                  shrinkWrap: true,
                    itemCount: quizCategoryModel.success!.length,
                    itemBuilder: (BuildContext context, index){
                      final quizList = quizCategoryModel.success![index];


                  return  GestureDetector(
                    onTap: (){
                      Get.to(()=> DemoFormPage(catId: quizList.id.toString(), catName: quizList.catname.toString(), index: index ,));
                    },
                    child: Container(
                      margin:const EdgeInsets.symmetric(vertical: 3,),
                      padding: const EdgeInsets.symmetric(vertical: 3,horizontal: 3),
                      decoration:  BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: const DecorationImage(
                            image: AssetImage("assets/images/medicalbg.png",),
                            fit: BoxFit.fitWidth,
                          )
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset("assets/images/medical_icon.png",height: 72,width: 60,),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left:10),
                                child: Text(quizList.catname.toString(),
                                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w400)),
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_right, color: Colors.white,),
                          ],
                        ),
                      ),
                    ),
                  );
                }): const Center(
                    child: Text(
                      "No Report",
                      style: TextStyle(color: AppTheme.buttonColor,fontSize: 16, fontWeight: FontWeight.bold),
                    )):const Center(child: CircularProgressIndicator(color: AppTheme.buttonColor,))
              ],
            )

        ),
      ),
    );
  }

}
