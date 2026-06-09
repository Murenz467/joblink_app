import 'package:flutter/material.dart';

IconData categoryIcon(String iconName) {
  switch (iconName) {
    case 'directions_car':
      return Icons.directions_car;
    case 'electrical_services':
      return Icons.electrical_services;
    case 'plumbing':
      return Icons.plumbing;
    case 'cleaning_services':
      return Icons.cleaning_services;
    case 'construction':
      return Icons.construction;
    case 'format_paint':
      return Icons.format_paint;
    case 'yard':
      return Icons.yard;
    case 'car_repair':
      return Icons.car_repair;
    case 'foundation':
      return Icons.foundation;
    case 'checkroom':
      return Icons.checkroom;
    case 'restaurant':
      return Icons.restaurant;
    case 'security':
      return Icons.security;
    default:
      return Icons.work;
  }
}

String statusLabel(String status, bool isKinyarwanda) {
  switch (status) {
    case 'posted':
      return isKinyarwanda ? 'Byatanzwe' : 'Posted';
    case 'accepted':
      return isKinyarwanda ? 'Byemewe' : 'Accepted';
    case 'in_progress':
      return isKinyarwanda ? 'Birakorwa' : 'In progress';
    case 'completed':
      return isKinyarwanda ? 'Byarangiye' : 'Completed';
    case 'cancelled':
      return isKinyarwanda ? 'Byahagaritswe' : 'Cancelled';
    default:
      return status;
  }
}
