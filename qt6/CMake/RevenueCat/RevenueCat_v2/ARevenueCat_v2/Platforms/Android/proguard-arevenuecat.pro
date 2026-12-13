# ==============================================================================
# ARevenueCat_v2: Custom Package Rules (systems.arboreus.ARevenueNative)
# ==============================================================================
# Keep all classes, constructors, methods, and fields in your custom package
# so QJniObject calls from C++ never fail at runtime.
-keep class systems.arboreus.ARevenueNative.** { *; }
-keepclassmembers class systems.arboreus.ARevenueNative.** { *; }

# ==============================================================================
# ARevenueCat_v2: RevenueCat framework
# ==============================================================================
# RevenueCat & Google Play Billing Rules
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.revenuecat.purchases.**
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**
