class QuizQuestionModel {
  List<Success>? success;


  QuizQuestionModel({this.success});

  QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    if (json['success'] != null) {
      success = <Success>[];
      json['success'].forEach((v) {
        success!.add(new Success.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.success != null) {
      data['success'] = this.success!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Success {
  String? qcatTitle;
  List<Question>? question;

  Success({this.qcatTitle, this.question});

  Success.fromJson(Map<String, dynamic> json) {
    qcatTitle = json['qcat_title'];
    if (json['question'] != null) {
      question = <Question>[];
      json['question'].forEach((v) {
        question!.add(new Question.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['qcat_title'] = this.qcatTitle;
    if (this.question != null) {
      data['question'] = this.question!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Question {
  String? toq;
  int? imageUpload;
  int? comment;
  int? signature;
  String? question;
  int? id;

  Question({this.toq, this.imageUpload, this.comment, this.signature, this.question, this.id});

  Question.fromJson(Map<String, dynamic> json) {
    toq = json['toq'];
    imageUpload = json['image_upload'];
    comment = json['comment'];
    signature = json['signature'];
    question = json['question'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['toq'] = this.toq;
    data['image_upload'] = this.imageUpload;
    data['comment'] = this.comment;
    data['signature'] = this.signature;
    data['question'] = this.question;
    data['id'] = this.id;
    return data;
  }
}
