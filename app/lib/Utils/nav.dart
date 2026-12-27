import 'package:flutter/material.dart';

/// Lets code outside the widget tree (push notification taps) navigate.
/// Pass it to MaterialApp(navigatorKey: rootNavigatorKey).
final rootNavigatorKey = GlobalKey<NavigatorState>();