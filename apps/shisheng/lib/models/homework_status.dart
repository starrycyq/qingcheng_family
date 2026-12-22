/// 作业状态机：已布置 -> 已查看 -> 进行中 -> 已提交 -> 已批改
enum HomeworkStatus {
  assigned('已布置'),
  viewed('已查看'),
  inProgress('进行中'),
  submitted('已提交'),
  graded('已批改');

  final String label;
  const HomeworkStatus(this.label);

  /// 是否已完成（已批改 = 完成）
  bool get isCompleted => this == graded;

  /// 是否待处理（未批改）
  bool get isPending => this != graded;

  /// 老师视角：需要批改的（已提交状态）
  bool get needsGrading => this == submitted;

  /// 学生视角：需要做的（已布置/已查看/进行中）
  bool get needsAction => this == assigned || this == viewed || this == inProgress;

  /// 下一个状态
  HomeworkStatus? next() {
    switch (this) {
      case assigned:
        return viewed;
      case viewed:
        return inProgress;
      case inProgress:
        return submitted;
      case submitted:
        return graded;
      case graded:
        return null;
    }
  }
}
