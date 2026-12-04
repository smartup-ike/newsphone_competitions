/// What to do with the user's saved notification topics once the app has the
/// station's current list from `GET /topics`.
///
/// Topics are Firebase topic names. The app saves the ones it subscribed to
/// and subscribes to them again on every start, so a topic that the server no
/// longer lists (renamed, deleted, or one that came from another station's
/// list) would keep sending notifications. The plan drops those.
class TopicPlan {
  /// The topics the user stays (or becomes) subscribed to.
  final Set<String> selected;

  /// Saved topics that the server no longer lists: unsubscribe from them.
  final Set<String> drop;

  /// `true` once the user has been given the station's topics at least once.
  /// Stays `false` while the station has none, so that the user gets all of
  /// them the first time they appear.
  final bool initialized;

  const TopicPlan({
    required this.selected,
    required this.drop,
    required this.initialized,
  });

  /// [saved] is what the app subscribed to last time, [onServer] the names the
  /// server lists now, [initialized] whether the user was given topics before.
  ///
  /// - First time (or the station has no topics yet): all topics.
  /// - Later: the saved topics that still exist. If none of the user's topics
  ///   exist any more, the user did not turn notifications off, so they get
  ///   all current topics. An empty saved list means they turned them off.
  factory TopicPlan.from({
    required Set<String> saved,
    required Set<String> onServer,
    required bool initialized,
  }) {
    final drop = saved.difference(onServer);
    if (onServer.isEmpty) {
      return TopicPlan(selected: const {}, drop: drop, initialized: false);
    }
    if (!initialized) {
      return TopicPlan(selected: onServer, drop: drop, initialized: true);
    }
    final keep = saved.intersection(onServer);
    final allGone = saved.isNotEmpty && keep.isEmpty;
    return TopicPlan(
      selected: allGone ? onServer : keep,
      drop: drop,
      initialized: true,
    );
  }
}
