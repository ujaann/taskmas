enum TaskPriority {
  high,
  medium,
  low;

  String get stringName=> name.substring(0,1).toUpperCase()+name.substring(1);
}