import 'package:flutter/material.dart';

class BookingPathNode {
  const BookingPathNode({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.children = const [],
    this.serviceTitanPath,
    this.useWhen = const [],
    this.doNotUseWhen = const [],
    this.questions = const [],
    this.notesTemplate,
    this.exceptions = const [],
    this.keywords = const [],
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<BookingPathNode> children;
  final String? serviceTitanPath;
  final List<String> useWhen;
  final List<String> doNotUseWhen;
  final List<String> questions;
  final String? notesTemplate;
  final List<String> exceptions;
  final List<String> keywords;

  bool get isFinal => children.isEmpty && serviceTitanPath != null;
}

class BookingSearchResult {
  const BookingSearchResult({required this.node, required this.path});

  final BookingPathNode node;
  final List<BookingPathNode> path;
}
