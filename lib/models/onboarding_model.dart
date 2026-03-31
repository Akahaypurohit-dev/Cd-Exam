import 'package:flutter/material.dart';

class OnboardingPageModel {
  final String title;
  final List<OnboardingFeature> features;
  
  OnboardingPageModel({
    required this.title,
    required this.features,
  });
}

class OnboardingFeature {
  final IconData icon;
  final String title;
  final String description;

  OnboardingFeature({
    required this.icon,
    required this.title,
    required this.description,
  });
}

