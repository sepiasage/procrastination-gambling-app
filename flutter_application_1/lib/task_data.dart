class TaskItem {
  String title;
  DateTime dueDate;
  String notes;

  TaskItem({required this.title, required this.dueDate, this.notes = ''});
}

// Global shared list of tasks
List<TaskItem> sharedTasks = [
  TaskItem(
    title: 'Finish Flutter UI Design',
    dueDate: DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    ),
    notes: 'Check bottom nav bar',
  ),
];
