/// Videos already reported as `video_initialized`. Fullscreen rebuilds the
/// controls, and a quality change swaps the controller of the same video.
final Expando<bool> initializedReported = Expando<bool>();
