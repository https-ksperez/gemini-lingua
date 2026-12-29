import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages bottom navigation active tab index (0: Curriculum/Duolingo, 1: Live Tutor, 2: Review)
final navigationIndexProvider = StateProvider<int>((ref) => 0);
