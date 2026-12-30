abstract final class BuildConfig {
  static const int versionCode = int.fromEnvironment(
    'pili.code',
    defaultValue: 1,
  );
  static const String versionName = String.fromEnvironment(
    'pili.name',
    defaultValue: 'SNAPSHOT',
  );

  /// 本分支在 GitHub 发布页上的版本号
  static const String releaseTag = String.fromEnvironment('pili.release');

  /// 已同步到的上游提交时间
  static const int upstreamTime = int.fromEnvironment('pili.upstream');

  static const int buildTime = int.fromEnvironment('pili.time');
  static const String commitHash = String.fromEnvironment(
    'pili.hash',
    defaultValue: 'N/A',
  );
}
