class Survey {
  final int? id;
  final String? survey;
  final String? surveyType;

  Survey({
    this.id,
    this.survey,
    this.surveyType,
  });

  factory Survey.fromJson(Map<String, dynamic> json) {
    return Survey(
      id: json['id'] as int?,
      survey: json['survey'] as String?,
      surveyType: json['surveyType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'survey': survey,
      'surveyType': surveyType,
    };
  }
}
