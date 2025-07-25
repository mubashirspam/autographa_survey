import 'package:flutter/material.dart';

import '../model/model.dart';
import '../repository/answer_option_repository.dart';
import '../utils/utlis.dart';

class AnswerOptionProvider extends ChangeNotifier {
  static final AnswerOptionProvider _instance =
      AnswerOptionProvider._internal();
  factory AnswerOptionProvider() => _instance;
  AnswerOptionProvider._internal();
  // ==================== PRIVATE VARIABLES ====================
  final _repository = AnswerOptionRepository();

  // API Response states
  // ApiResponse<List<AnswerOption>> _allOptionsResponse = ApiResponse.idle();
  ApiResponse<List<AnswerOption>> _optionsByQuestionResponse =
      ApiResponse.idle();
  ApiResponse<List<AnswerOption>> _optionsBySurveyResponse =
      ApiResponse.idle();

  // Cache for currently selected question options

  // ==================== GETTERS ====================

  // Response getters
  // ApiResponse<List<AnswerOption>> get allOptionsResponse => _allOptionsResponse;
  ApiResponse<List<AnswerOption>> get optionsByQuestionResponse =>
      _optionsByQuestionResponse;
  ApiResponse<List<AnswerOption>> get optionsBySurveyResponse =>
      _optionsBySurveyResponse;

  // Data getters
  // List<AnswerOption> get allOptions => _allOptionsResponse.data ?? [];
  List<AnswerOption> get currentQuestionOptions =>
      _optionsByQuestionResponse.data ?? [];
  List<AnswerOption> get currentSurveyOptions =>
      _optionsBySurveyResponse.data ?? [];



  // ==================== PUBLIC METHODS ====================

  // /// Fetch all answer options
  // Future<void> fetchAllAnswerOptions() async {
  //   _allOptionsResponse = ApiResponse.loading();
  //   notifyListeners();

  //   try {
  //     // Listen to the stream of responses from the repository
  //     _repository.getAllAnswerOptions().listen(
  //       (response) {
  //         _allOptionsResponse = response;
  //         notifyListeners();
  //       },
  //       onError: (e) {
  //         _allOptionsResponse =
  //             ApiResponse.error('Failed to fetch answer options: $e');
  //         notifyListeners();
  //       },
  //       onDone: () {
  //         // Stream completed
  //       },
  //     );
  //   } catch (e) {
  //     _allOptionsResponse =
  //         ApiResponse.error('Failed to fetch answer options: $e');
  //     notifyListeners();
  //   }
  // }

  /// Fetch answer options for a specific question
  Future<void> fetchAnswerOptionsByQuestion(String questionId) async {
    _optionsByQuestionResponse = ApiResponse.loading();
    notifyListeners();

    try {
      // Listen to the stream of responses from the repository
      _repository.getAnswerOptionsByQuestion(questionId).listen(
        (response) {
          _optionsByQuestionResponse = response;
          notifyListeners();
        },
        onError: (e) {
          _optionsByQuestionResponse = ApiResponse.error(
              'Failed to fetch answer options for question: $e');
          notifyListeners();
        },
        onDone: () {
          // Stream completed
        },
      );
    } catch (e) {
      _optionsByQuestionResponse =
          ApiResponse.error('Failed to fetch answer options for question: $e');
      notifyListeners();
    }
  }

  /// Fetch answer options for a specific survey
  Future<void> fetchAnswerOptionsBySurvey(String surveyId) async {
    _optionsBySurveyResponse = ApiResponse.loading();
    notifyListeners();

    try {
      // Listen to the stream of responses from the repository
      _repository.getAnswerOptionsBySurvey(surveyId).listen(
        (response) {
          _optionsBySurveyResponse = response;
          notifyListeners();
        },
        onError: (e) {
          _optionsBySurveyResponse = ApiResponse.error(
              'Failed to fetch answer options for survey: $e');
          notifyListeners();
        },
        onDone: () {
          // Stream completed
        },
      );
    } catch (e) {
      _optionsBySurveyResponse =
          ApiResponse.error('Failed to fetch answer options for survey: $e');
      notifyListeners();
    }
  }

  /// Get options for a specific question
  List<AnswerOption> getOptionsForQuestion(int questionId) {
    return currentSurveyOptions
        .where((option) => option.question?.id == questionId)
        .toList();
  }

  /// Find an option by ID
  AnswerOption? findOptionById(int optionId) {
    try {
      return currentSurveyOptions.firstWhere((option) => option.id == optionId);
    } catch (e) {
      return null;
    }
  }

  /// Clear all cached options
  Future<void> clearCache() async {
    await _repository.clearCache();
    reset();
  }

  /// Reset the provider state
  void reset() {
    _optionsByQuestionResponse = ApiResponse.idle();
    _optionsBySurveyResponse = ApiResponse.idle();

    notifyListeners();
  }
}
