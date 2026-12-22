/// 用户角色
enum UserRole {
  teacher('老师'),
  student('学生');

  final String displayName;
  const UserRole(this.displayName);

  UserRole get opposite => this == teacher ? student : teacher;
}
