# flutter_local_notifications stores scheduled notifications (e.g. "Remind me later") with Gson and
# reads them back on boot/app update. R8 stripped the generic signatures Gson's TypeToken needs, so
# restoring them crashed the whole app ("TypeToken must be created with a type argument").
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.dexterous.** { *; }
