# Keep rules here must stay narrow. Package-wide -keep on Flutter/Firebase/GMS
# was holding DEX obfuscation at 24% (Play requires ≥ 25% from Feb 2027).
# Those libraries already ship their own consumer ProGuard files.

-repackageclasses r8
-allowaccessmodification

# Optional Play Core classes referenced by Flutter deferred components.
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
