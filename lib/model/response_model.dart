import 'model.dart';
import 'dart:developer';

class Response {
  int? id;
  String? linkType;
  String? linkComment;
  int? linkId;
  Survey? survey;
  Participant? participant;
  // Additional fields for batch info
  String? batch;
  String? location;
  DateTime? startDate;
  DateTime? endDate;
  int? batchId;
  String? role;

  Response({
    this.id,
    this.linkType,
    this.linkId,
    this.survey,
    this.participant,
    this.linkComment,
    this.batch,
    this.location,
    this.startDate,
    this.endDate,
    this.batchId,
    this.role,
  });

  factory Response.fromJson(Map<String, dynamic> json) {
    try {
      // Check if this is a response wrapper with nested response data
      if (json.containsKey('response') &&
          json['response'] is Map<String, dynamic>) {
        // Get the inner response data
        Map<String, dynamic> responseData =
            json['response'] as Map<String, dynamic>;

        // Create a response with data from both levels
        return Response(
          id: responseData["id"],
          linkType: responseData["linkType"],
          linkComment: responseData["linkcomment"],
          linkId: responseData["linkId"],
          survey: responseData["survey"] == null
              ? null
              : Survey.fromJson(responseData["survey"]),
          participant: responseData["participant"] == null
              ? null
              : Participant.fromJson(responseData["participant"]),
          batchId: responseData["batchId"],
          role: responseData["role"],
          // These fields might be at the top level
          batch: json["batch"],
          location: json["location"],
          startDate: json["startDate"] != null
              ? DateTime.parse(json["startDate"])
              : null,
          endDate:
              json["endDate"] != null ? DateTime.parse(json["endDate"]) : null,
        );
      } else {
        // Direct response data
        return Response(
          id: json["id"],
          linkType: json["linkType"],
          linkComment: json["linkcomment"],
          linkId: json["linkId"],
          survey:
              json["survey"] == null ? null : Survey.fromJson(json["survey"]),
          participant: json["participant"] == null
              ? null
              : Participant.fromJson(json["participant"]),
          batch: json["batch"],
          location: json["location"],
          startDate: json["startDate"],
          endDate: json["endDate"],
          batchId: json["batchId"],
          role: json["role"],
        );
      }
    } catch (e) {
      log('Error parsing Response from JSON: $e');
      // Return a minimal valid Response object
      return Response(
        id: json["id"],
        linkType: json["linkType"],
        linkComment: json["linkcomment"],
        linkId: json["linkId"],
        batch: json["batch"],
        location: json["location"],
      );
    }
  }

  Map<String, dynamic> toJson() {
    try {
      // Create a safe map that handles null values
      final Map<String, dynamic> json = {
        "id": id,
        "linkType": linkType,
        "linkcomment": linkComment,
        "linkId": linkId,
        "batch": batch,
        "location": location,
        "startDate": startDate,
        "endDate": endDate,
        "batchId": batchId,
        "role": role,
      };

      // Only add survey and participant if they're not null
      if (survey != null) {
        try {
          json["survey"] = survey!.toJson();
        } catch (e) {
          log('Error converting survey to JSON: $e');
          json["survey"] = {};
        }
      }

      if (participant != null) {
        try {
          json["participant"] = participant!.toJson();
        } catch (e) {
          log('Error converting participant to JSON: $e');
          json["participant"] = {};
        }
      }

      return json;
    } catch (e) {
      log('Error converting Response to JSON: $e');
      // Return minimal valid JSON
      return {
        "id": id,
        "linkType": linkType,
        "linkcomment": linkComment,
        "linkId": linkId,
      };
    }
  }
}
