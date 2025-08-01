import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:ecom_demo/common_repository/api_repository.dart';
import 'package:ecom_demo/resources/add_text.dart';
import 'package:ecom_demo/resources/image_picker_type.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';
import 'package:toggle_switch/toggle_switch.dart';
import '../models/quiz_question_model.dart';
import '../repository/quiz_result_repo.dart';
import '../resources/api_urls.dart';
import '../resources/app_theme.dart';
import '../resources/dimension.dart';

class DemoFormPage extends StatefulWidget {
  final String catId;
  final String catName;
  final int index;
  const DemoFormPage(
      {super.key,
      required this.catId,
      required this.catName,
      required this.index});

  @override
  State<DemoFormPage> createState() => _DemoFormPageState();
}

class _DemoFormPageState extends State<DemoFormPage> {
  final commentController = TextEditingController();
  List<Map<String, dynamic>> questionData = [];
  List<Map<String, dynamic>> selectedAnswers = [];
  Map<String, int?> selectedTypes = {};
  Map<String, String> selectedAnswersList = {};
  Map<String, TextEditingController> commentControllers = {};
  Map<String, TextEditingController> textControllers = {};
  Map<String, TextEditingController> numberControllers = {};
  Map<String, TextEditingController> dateController = {};
  final Map<String, SignatureController> signController = {};


  SignatureController getSignatureController(String questionId) {
    return signController.putIfAbsent(
      questionId,
      () => SignatureController(penStrokeWidth: 2, penColor: Colors.black),
    );
  }

  RxMap<dynamic, List<File>> questionImages = <dynamic, List<File>>{}.obs;
  List<File> signatureImageList = [];

  bool isLoading = false;
  int? selectedIndex;
  var savedSign;
  RxList<File> image = RxList<File>();

  Repositories repositories = Repositories();
  QuizQuestionModel quizQuestionModel = QuizQuestionModel();

  getQuizQuestion() {
    repositories
        .getApi(url: "${ApiUrls.quizQuestionUrl}/${widget.catId}")
        .then((value) async {
      quizQuestionModel = QuizQuestionModel.fromJson(jsonDecode(value));
      setState(() {});
    });
  }


  Future<void> _selectDate(BuildContext context, String qId) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1800),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppTheme.primaryColor, // Header background color
            hintColor: Colors.blueAccent, // Selected date highlight color
            colorScheme: const ColorScheme.highContrastLight(
              primary: AppTheme.buttonColor, // Header text and selected date color
              onPrimary: Colors.white, // Text color on header
              onSurface: Colors.black, // Default text color
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: ThemeData.light().copyWith(
              primaryColor: AppTheme.primaryColor, // Header background color
              hintColor: Colors.blueAccent, // Selected time highlight color
              timePickerTheme: TimePickerThemeData(
                dialBackgroundColor: AppTheme.buttonColor,
                dialTextColor: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        final DateTime selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        final String formattedTime =
            "${pickedTime.hourOfPeriod}:${pickedTime.minute.toString().padLeft(2, '0')} ${pickedTime.period == DayPeriod.am ? 'AM' : 'PM'}";

        setState(() {
          dateController[qId]?.text =
          "${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} $formattedTime";
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    log(widget.catId);
    getQuizQuestion();
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.black,
              ),
            ),
            Text(
              widget.catName,
              style: TextStyle(color: Colors.black, fontSize: 13),
            ),
            // Text(widget.catName,style: const TextStyle(color: Colors.black),)
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: quizQuestionModel.success != null
            ? quizQuestionModel.success!.isNotEmpty
                ? SingleChildScrollView(
                    child: Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ListView.builder(
                                scrollDirection: Axis.vertical,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: quizQuestionModel.success!.length,
                                itemBuilder: (BuildContext context, index) {
                                  final quizQuestion =
                                      quizQuestionModel.success![index];

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        quizQuestion.qcatTitle!.toUpperCase(),
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xff296A9C)),
                                      ),
                                      // Text("Type of Quiz: ${quizQuestion.toq}"),

                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount:
                                            quizQuestion.question?.length ?? 0,
                                        itemBuilder: (context, questionIndex) {
                                          final questionList = quizQuestion
                                              .question![questionIndex];
                                          String questionIDs =
                                              questionList.id.toString();
                                          selectedAnswersList.putIfAbsent(
                                              questionIDs, () => "Yes");
                                          if (!commentControllers.containsKey(
                                              questionList.id.toString())) {
                                            commentControllers[questionList.id
                                                    .toString()] =
                                                TextEditingController();
                                          }
                                          if (!textControllers.containsKey(
                                              questionList.id.toString())) {
                                            textControllers[questionList.id
                                                    .toString()] =
                                                TextEditingController();
                                          }
                                          if (!numberControllers.containsKey(
                                              questionList.id.toString())) {
                                            numberControllers[questionList.id
                                                    .toString()] =
                                                TextEditingController();
                                          }
                                          if (!dateController.containsKey(
                                              questionList.id.toString())) {
                                            dateController[questionList.id
                                                    .toString()] =
                                                TextEditingController();
                                          }

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8.0),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                              decoration: BoxDecoration(
                                                  color: Colors.grey.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: Colors
                                                          .grey.shade200)),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          "${questionList.question}",
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ),
                                                      if (questionList.toq ==
                                                          "Yes/No")
                                                        buildToggleSwitch(
                                                            questionList.id
                                                                .toString(),
                                                            questionIndex),
                                                    ],
                                                  ),
                                                  addHeight(6),
                                                  if (questionList.toq ==
                                                      "Number")
                                                    TextFormField(
                                                      controller:
                                                          numberControllers[
                                                              questionList.id
                                                                  .toString()],
                                                      keyboardType:
                                                          TextInputType.number,
                                                      decoration:
                                                          InputDecoration(
                                                        hintText: "Number...",
                                                        focusColor: AppTheme
                                                            .primaryColor,
                                                        hintStyle: TextStyle(
                                                            color: AppTheme
                                                                .userText,
                                                            fontSize:
                                                                AddSize.font16),
                                                        filled: true,
                                                        fillColor: const Color(
                                                                0xffF6F6F6)
                                                            .withOpacity(.10),
                                                        // fillColor:  Color(0xffF6F6F6),
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 18,
                                                                vertical: 15),
                                                        // .copyWith(top: maxLines! > 4 ? AddSize.size18 : 0),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade300,
                                                                  width: 1),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            8))),
                                                        border: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300,
                                                                width: 3.0),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8)),
                                                      ),
                                                    ),
                                                  if (questionList.toq ==
                                                      "Date")
                                                    TextFormField(
                                                      controller:
                                                          dateController[
                                                              questionList.id
                                                                  .toString()],
                                                      readOnly: true,
                                                      keyboardType:
                                                          TextInputType.none,
                                                      decoration:
                                                          InputDecoration(
                                                        hintText:
                                                            "Pick date...",
                                                        focusColor: AppTheme
                                                            .primaryColor,
                                                        hintStyle: TextStyle(
                                                            color: AppTheme
                                                                .userText,
                                                            fontSize:
                                                                AddSize.font16),
                                                        filled: true,
                                                        fillColor: const Color(
                                                                0xffF6F6F6)
                                                            .withOpacity(.10),
                                                        // fillColor:  Color(0xffF6F6F6),
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 18,
                                                                vertical: 15),
                                                        // .copyWith(top: maxLines! > 4 ? AddSize.size18 : 0),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade300,
                                                                  width: 1),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            8))),
                                                        border: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300,
                                                                width: 3.0),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8)),
                                                      ),
                                                      onTap: () => _selectDate(
                                                        context,
                                                        questionList.id
                                                            .toString(),
                                                      ),
                                                    ),
                                                  addHeight(6),
                                                  if (questionList.toq ==
                                                      "Text")
                                                    TextFormField(
                                                      controller:
                                                          textControllers[
                                                              questionList.id
                                                                  .toString()],
                                                      keyboardType:
                                                          TextInputType
                                                              .multiline,
                                                      decoration:
                                                          InputDecoration(
                                                        hintText: "Text...",
                                                        focusColor: AppTheme
                                                            .primaryColor,
                                                        hintStyle: TextStyle(
                                                            color: AppTheme
                                                                .userText,
                                                            fontSize:
                                                                AddSize.font16),
                                                        filled: true,
                                                        fillColor: Color(
                                                                0xffF6F6F6)
                                                            .withOpacity(.10),
                                                        // fillColor:  Color(0xffF6F6F6),
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 18,
                                                                vertical: 15),
                                                        // .copyWith(top: maxLines! > 4 ? AddSize.size18 : 0),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade300,
                                                                  width: 1),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300),
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            8))),
                                                        border: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300,
                                                                width: 3.0),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8)),
                                                      ),
                                                    ),
                                                  if ((questionList.toq ==
                                                              "Yes/No" &&
                                                          selectedTypes[questionList
                                                                  .id
                                                                  .toString()] ==
                                                              1 &&
                                                          questionList
                                                                  .comment ==
                                                              1) ||
                                                      (questionList.toq !=
                                                              "Yes/No" &&
                                                          questionList
                                                                  .comment ==
                                                              1))
                                                    TextFormField(
                                                      controller:
                                                          commentControllers[
                                                              questionList.id
                                                                  .toString()],
                                                      minLines: 3,
                                                      maxLines: null,
                                                      keyboardType:
                                                          TextInputType
                                                              .multiline,
                                                      decoration:
                                                          InputDecoration(
                                                        hintText: "Comments...",
                                                        focusColor: AppTheme
                                                            .primaryColor,
                                                        hintStyle: TextStyle(
                                                            color: AppTheme
                                                                .userText,
                                                            fontSize:
                                                                AddSize.font16),
                                                        filled: true,
                                                        fillColor: Color(
                                                                0xffF6F6F6)
                                                            .withOpacity(.10),
                                                        // fillColor:  Color(0xffF6F6F6),
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 18,
                                                                vertical: 15),
                                                        // .copyWith(top: maxLines! > 4 ? AddSize.size18 : 0),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                      .grey
                                                                      .shade300,
                                                                  width: 1),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            8))),
                                                        border: OutlineInputBorder(
                                                            borderSide: BorderSide(
                                                                color: Colors
                                                                    .grey
                                                                    .shade300,
                                                                width: 3.0),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8)),
                                                      ),
                                                    ),
                                                  addHeight(10),
                                                  if ((questionList.toq ==
                                                              "Yes/No" &&
                                                          selectedTypes[questionList
                                                                  .id
                                                                  .toString()] ==
                                                              1 &&
                                                          questionList
                                                                  .imageUpload ==
                                                              1) ||
                                                      (questionList.toq !=
                                                              "Yes/No" &&
                                                          questionList
                                                                  .imageUpload ==
                                                              1))
                                                    Obx(() {
                                                      final images = questionImages[
                                                              questionList.id
                                                                  .toString()] ??
                                                          <File>[].obs;

                                                      return Stack(
                                                        children: [
                                                          Container(
                                                            padding: EdgeInsets.symmetric(
                                                                horizontal: AddSize
                                                                    .padding16,
                                                                vertical: AddSize
                                                                    .padding16),
                                                            width: AddSize
                                                                .screenWidth,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: const Color(
                                                                  0xFFF2F2F2),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                            ),
                                                            child: images
                                                                    .isNotEmpty
                                                                ? SizedBox(
                                                                    width: double
                                                                        .maxFinite,
                                                                    height: AddSize
                                                                        .size100,
                                                                    child: ListView
                                                                        .builder(
                                                                      scrollDirection:
                                                                          Axis.horizontal, // Horizontal scroll for images
                                                                      itemCount:
                                                                          images
                                                                              .length,
                                                                      itemBuilder:
                                                                          (context,
                                                                              index) {
                                                                        log(images[index]
                                                                            .toString());
                                                                        return Stack(
                                                                          children: [
                                                                            Padding(
                                                                              padding: const EdgeInsets.all(8.0),
                                                                              child: Image.file(images[index]),
                                                                            ),
                                                                            Positioned(
                                                                                child: GestureDetector(
                                                                                    onTap: () {
                                                                                      if (questionImages[questionIDs] != null && questionImages[questionIDs]!.isNotEmpty && index < questionImages[questionIDs]!.length) {
                                                                                        questionImages[questionIDs]?.removeAt(index);
                                                                                        if (questionImages[questionIDs]?.isEmpty ?? false) {
                                                                                          questionImages.remove(questionIDs);
                                                                                        }
                                                                                        questionImages.refresh();
                                                                                      }
                                                                                    },
                                                                                    child: const Icon(
                                                                                      Icons.clear,
                                                                                      color: Colors.red,
                                                                                    )))
                                                                          ],
                                                                        );
                                                                      },
                                                                    ),
                                                                  )
                                                                : GestureDetector(
                                                                    onTap: () {
                                                                      showFilters(
                                                                          qID: questionList
                                                                              .id
                                                                              .toString());
                                                                    },
                                                                    child:
                                                                        Column(
                                                                      children: [
                                                                        Center(
                                                                          child: Icon(
                                                                              Icons.file_upload_outlined,
                                                                              size: AddSize.size30),
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                                AddSize.size10),
                                                                        Text(
                                                                          "Upload",
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .titleSmall,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                          ),
                                                          Positioned(
                                                            right: 0,
                                                            child: InkWell(
                                                              onTap: () {
                                                                showFilters(
                                                                    qID: questionList
                                                                        .id
                                                                        .toString());
                                                              },
                                                              child: const Icon(
                                                                  Icons.edit),
                                                            ),
                                                          )
                                                        ],
                                                      );
                                                    }),
                                                  addHeight(10),
                                                  if(questionList.toq == "Signature" && questionList.signature == 1 )
                                                  Stack(
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Signature(
                                                            controller:
                                                                getSignatureController(
                                                                    questionIDs),
                                                            backgroundColor:
                                                                Colors
                                                                    .grey[200]!,
                                                            height: 100,
                                                            width: width,
                                                          ),
                                                        ],
                                                      ),
                                                      Positioned(
                                                        right: 0,
                                                        child: Row(
                                                          children: [
                                                            TextButton(
                                                                onPressed:
                                                                    () async {
                                                                  getSignatureController(
                                                                          questionIDs)
                                                                      .clear();
                                                                  // final signatureBytes = await getSignatureController(questionIDs).toPngBytes();
                                                                  //
                                                                  // if (signatureBytes != null) {
                                                                  //   final base64Signatures = base64Encode(signatureBytes);
                                                                  //   print("Base64 Signature: $base64Signatures");
                                                                  //   saveAndViewSignature(base64Signatures);
                                                                  // }

                                                                },
                                                                child:
                                                                    const Text(
                                                                  "Clear",
                                                                  style: TextStyle(
                                                                      color: AppTheme
                                                                          .buttonColor),
                                                                )),
                                                          ],
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                }),
                            addHeight(10),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                // color: AppTheme.buttonColor
                              ),
                              child: ElevatedButton(
                                  onPressed: () async {
                                    // printAllValues();
                                    // Get.to(()=>OfferPage(duration: 5000));
                                    log(selectedTypes.toString());
                                    setState(() {
                                      isLoading = true;
                                    });
                                    await submitData(quizQuestionModel);
                                    setState(() {
                                      isLoading = false;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: Size(AddSize.screenWidth,
                                        AddSize.size50 * 1.1),
                                    backgroundColor: const Color(0xff296A9C),
                                    elevation: 1,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          8), // <-- Radius
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      isLoading == false
                                          ? Text("SUBMIT REPORT",
                                              style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                  letterSpacing: .5,
                                                  fontSize: 15))
                                          : const CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                    ],
                                  )),
                            ),
                            addHeight(10),
                          ],

                        ),
                      ),
                    ),
                  )
                : const Center(
                    child: Text(
                    "No Report",
                    style: TextStyle(
                        color: AppTheme.buttonColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ))
            : const Center(
                child: CircularProgressIndicator(
                color: AppTheme.buttonColor,
              )),
      ),
    );
  }

  submitData(QuizQuestionModel quizQuestionModel) async {
    List<Map<String, dynamic>> questionData = [];

    final quizCatLen = quizQuestionModel.success!.length;
    for (int i = 0; i < quizCatLen; i++) {
      final quizQuestion = quizQuestionModel.success![i];
      if (quizQuestion.question != null) {
        for (var question in quizQuestion.question!) {
          String questionID = question.id.toString();
          String? answerType = question.toq;
          String? questionText = question.question;
          String answerValue = "";
          String commentVal = "";
          String signatureVal = "";
          if(answerType == "Signature"){
            final signatureBytes = await getSignatureController(questionID).toPngBytes();
            if (signatureBytes != null) {
              signatureVal = base64Encode(signatureBytes);
              print("Base64 Signature: $signatureVal");

              // saveAndViewSignature(signatureVal);
              // log("SIGNATURE_IMAGES1 ${signatureVal}");
            }
          }

          if (answerType == "Number") {
            answerValue = numberControllers[questionID]!.text;
          } else if (answerType == "Text") {
            answerValue = textControllers[questionID]!.text;
          } else if (answerType == "Yes/No") {
            answerValue = selectedAnswersList[questionID] ?? "Yes";
          } else if (answerType == "Date") {
            answerValue = dateController[questionID]!.text;
          }
          if ((question.toq == "Yes/No" &&
                  selectedAnswersList[questionID] == "No" &&
                  question.comment == 1) ||
              (question.toq != "Yes/No" && question.comment == 1)) {
            commentVal = commentControllers[questionID]!.text;
          }

          // Set the image value if conditions are met
          // if ((question.toq == "Yes/No" &&
          //     selectedAnswersList[questionID] == "No" &&
          //     question.imageUpload == 1) ||
          //     (question.toq != "Yes/No" && question.imageUpload == 1)) {
          //   imgVal = questionImages[questionID].toString();
          // }

          // Add question data to list
          questionData.add({
            'questionId': questionID,
            'answerType': answerType,
            'answer': answerValue,
            'comment': commentVal,
            'signature': signatureVal,
            // 'signature': signatureImageList,
            'question': questionText,
          });
        }
      }
    }

    log("MAP DATA ${questionData.toString()}");

    Map<String, dynamic> requestData = {
      'questions': questionData,
    };

    String jsonData = jsonEncode(requestData);
    print("Request JSON: $jsonData");
    print("Request IMAGES: $questionImages");

    await sendQuizResultData(
      answerList: jsonData, // JSON string with question data
      quizID: int.parse(widget.catId),
      context: context,
      fieldName1: "images[]",
      selectedImg: questionImages,
    );
  }

  ToggleSwitch buildToggleSwitch(String questionID, int index) {
    return ToggleSwitch(
      fontSize: 10,
      minHeight: 20,
      minWidth: 38.0,
      initialLabelIndex: selectedTypes[questionID] ?? 0,
      cornerRadius: 20.0,
      activeFgColor: Colors.white,
      inactiveBgColor: Colors.grey,
      inactiveFgColor: Colors.white,
      totalSwitches: 2,
      labels: const ['YES', 'NO'],
      activeBgColors: const [
        [Colors.green],
        [Colors.redAccent]
      ],
      onToggle: (selectedIndex) {
        setState(() {
          String selectedAnswer = selectedIndex == 0 ? "YES" : "NO";
          selectedAnswersList[questionID] = selectedAnswer;

          selectedTypes[questionID] = selectedIndex;
          log("Selected Types: $selectedTypes");
          log("Selected Answers: $selectedAnswersList");
        });
      },
    );
  }

  void showFilters({required String qID}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            return true; // Prevent dismissing the modal using the back button
          },
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context)
                  .viewInsets
                  .bottom, // Accommodate keyboard
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 25,
                    width: 25,
                    decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: Colors.white),
                        shape: BoxShape.circle),
                    child: Center(
                        child: Icon(
                      Icons.clear,
                      color: Colors.white,
                      size: 18,
                    )),
                  ),
                ),
                SizedBox(height: 10),
                Container(
                  width: double.maxFinite,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(20),
                      topLeft: Radius.circular(20),
                    ),
                  ),
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              const Text("Choose From Which",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16)),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextButton(
                                    child: const Text("Gallery",
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.buttonColor,
                                            fontSize: 14)),
                                    onPressed: () {
                                      NewHelper()
                                          .addFilePickerList()
                                          .then((value) async {
                                        if (value != null) {
                                          String questionID = qID;
                                          List<File> updatedList =
                                              List<File>.from(
                                                  questionImages[questionID] ??
                                                      []);

                                          for (var file in value) {
                                            if (file.existsSync()) {
                                              updatedList.add(file);
                                            } else {
                                              print(
                                                  "File does not exist at path: ${file.path}");
                                            }
                                          }
                                          questionImages[questionID] =
                                              updatedList;

                                          questionImages.refresh();
                                        } else {
                                          print("No image selected");
                                        }
                                      });
                                      Get.back();
                                    },
                                  ),
                                  const SizedBox(width: 20),
                                  TextButton(
                                    child: const Text("Camera",
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.buttonColor,
                                            fontSize: 14)),
                                    onPressed: () {
                                      NewHelper()
                                          .addImagePicker(
                                              imageSource: ImageSource.camera)
                                          .then((value) async {
                                        if (value != null) {
                                          String questionID = qID;
                                          List<File> updatedList =
                                              List<File>.from(
                                                  questionImages[questionID] ??
                                                      []);
                                          updatedList.add(File(value.path));
                                          questionImages[questionID] =
                                              updatedList;
                                          questionImages.refresh();
                                        } else {
                                          print("No image selected");
                                        }
                                      });
                                      Get.back(); // Close modal after image selection
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                            ],
                          )),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


   saveAndViewSignature(String base64Signature) async {
    try {
      // Decode the Base64 string into bytes
      final signatureBytes = base64Decode(base64Signature);

      // Get the application's documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create a file path to save the signature
      final signatureFile = File('${directory.path}/signature.png');
      signatureImageList.add(signatureFile);

      print("saved data  Signature: $signatureImageList");
      // showDialog(context: context, builder: (context){
      //   return Dialog(
      //     child:  Image.file(savedSign),
      //   );
      // });

      // Write the bytes to the file
      await signatureFile.writeAsBytes(signatureBytes);

      print("Signature saved at: ${signatureFile.path}");
      print("You can view the signature in this path using a file manager or by opening it in an image viewer.");
    } catch (e) {
      print("Error while saving the signature: $e");
    }
  }

}
