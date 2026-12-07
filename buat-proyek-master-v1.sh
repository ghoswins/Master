#!/usr/bin/env bash
set -euo pipefail

echo "Membuat proyek Android Master v1..."

mkdir -p ".github/workflows"
cat <<'__MASTER_V1_EOF__' > ".github/workflows/build.yml"
name: Build Master v1 APK

on:
  push:
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    timeout-minutes: 30

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 17

      - name: Set up Gradle 8.5
        uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: "8.5"
          cache-disabled: true

      - name: Build Release APK
        run: gradle assembleRelease --stacktrace --no-daemon --max-workers=2

      - name: Upload Build Reports on Failure
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: build-reports
          path: app/build/reports/
          if-no-files-found: ignore

      - name: Prepare APK and Zip Package
        run: |
          mkdir -p dist
          cp app/build/outputs/apk/release/app-release.apk dist/Master-v1.apk
          zip -j Master-v1-build.zip dist/Master-v1.apk

      - name: Upload Master-v1-build-zip
        uses: actions/upload-artifact@v4
        with:
          name: Master-v1-build-zip
          path: Master-v1-build.zip

      - name: Upload Master-v1-apk
        uses: actions/upload-artifact@v4
        with:
          name: Master-v1-apk
          path: dist/Master-v1.apk
__MASTER_V1_EOF__

cat <<'__MASTER_V1_EOF__' > ".gitignore"
# Web / Node
node_modules/
dist/
coverage/
*.log
.env*
!.env.example

# Android / Gradle
.gradle/
build/
app/build/
local.properties
*.apk
*.ap_
*.aab
*.dex
*.class
.idea/
*.iml
captures/
.cxx/

# OS
.DS_Store
Thumbs.db
__MASTER_V1_EOF__

mkdir -p "app"
cat <<'__MASTER_V1_EOF__' > "app/build.gradle.kts"
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.advancelauncher.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.joestarlauncher.app"
        minSdk = 26
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"

        resourceConfigurations += listOf("id", "en")
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            isMinifyEnabled = false
            isDebuggable = true
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        compose = true
        buildConfig = false
        aidl = false
        renderScript = false
        shaders = false
    }

    composeOptions {
        kotlinCompilerExtensionVersion = "1.5.14"
    }

    packaging {
        resources {
            excludes += "/META-INF/{AL2.0,LGPL2.1}"
        }
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.3")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.3")
    implementation("androidx.activity:activity-compose:1.9.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")

    val composeBom = platform("androidx.compose:compose-bom:2024.06.00")
    implementation(composeBom)
    implementation("androidx.compose.runtime:runtime")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
}
__MASTER_V1_EOF__

mkdir -p "app"
cat <<'__MASTER_V1_EOF__' > "app/proguard-rules.pro"
-keep public class com.advancelauncher.app.MainActivity { *; }
-keep class com.advancelauncher.app.service.** { *; }

-keepclassmembers class * extends androidx.lifecycle.ViewModel {
    <init>(...);
}

-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}

-dontwarn kotlinx.coroutines.**
__MASTER_V1_EOF__

mkdir -p "app/src/main"
cat <<'__MASTER_V1_EOF__' > "app/src/main/AndroidManifest.xml"
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
    <uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

    <queries>
        <intent>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LAUNCHER" />
        </intent>
    </queries>

    <application
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.JoestarLauncher">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".service.RotationForegroundService"
            android:exported="false"
            android:foregroundServiceType="specialUse">
            <property
                android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
                android:value="Menjalankan rotasi otomatis antar aplikasi selama dua putaran penuh" />
        </service>

        <service
            android:name=".service.LauncherAccessibilityService"
            android:exported="false"
            android:label="@string/accessibility_service_label"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config" />
        </service>

        <receiver
            android:name=".service.BootReceiver"
            android:exported="false">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
            </intent-filter>
        </receiver>
    </application>

</manifest>
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/data"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/data/DeviceInfoRepository.kt"
package com.advancelauncher.app.data

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.TrafficStats
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import com.advancelauncher.app.model.DeviceInfoSnapshot
import java.util.Locale
import kotlin.math.max

class DeviceInfoRepository(context: Context) {

    private val appContext = context.applicationContext
    private var lastTrafficBytes: Long = -1L
    private var lastSampleTimeMs: Long = 0L

    fun readSnapshot(
        activePackageName: String?,
        ramEstimatesBytes: Map<String, Long>
    ): DeviceInfoSnapshot {
        return DeviceInfoSnapshot(
            deviceName = readDeviceName(),
            storageUsageText = readStorageUsage(),
            batteryTempText = readBatteryTemp(),
            networkSpeedText = readNetworkSpeed(),
            activeAppRamText = readActiveAppRam(activePackageName, ramEstimatesBytes)
        )
    }

    fun readAvailableMemoryBytes(): Long {
        return runCatching {
            val am = appContext.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                ?: return 0L
            val memInfo = ActivityManager.MemoryInfo()
            am.getMemoryInfo(memInfo)
            memInfo.availMem
        }.getOrDefault(0L)
    }

    fun readActiveAppRam(
        activePackageName: String?,
        ramEstimatesBytes: Map<String, Long>
    ): String {
        if (activePackageName.isNullOrBlank()) {
            return "Menunggu buka"
        }

        val processRamKb = runCatching {
            val am = appContext.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                ?: return@runCatching null
            val processes = am.runningAppProcesses ?: return@runCatching null
            val matching = processes.firstOrNull { proc ->
                proc.processName == activePackageName ||
                    proc.pkgList?.contains(activePackageName) == true
            } ?: return@runCatching null
            val memInfos = am.getProcessMemoryInfo(intArrayOf(matching.pid))
            memInfos.firstOrNull()?.totalPss?.takeIf { it > 0 }
        }.getOrNull()

        if (processRamKb != null) {
            val mb = processRamKb / 1024.0
            return String.format(Locale.US, "%.1f MB", mb)
        }

        val estimatedBytes = ramEstimatesBytes[activePackageName]
        if (estimatedBytes != null && estimatedBytes > 0L) {
            val mb = estimatedBytes / (1024.0 * 1024.0)
            return String.format(Locale.US, "~%.1f MB", mb)
        }

        return "Menunggu buka"
    }

    private fun readDeviceName(): String {
        val manufacturer = Build.MANUFACTURER.orEmpty().trim()
        val model = Build.MODEL.orEmpty().trim()
        if (manufacturer.isEmpty() && model.isEmpty()) return "Perangkat Android"
        if (model.lowercase(Locale.US).startsWith(manufacturer.lowercase(Locale.US))) {
            return model.replaceFirstChar { it.uppercase(Locale.US) }
        }
        val cleanManufacturer = manufacturer.replaceFirstChar { it.uppercase(Locale.US) }
        return "$cleanManufacturer $model".trim()
    }

    private fun readStorageUsage(): String {
        return runCatching {
            val stat = StatFs(Environment.getDataDirectory().path)
            val totalBytes = stat.totalBytes.toDouble()
            val availableBytes = stat.availableBytes.toDouble()
            val usedBytes = max(0.0, totalBytes - availableBytes)
            val bytesPerGb = 1024.0 * 1024.0 * 1024.0
            String.format(
                Locale.US,
                "%.1f / %.1f GB",
                usedBytes / bytesPerGb,
                totalBytes / bytesPerGb
            )
        }.getOrDefault("-")
    }

    private fun readBatteryTemp(): String {
        return runCatching {
            val intent = appContext.registerReceiver(
                null,
                IntentFilter(Intent.ACTION_BATTERY_CHANGED)
            )
            val rawTemp = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
                ?: Int.MIN_VALUE
            if (rawTemp == Int.MIN_VALUE) {
                "-"
            } else {
                String.format(Locale.US, "%.1f °C", rawTemp / 10.0)
            }
        }.getOrDefault("-")
    }

    private fun readNetworkSpeed(): String {
        return runCatching {
            val rx = TrafficStats.getTotalRxBytes()
            val tx = TrafficStats.getTotalTxBytes()
            val unsupported = TrafficStats.UNSUPPORTED.toLong()
            if (rx == unsupported || tx == unsupported || rx < 0L || tx < 0L) {
                return@runCatching "0 KB/s"
            }

            val totalBytes = rx + tx
            val now = System.currentTimeMillis()
            val prevBytes = lastTrafficBytes
            val prevTime = lastSampleTimeMs

            lastTrafficBytes = totalBytes
            lastSampleTimeMs = now

            if (prevBytes < 0L || prevTime <= 0L || now <= prevTime) {
                return@runCatching "0 KB/s"
            }

            val deltaBytes = (totalBytes - prevBytes).coerceAtLeast(0L)
            val elapsedSec = (now - prevTime) / 1000.0
            val bytesPerSec = deltaBytes / elapsedSec
            val kbPerSec = bytesPerSec / 1024.0

            if (kbPerSec >= 1024.0) {
                String.format(Locale.US, "%.2f MB/s", kbPerSec / 1024.0)
            } else {
                String.format(Locale.US, "%.0f KB/s", kbPerSec)
            }
        }.getOrDefault("0 KB/s")
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/data"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/data/InstalledAppsRepository.kt"
package com.advancelauncher.app.data

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.drawable.Drawable
import android.os.Build
import com.advancelauncher.app.model.InstalledAppInfo
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class InstalledAppsRepository(context: Context) {

    private val appContext = context.applicationContext
    private val packageManager: PackageManager = appContext.packageManager

    suspend fun loadLaunchableApps(): List<InstalledAppInfo> = withContext(Dispatchers.IO) {
        runCatching {
            val mainIntent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
            }
            val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.queryIntentActivities(
                    mainIntent,
                    PackageManager.ResolveInfoFlags.of(0L)
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.queryIntentActivities(mainIntent, 0)
            }

            val ownPackage = appContext.packageName
            val uniqueByPackage = LinkedHashMap<String, InstalledAppInfo>()

            for (resolveInfo in resolveInfos) {
                val activityInfo = resolveInfo.activityInfo ?: continue
                val packageName = activityInfo.packageName ?: continue
                if (packageName == ownPackage || uniqueByPackage.containsKey(packageName)) {
                    continue
                }

                val appInfo = activityInfo.applicationInfo
                val appName = runCatching {
                    resolveInfo.loadLabel(packageManager).toString().trim()
                }.getOrNull().takeUnless { it.isNullOrEmpty() } ?: packageName

                val isSystem = if (appInfo != null) {
                    (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0 &&
                        (appInfo.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) == 0
                } else {
                    false
                }

                uniqueByPackage[packageName] = InstalledAppInfo(
                    packageName = packageName,
                    appName = appName,
                    isSystem = isSystem
                )
            }

            uniqueByPackage.values.sortedBy { it.appName.lowercase() }
        }.getOrDefault(emptyList())
    }

    fun loadAppIcon(packageName: String): Drawable? {
        return runCatching {
            packageManager.getApplicationIcon(packageName)
        }.getOrNull()
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/data"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/data/RotationPreferences.kt"
package com.advancelauncher.app.data

import android.content.Context
import android.provider.Settings
import com.advancelauncher.app.model.RotationConfig
import com.advancelauncher.app.model.RotationLimits
import com.advancelauncher.app.model.SelectedAppEntry
import org.json.JSONArray
import org.json.JSONObject

class RotationPreferences(context: Context) {

    private val appContext = context.applicationContext
    private val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun loadConfig(): RotationConfig {
        return runCatching {
            val raw = prefs.getString(KEY_ROTATION_CONFIG_JSON, null) ?: return RotationConfig()
            val obj = JSONObject(raw)
            val round1 = obj.optInt(JSON_ROUND1_SEC, RotationLimits.DEFAULT_ROUND1_SEC)
                .coerceIn(RotationLimits.MIN_DURATION_SEC, RotationLimits.MAX_DURATION_SEC)
            val round2 = obj.optInt(JSON_ROUND2_SEC, RotationLimits.DEFAULT_ROUND2_SEC)
                .coerceIn(RotationLimits.MIN_DURATION_SEC, RotationLimits.MAX_DURATION_SEC)
            val permanent = obj.optBoolean(JSON_FLOATING_PERMANENT, false)
            val appsArray = obj.optJSONArray(JSON_APPS) ?: JSONArray()
            val apps = buildList {
                for (i in 0 until appsArray.length()) {
                    val item = appsArray.optJSONObject(i) ?: continue
                    val pkg = item.optString(JSON_PACKAGE_NAME, "").trim()
                    val name = item.optString(JSON_APP_NAME, "").trim()
                    if (pkg.isNotEmpty() && name.isNotEmpty()) {
                        add(SelectedAppEntry(packageName = pkg, appName = name))
                    }
                }
            }
            RotationConfig(
                apps = apps,
                round1DurationSec = round1,
                round2DurationSec = round2,
                isFloatingPermanent = permanent
            )
        }.getOrDefault(RotationConfig())
    }

    fun saveConfig(config: RotationConfig) {
        runCatching {
            val appsArray = JSONArray()
            config.apps.forEach { app ->
                appsArray.put(
                    JSONObject().apply {
                        put(JSON_PACKAGE_NAME, app.packageName)
                        put(JSON_APP_NAME, app.appName)
                    }
                )
            }
            val root = JSONObject().apply {
                put(
                    JSON_ROUND1_SEC,
                    config.round1DurationSec.coerceIn(
                        RotationLimits.MIN_DURATION_SEC,
                        RotationLimits.MAX_DURATION_SEC
                    )
                )
                put(
                    JSON_ROUND2_SEC,
                    config.round2DurationSec.coerceIn(
                        RotationLimits.MIN_DURATION_SEC,
                        RotationLimits.MAX_DURATION_SEC
                    )
                )
                put(JSON_FLOATING_PERMANENT, config.isFloatingPermanent)
                put(JSON_APPS, appsArray)
            }
            prefs.edit().putString(KEY_ROTATION_CONFIG_JSON, root.toString()).apply()
        }
    }

    fun setFloatingPermanent(enabled: Boolean) {
        val current = loadConfig()
        saveConfig(current.copy(isFloatingPermanent = enabled))
    }

    fun resetFloatingPermanentIfDeviceRebooted(): Boolean {
        val currentBootCount = readSystemBootCount()
        val storedBootCount = runCatching { prefs.getInt(KEY_LAST_BOOT_COUNT, -1) }.getOrDefault(-1)
        return if (currentBootCount >= 0 && storedBootCount != currentBootCount) {
            runCatching {
                prefs.edit().putInt(KEY_LAST_BOOT_COUNT, currentBootCount).apply()
            }
            if (storedBootCount != -1) {
                setFloatingPermanent(false)
                true
            } else {
                false
            }
        } else {
            false
        }
    }

    fun syncBootCountOnBootCompleted() {
        val currentBootCount = readSystemBootCount()
        runCatching {
            if (currentBootCount >= 0) {
                prefs.edit().putInt(KEY_LAST_BOOT_COUNT, currentBootCount).apply()
            }
        }
        setFloatingPermanent(false)
    }

    fun loadOverlayPosition(defaultX: Int, defaultY: Int): Pair<Int, Int> {
        return runCatching {
            val x = prefs.getInt(KEY_OVERLAY_POS_X, defaultX)
            val y = prefs.getInt(KEY_OVERLAY_POS_Y, defaultY)
            x to y
        }.getOrDefault(defaultX to defaultY)
    }

    fun saveOverlayPosition(x: Int, y: Int) {
        runCatching {
            prefs.edit()
                .putInt(KEY_OVERLAY_POS_X, x)
                .putInt(KEY_OVERLAY_POS_Y, y)
                .apply()
        }
    }

    fun isOverlayCollapsed(): Boolean {
        return runCatching {
            prefs.getBoolean(KEY_OVERLAY_COLLAPSED, false)
        }.getOrDefault(false)
    }

    fun setOverlayCollapsed(collapsed: Boolean) {
        runCatching {
            prefs.edit().putBoolean(KEY_OVERLAY_COLLAPSED, collapsed).apply()
        }
    }

    private fun readSystemBootCount(): Int {
        return runCatching {
            Settings.Global.getInt(appContext.contentResolver, Settings.Global.BOOT_COUNT, -1)
        }.getOrDefault(-1)
    }

    companion object {
        private const val PREFS_NAME = "joestar_launcher_prefs"
        private const val KEY_ROTATION_CONFIG_JSON = "rotation_config_json"
        private const val KEY_LAST_BOOT_COUNT = "last_boot_count"
        private const val KEY_OVERLAY_POS_X = "overlay_pos_x"
        private const val KEY_OVERLAY_POS_Y = "overlay_pos_y"
        private const val KEY_OVERLAY_COLLAPSED = "overlay_collapsed"

        private const val JSON_ROUND1_SEC = "round1_sec"
        private const val JSON_ROUND2_SEC = "round2_sec"
        private const val JSON_FLOATING_PERMANENT = "floating_permanent"
        private const val JSON_APPS = "apps"
        private const val JSON_PACKAGE_NAME = "package_name"
        private const val JSON_APP_NAME = "app_name"
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/MainActivity.kt"
package com.advancelauncher.app

import android.Manifest
import android.annotation.SuppressLint
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.viewModels
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.CutCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ArrowDownward
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.CleaningServices
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Layers
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.PushPin
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.SkipNext
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material.icons.filled.SwapHoriz
import androidx.compose.material.icons.filled.WarningAmber
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.view.WindowCompat
import com.advancelauncher.app.model.BackgroundPermissionsState
import com.advancelauncher.app.model.DeviceInfoSnapshot
import com.advancelauncher.app.model.InstalledAppInfo
import com.advancelauncher.app.model.RotationLimits
import com.advancelauncher.app.model.RotationState
import com.advancelauncher.app.model.RotationStatus
import com.advancelauncher.app.model.SelectedAppEntry
import com.advancelauncher.app.model.formatElapsedDuration
import com.advancelauncher.app.ui.AdvanceLauncherViewModel
import com.advancelauncher.app.ui.AnimeCharacterTheme
import com.advancelauncher.app.ui.AnimeThemeCatalog
import com.advancelauncher.app.ui.DashboardColors
import kotlinx.coroutines.delay

class MainActivity : ComponentActivity() {

    private val viewModel: AdvanceLauncherViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            val themePreset by viewModel.selectedTheme.collectAsState()
            LaunchedEffect(themePreset) {
                syncSystemBars(themePreset)
            }

            MaterialTheme(colorScheme = themePreset.toColorScheme()) {
                MasterLauncherScreen(
                    viewModel = viewModel,
                    themePreset = themePreset
                )
            }
        }
    }

    override fun onStart() {
        super.onStart()
        viewModel.setUiInForeground(true)
    }

    override fun onResume() {
        super.onResume()
        viewModel.refreshPermissions()
    }

    override fun onStop() {
        viewModel.setUiInForeground(false)
        super.onStop()
    }

    private fun syncSystemBars(character: AnimeCharacterTheme) {
        val bgInt = character.background.toArgb()
        runCatching {
            window.setBackgroundDrawable(ColorDrawable(bgInt))
            window.statusBarColor = bgInt
            window.navigationBarColor = bgInt
            WindowCompat.getInsetsController(window, window.decorView)?.apply {
                isAppearanceLightStatusBars = character.isLight
                isAppearanceLightNavigationBars = character.isLight
            }
        }
    }
}

private sealed interface AppPickerMode {
    data object AddMultiple : AppPickerMode
    data class ReplaceSingle(val index: Int) : AppPickerMode
}

private val CyberCardShape = CutCornerShape(
    topStart = 12.dp,
    topEnd = 3.dp,
    bottomEnd = 12.dp,
    bottomStart = 3.dp
)

private val CyberButtonShape = CutCornerShape(
    topStart = 8.dp,
    topEnd = 2.dp,
    bottomEnd = 8.dp,
    bottomStart = 2.dp
)

@Composable
private fun MasterLauncherScreen(
    viewModel: AdvanceLauncherViewModel,
    themePreset: AnimeCharacterTheme
) {
    val context = LocalContext.current
    val config by viewModel.config.collectAsState()
    val round1Input by viewModel.round1Input.collectAsState()
    val round2Input by viewModel.round2Input.collectAsState()
    val rotationState by viewModel.rotationState.collectAsState()
    val installedApps by viewModel.installedApps.collectAsState()
    val isLoadingApps by viewModel.isLoadingApps.collectAsState()
    val permissions by viewModel.permissions.collectAsState()
    val deviceInfo by viewModel.deviceInfo.collectAsState()

    var pickerMode by remember { mutableStateOf<AppPickerMode?>(null) }
    var showManualClearDialog by remember { mutableStateOf(false) }
    var showSupportPopup by rememberSaveable { mutableStateOf(true) }

    val notificationPermissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) {
        viewModel.refreshPermissions()
    }

    val isActive = rotationState.status.isActive
    val canStart = !isActive &&
        config.apps.size >= RotationLimits.MIN_APPS &&
        viewModel.isDurationValid(round1Input) &&
        viewModel.isDurationValid(round2Input)

    Scaffold(
        containerColor = themePreset.background,
        topBar = {
            CyberpunkTopBar(
                status = rotationState.status,
                currentRound = rotationState.currentRound,
                themePreset = themePreset
            )
        }
    ) { innerPadding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding),
            contentPadding = PaddingValues(horizontal = 14.dp, vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            item {
                CyberpunkStatusHudPanel(
                    state = rotationState,
                    round1Sec = config.round1DurationSec,
                    round2Sec = config.round2DurationSec,
                    themePreset = themePreset
                )
            }

            item {
                CyberpunkSettingsPanel(
                    round1Input = round1Input,
                    round2Input = round2Input,
                    isRound1Valid = viewModel.isDurationValid(round1Input),
                    isRound2Valid = viewModel.isDurationValid(round2Input),
                    isLocked = isActive,
                    isPermanent = config.isFloatingPermanent,
                    canDrawOverlays = permissions.canDrawOverlays,
                    themePreset = themePreset,
                    onRound1Change = viewModel::onRound1InputChanged,
                    onRound2Change = viewModel::onRound2InputChanged,
                    onTogglePermanent = { enabled ->
                        if (enabled && !permissions.canDrawOverlays) {
                            openOverlaySettings(context)
                        } else {
                            viewModel.setFloatingPermanent(enabled)
                        }
                    }
                )
            }

            item {
                CyberpunkRotationControlPanel(
                    rotationState = rotationState,
                    canStart = canStart,
                    themePreset = themePreset,
                    onStart = { viewModel.startRotation() },
                    onPauseResume = { viewModel.pauseOrResumeRotation() },
                    onStop = { viewModel.stopRotation() },
                    onToggleFloating = {
                        if (!permissions.canDrawOverlays) {
                            openOverlaySettings(context)
                        } else {
                            viewModel.toggleFloatingOverlay()
                        }
                    }
                )
            }

            item {
                CyberpunkAppsHeader(
                    count = config.apps.size,
                    isLocked = isActive,
                    themePreset = themePreset,
                    onAddClick = { pickerMode = AppPickerMode.AddMultiple },
                    onClearDataClick = { showManualClearDialog = true }
                )
            }

            if (config.apps.isEmpty()) {
                item {
                    CyberpunkEmptyAppsCard(themePreset = themePreset)
                }
            } else {
                itemsIndexed(
                    items = config.apps,
                    key = { index, item -> "${item.packageName}_$index" }
                ) { index, entry ->
                    CyberpunkAppRow(
                        index = index,
                        totalCount = config.apps.size,
                        entry = entry,
                        isLocked = isActive,
                        isCurrentlyActive = rotationState.activePackageName == entry.packageName && isActive,
                        themePreset = themePreset,
                        loadIcon = viewModel::loadAppIcon,
                        onMoveUp = { viewModel.moveAppUp(index) },
                        onMoveDown = { viewModel.moveAppDown(index) },
                        onReplace = { pickerMode = AppPickerMode.ReplaceSingle(index) },
                        onRemove = { viewModel.removeAppAt(index) }
                    )
                }
            }

            item {
                CyberpunkPermissionsPanel(
                    permissions = permissions,
                    themePreset = themePreset,
                    onOpenAccessibility = { openAccessibilitySettings(context) },
                    onOpenOverlay = { openOverlaySettings(context) },
                    onOpenBattery = { openBatteryOptimizationSettings(context) },
                    onRequestNotifications = {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                        } else {
                            openAppNotificationSettings(context)
                        }
                    }
                )
            }

            item {
                CyberpunkDeviceInfoPanel(
                    deviceInfo = deviceInfo,
                    themePreset = themePreset
                )
            }

            item {
                AnimeCharacterThemePanel(
                    selectedCharacter = themePreset,
                    onSelectCharacter = viewModel::selectCharacterTheme
                )
            }
        }
    }

    val currentPickerMode = pickerMode
    if (currentPickerMode != null) {
        AppPickerDialog(
            mode = currentPickerMode,
            installedApps = installedApps,
            alreadySelectedPackages = config.apps.map { it.packageName }.toSet(),
            isLoading = isLoadingApps,
            themePreset = themePreset,
            loadIcon = viewModel::loadAppIcon,
            onRefresh = viewModel::refreshInstalledApps,
            onDismiss = { pickerMode = null },
            onConfirmMultiple = { selected ->
                viewModel.addSelectedApps(selected)
                pickerMode = null
            },
            onConfirmSingle = { index, selected ->
                viewModel.replaceAppAt(index, selected)
                pickerMode = null
            }
        )
    }

    if (showManualClearDialog) {
        ManualClearDataDialog(
            selectedApps = config.apps,
            themePreset = themePreset,
            loadIcon = viewModel::loadAppIcon,
            onOpenAppDetails = { packageName -> openAppDetailsSettings(context, packageName) },
            onDismiss = { showManualClearDialog = false }
        )
    }

    if (showSupportPopup) {
        SupportNemoskyDialog(
            themePreset = themePreset,
            onDismiss = { showSupportPopup = false }
        )
    }
}

@Composable
private fun CyberpunkTopBar(
    status: RotationStatus,
    currentRound: Int,
    themePreset: AnimeCharacterTheme
) {
    Surface(
        color = themePreset.card,
        tonalElevation = 0.dp
    ) {
        Column {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 12.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Image(
                        painter = painterResource(id = themePreset.avatarResId),
                        contentDescription = themePreset.characterName,
                        contentScale = ContentScale.Crop,
                        modifier = Modifier
                            .size(30.dp)
                            .clip(CyberButtonShape)
                            .border(1.dp, themePreset.accent, CyberButtonShape)
                    )
                    Text(
                        text = "Master v1",
                        color = MaterialTheme.colorScheme.onSurface,
                        fontSize = 17.sp,
                        fontWeight = FontWeight.Bold
                    )
                }

                val statusColor = when (status) {
                    RotationStatus.RUNNING -> DashboardColors.Success
                    RotationStatus.PAUSED -> DashboardColors.Warning
                    RotationStatus.STOPPED -> DashboardColors.Danger
                    RotationStatus.COMPLETED -> themePreset.accent
                    RotationStatus.READY -> MaterialTheme.colorScheme.onSurfaceVariant
                }

                Text(
                    text = "${themePreset.characterName} · ${status.label} · P$currentRound/2",
                    color = statusColor,
                    fontSize = 11.5.sp,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
            HorizontalDivider(color = themePreset.accent.copy(alpha = 0.7f), thickness = 1.5.dp)
        }
    }
}

@Composable
private fun CyberpunkHudCard(
    themePreset: AnimeCharacterTheme,
    highlightBorder: Boolean = false,
    content: @Composable () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = CyberCardShape,
        colors = CardDefaults.cardColors(containerColor = themePreset.card),
        border = BorderStroke(
            width = if (highlightBorder) 1.5.dp else 1.dp,
            color = if (highlightBorder) themePreset.accent.copy(alpha = 0.8f) else themePreset.border
        )
    ) {
        Column(
            modifier = Modifier.padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            content()
        }
    }
}

@Composable
private fun CyberpunkSectionHeader(
    title: String,
    accent: Color,
    trailing: String? = null
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Box(
                modifier = Modifier
                    .width(8.dp)
                    .height(8.dp)
                    .clip(CutCornerShape(2.dp))
                    .background(accent)
            )
            Text(
                text = title,
                color = MaterialTheme.colorScheme.onSurface,
                fontSize = 14.5.sp,
                fontWeight = FontWeight.Bold
            )
        }
        if (!trailing.isNullOrBlank()) {
            Text(
                text = trailing,
                color = accent,
                fontSize = 11.sp,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.SemiBold
            )
        }
    }
}

@Composable
private fun CyberpunkStatusHudPanel(
    state: RotationState,
    round1Sec: Int,
    round2Sec: Int,
    themePreset: AnimeCharacterTheme
) {
    val activeRoundDuration = if (state.currentRound == 1) round1Sec else round2Sec
    val countdownProgress = if (state.status.isActive && activeRoundDuration > 0) {
        (state.remainingSeconds.toFloat() / activeRoundDuration.toFloat()).coerceIn(0f, 1f)
    } else if (state.status == RotationStatus.COMPLETED) {
        1f
    } else {
        0f
    }

    CyberpunkHudCard(themePreset = themePreset, highlightBorder = state.status.isActive) {
        CyberpunkSectionHeader(
            title = "Dashboard Status",
            accent = themePreset.accent,
            trailing = "Putaran ${state.currentRound}/2"
        )

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .clip(CyberButtonShape)
                .background(themePreset.surfaceInner)
                .border(1.dp, themePreset.border, CyberButtonShape)
                .padding(horizontal = 12.dp, vertical = 10.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(
                    text = state.status.label,
                    color = MaterialTheme.colorScheme.onSurface,
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = "Selesai Putaran ${state.completedAppsInRound}/${state.totalSelectedApps}",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontSize = 11.sp,
                    fontFamily = FontFamily.Monospace
                )
            }

            Column(
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                Text(
                    text = "${state.remainingSeconds} dtk",
                    color = themePreset.accent,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Bold,
                    fontFamily = FontFamily.Monospace
                )
                Text(
                    text = "Total ${formatElapsedDuration(state.elapsedSeconds)}",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontSize = 11.sp,
                    fontFamily = FontFamily.Monospace
                )
            }
        }

        LinearProgressIndicator(
            progress = { countdownProgress },
            modifier = Modifier
                .fillMaxWidth()
                .height(4.dp),
            color = themePreset.accent,
            trackColor = themePreset.surfaceInner
        )

        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
            InfoKeyValueRow(label = "Aplikasi Aktif", value = state.activeAppName)
            HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
            InfoKeyValueRow(label = "Berikutnya", value = state.nextAppLabel)
            HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
            InfoKeyValueRow(label = "RAM Aplikasi Aktif", value = state.activeAppRamEstimate)
        }

        if (!state.lastError.isNullOrBlank()) {
            Surface(
                color = DashboardColors.Danger.copy(alpha = 0.14f),
                shape = CyberButtonShape,
                border = BorderStroke(1.dp, DashboardColors.Danger.copy(alpha = 0.6f))
            ) {
                Text(
                    text = state.lastError,
                    color = DashboardColors.Danger,
                    fontSize = 12.sp,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(10.dp)
                )
            }
        }
    }
}

@Composable
private fun InfoKeyValueRow(
    label: String,
    value: String
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            fontSize = 12.sp,
            modifier = Modifier.padding(end = 12.dp)
        )
        Text(
            text = value,
            color = MaterialTheme.colorScheme.onSurface,
            fontSize = 12.5.sp,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Medium,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
    }
}

@Composable
private fun CyberpunkSettingsPanel(
    round1Input: String,
    round2Input: String,
    isRound1Valid: Boolean,
    isRound2Valid: Boolean,
    isLocked: Boolean,
    isPermanent: Boolean,
    canDrawOverlays: Boolean,
    themePreset: AnimeCharacterTheme,
    onRound1Change: (String) -> Unit,
    onRound2Change: (String) -> Unit,
    onTogglePermanent: (Boolean) -> Unit
) {
    CyberpunkHudCard(themePreset = themePreset) {
        CyberpunkSectionHeader(
            title = "Durasi 2 Putaran",
            accent = themePreset.accent
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            OutlinedTextField(
                value = round1Input,
                onValueChange = onRound1Change,
                enabled = !isLocked,
                isError = !isRound1Valid,
                singleLine = true,
                shape = CyberButtonShape,
                label = { Text("Putaran 1 (detik)") },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedBorderColor = themePreset.accent,
                    unfocusedBorderColor = themePreset.border,
                    focusedTextColor = MaterialTheme.colorScheme.onSurface,
                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,
                    focusedLabelColor = themePreset.accent,
                    unfocusedLabelColor = MaterialTheme.colorScheme.onSurfaceVariant
                ),
                modifier = Modifier.weight(1f)
            )

            OutlinedTextField(
                value = round2Input,
                onValueChange = onRound2Change,
                enabled = !isLocked,
                isError = !isRound2Valid,
                singleLine = true,
                shape = CyberButtonShape,
                label = { Text("Putaran 2 (detik)") },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedBorderColor = themePreset.accent,
                    unfocusedBorderColor = themePreset.border,
                    focusedTextColor = MaterialTheme.colorScheme.onSurface,
                    unfocusedTextColor = MaterialTheme.colorScheme.onSurface,
                    focusedLabelColor = themePreset.accent,
                    unfocusedLabelColor = MaterialTheme.colorScheme.onSurfaceVariant
                ),
                modifier = Modifier.weight(1f)
            )
        }

        Text(
            text = "Nilai sebelumnya dipakai saat START bila input tidak valid.",
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            fontSize = 11.5.sp
        )

        HorizontalDivider(color = themePreset.border, thickness = 1.dp)

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Column(
                modifier = Modifier
                    .weight(1f)
                    .padding(end = 12.dp),
                verticalArrangement = Arrangement.spacedBy(3.dp)
            ) {
                Text(
                    text = "UI Mengambang Permanen",
                    color = MaterialTheme.colorScheme.onSurface,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = "Tetap tampil di atas semua aplikasi, menyimpan posisi, dan otomatis mati jika perangkat di-restart.",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontSize = 11.5.sp
                )
                if (!canDrawOverlays) {
                    Text(
                        text = "Butuh izin tampil di atas aplikasi lain.",
                        color = DashboardColors.Warning,
                        fontSize = 11.sp
                    )
                }
            }

            Switch(
                checked = isPermanent,
                onCheckedChange = onTogglePermanent,
                colors = SwitchDefaults.colors(
                    checkedThumbColor = Color.White,
                    checkedTrackColor = themePreset.accent,
                    uncheckedThumbColor = MaterialTheme.colorScheme.onSurfaceVariant,
                    uncheckedTrackColor = themePreset.surfaceInner
                )
            )
        }
    }
}

@Composable
private fun CyberpunkAppsHeader(
    count: Int,
    isLocked: Boolean,
    themePreset: AnimeCharacterTheme,
    onAddClick: () -> Unit,
    onClearDataClick: () -> Unit
) {
    CyberpunkHudCard(themePreset = themePreset) {
        CyberpunkSectionHeader(
            title = "Daftar Aplikasi ($count)",
            accent = themePreset.accent
        )
        Text(
            text = "Atur urutan, ganti, tambah, atau buka Info Aplikasi untuk hapus data manual.",
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            fontSize = 11.5.sp
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OutlinedButton(
                onClick = onClearDataClick,
                enabled = !isLocked && count > 0,
                shape = CyberButtonShape,
                border = BorderStroke(
                    width = 1.dp,
                    color = if (!isLocked && count > 0) themePreset.accent else themePreset.border
                ),
                colors = ButtonDefaults.outlinedButtonColors(
                    containerColor = themePreset.surfaceInner,
                    contentColor = themePreset.accent,
                    disabledContentColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)
                ),
                contentPadding = PaddingValues(horizontal = 10.dp, vertical = 8.dp),
                modifier = Modifier.weight(1f)
            ) {
                Icon(
                    imageVector = Icons.Filled.CleaningServices,
                    contentDescription = "Hapus Data Manual",
                    modifier = Modifier.size(15.dp)
                )
                Spacer(modifier = Modifier.width(5.dp))
                Text(
                    text = "Hapus Data",
                    fontSize = 12.sp,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Button(
                onClick = onAddClick,
                enabled = !isLocked,
                shape = CyberButtonShape,
                colors = ButtonDefaults.buttonColors(
                    containerColor = themePreset.accent,
                    contentColor = Color.White
                ),
                contentPadding = PaddingValues(horizontal = 10.dp, vertical = 8.dp),
                modifier = Modifier.weight(1f)
            ) {
                Icon(
                    imageVector = Icons.Filled.Add,
                    contentDescription = "Tambah Aplikasi",
                    modifier = Modifier.size(16.dp)
                )
                Spacer(modifier = Modifier.width(5.dp))
                Text(
                    text = "Tambah",
                    fontSize = 12.sp,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }
    }
}

@Composable
private fun CyberpunkEmptyAppsCard(themePreset: AnimeCharacterTheme) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = CyberCardShape,
        colors = CardDefaults.cardColors(containerColor = themePreset.surfaceInner),
        border = BorderStroke(1.dp, themePreset.border)
    ) {
        Text(
            text = "Belum ada aplikasi dipilih — Pilih minimal 1 aplikasi terinstal (tanpa batas jumlah) untuk memulai rotasi 2 putaran.",
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            fontSize = 12.5.sp,
            modifier = Modifier.padding(14.dp)
        )
    }
}

@Composable
private fun CyberpunkAppRow(
    index: Int,
    totalCount: Int,
    entry: SelectedAppEntry,
    isLocked: Boolean,
    isCurrentlyActive: Boolean,
    themePreset: AnimeCharacterTheme,
    loadIcon: (String) -> Drawable?,
    onMoveUp: () -> Unit,
    onMoveDown: () -> Unit,
    onReplace: () -> Unit,
    onRemove: () -> Unit
) {
    val iconBitmap = remember(entry.packageName) {
        loadIcon(entry.packageName)?.toImageBitmapSafely()
    }

    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = CyberCardShape,
        colors = CardDefaults.cardColors(containerColor = themePreset.card),
        border = BorderStroke(
            width = if (isCurrentlyActive) 1.5.dp else 1.dp,
            color = if (isCurrentlyActive) themePreset.accent else themePreset.border
        )
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 10.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = String.format("%02d", index + 1),
                color = if (isCurrentlyActive) themePreset.accent else MaterialTheme.colorScheme.onSurfaceVariant,
                fontSize = 12.sp,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(end = 8.dp)
            )

            AppIconThumbnail(
                bitmap = iconBitmap,
                label = entry.appName,
                themePreset = themePreset
            )

            Spacer(modifier = Modifier.width(10.dp))

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = entry.appName,
                    color = MaterialTheme.colorScheme.onSurface,
                    fontSize = 13.5.sp,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Text(
                    text = entry.packageName,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontSize = 11.sp,
                    fontFamily = FontFamily.Monospace,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            IconButton(
                onClick = onMoveUp,
                enabled = !isLocked && index > 0,
                modifier = Modifier.size(32.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.ArrowUpward,
                    contentDescription = "Naik",
                    tint = if (!isLocked && index > 0) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.35f),
                    modifier = Modifier.size(17.dp)
                )
            }

            IconButton(
                onClick = onMoveDown,
                enabled = !isLocked && index < totalCount - 1,
                modifier = Modifier.size(32.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.ArrowDownward,
                    contentDescription = "Turun",
                    tint = if (!isLocked && index < totalCount - 1) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.35f),
                    modifier = Modifier.size(17.dp)
                )
            }

            IconButton(
                onClick = onReplace,
                enabled = !isLocked,
                modifier = Modifier.size(32.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.SwapHoriz,
                    contentDescription = "Ganti",
                    tint = if (!isLocked) themePreset.accent else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.35f),
                    modifier = Modifier.size(17.dp)
                )
            }

            IconButton(
                onClick = onRemove,
                enabled = !isLocked,
                modifier = Modifier.size(32.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.Delete,
                    contentDescription = "Hapus",
                    tint = if (!isLocked) DashboardColors.Danger else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.35f),
                    modifier = Modifier.size(17.dp)
                )
            }
        }
    }
}

@Composable
private fun AppIconThumbnail(
    bitmap: ImageBitmap?,
    label: String,
    themePreset: AnimeCharacterTheme
) {
    if (bitmap != null) {
        Image(
            bitmap = bitmap,
            contentDescription = label,
            modifier = Modifier
                .size(32.dp)
                .clip(CyberButtonShape)
        )
    } else {
        Box(
            modifier = Modifier
                .size(32.dp)
                .clip(CyberButtonShape)
                .background(themePreset.surfaceInner)
                .border(1.dp, themePreset.border, CyberButtonShape),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = label.take(1).uppercase(),
                color = themePreset.accent,
                fontSize = 13.sp,
                fontWeight = FontWeight.Bold
            )
        }
    }
}

@Composable
private fun AppPickerDialog(
    mode: AppPickerMode,
    installedApps: List<InstalledAppInfo>,
    alreadySelectedPackages: Set<String>,
    isLoading: Boolean,
    themePreset: AnimeCharacterTheme,
    loadIcon: (String) -> Drawable?,
    onRefresh: () -> Unit,
    onDismiss: () -> Unit,
    onConfirmMultiple: (List<SelectedAppEntry>) -> Unit,
    onConfirmSingle: (Int, SelectedAppEntry) -> Unit
) {
    var searchQuery by remember { mutableStateOf("") }
    val pendingPackages = remember { mutableStateListOf<String>() }

    val filteredApps = remember(installedApps, searchQuery) {
        val q = searchQuery.trim().lowercase()
        if (q.isEmpty()) {
            installedApps
        } else {
            installedApps.filter {
                it.appName.lowercase().contains(q) || it.packageName.lowercase().contains(q)
            }
        }
    }

    val isMulti = mode is AppPickerMode.AddMultiple

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 24.dp),
            shape = CyberCardShape,
            color = themePreset.card,
            border = BorderStroke(1.5.dp, themePreset.accent.copy(alpha = 0.7f))
        ) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = if (isMulti) "Pilih Aplikasi" else "Ganti Aplikasi",
                        color = MaterialTheme.colorScheme.onSurface,
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold
                    )
                    Row {
                        IconButton(onClick = onRefresh) {
                            Icon(
                                imageVector = Icons.Filled.Refresh,
                                contentDescription = "Muat Ulang",
                                tint = MaterialTheme.colorScheme.onSurface
                            )
                        }
                        IconButton(onClick = onDismiss) {
                            Icon(
                                imageVector = Icons.Filled.Close,
                                contentDescription = "Tutup",
                                tint = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }

                OutlinedTextField(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    singleLine = true,
                    shape = CyberButtonShape,
                    leadingIcon = {
                        Icon(
                            imageVector = Icons.Filled.Search,
                            contentDescription = "Cari",
                            tint = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    },
                    placeholder = { Text("Cari nama atau package aplikasi") },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = themePreset.accent,
                        unfocusedBorderColor = themePreset.border,
                        focusedTextColor = MaterialTheme.colorScheme.onSurface,
                        unfocusedTextColor = MaterialTheme.colorScheme.onSurface
                    ),
                    modifier = Modifier.fillMaxWidth()
                )

                if (isMulti) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Dipilih ${pendingPackages.size} aplikasi",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            fontSize = 12.sp
                        )
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            TextButton(
                                onClick = {
                                    val filteredPkgs = filteredApps
                                        .map { it.packageName }
                                        .filter { !alreadySelectedPackages.contains(it) }
                                    filteredPkgs.forEach { pkg ->
                                        if (!pendingPackages.contains(pkg)) {
                                            pendingPackages.add(pkg)
                                        }
                                    }
                                }
                            ) {
                                Text("Pilih semua", color = themePreset.accent, fontSize = 12.sp)
                            }
                            TextButton(
                                onClick = {
                                    val filteredSet = filteredApps.map { it.packageName }.toSet()
                                    pendingPackages.removeAll { filteredSet.contains(it) }
                                }
                            ) {
                                Text("Hapus pilihan", color = MaterialTheme.colorScheme.onSurfaceVariant, fontSize = 12.sp)
                            }
                        }
                    }
                }

                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(320.dp)
                        .clip(CyberButtonShape)
                        .background(themePreset.surfaceInner)
                        .border(1.dp, themePreset.border, CyberButtonShape)
                ) {
                    when {
                        isLoading -> {
                            CircularProgressIndicator(
                                color = themePreset.accent,
                                modifier = Modifier.align(Alignment.Center)
                            )
                        }

                        filteredApps.isEmpty() -> {
                            Text(
                                text = "Aplikasi tidak ditemukan.",
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                fontSize = 13.sp,
                                modifier = Modifier.align(Alignment.Center)
                            )
                        }

                        else -> {
                            LazyColumn(
                                modifier = Modifier.fillMaxSize(),
                                contentPadding = PaddingValues(8.dp),
                                verticalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                items(filteredApps, key = { it.packageName }) { app ->
                                    val alreadyInList = alreadySelectedPackages.contains(app.packageName)
                                    val isChecked = pendingPackages.contains(app.packageName)
                                    val iconBitmap = remember(app.packageName) {
                                        loadIcon(app.packageName)?.toImageBitmapSafely()
                                    }

                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .clip(CyberButtonShape)
                                            .background(themePreset.card)
                                            .clickable {
                                                when (mode) {
                                                    is AppPickerMode.AddMultiple -> {
                                                        if (!alreadyInList) {
                                                            if (isChecked) {
                                                                pendingPackages.remove(app.packageName)
                                                            } else {
                                                                pendingPackages.add(app.packageName)
                                                            }
                                                        }
                                                    }

                                                    is AppPickerMode.ReplaceSingle -> {
                                                        onConfirmSingle(
                                                            mode.index,
                                                            SelectedAppEntry(
                                                                packageName = app.packageName,
                                                                appName = app.appName
                                                            )
                                                        )
                                                    }
                                                }
                                            }
                                            .padding(horizontal = 10.dp, vertical = 8.dp),
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        AppIconThumbnail(
                                            bitmap = iconBitmap,
                                            label = app.appName,
                                            themePreset = themePreset
                                        )
                                        Spacer(modifier = Modifier.width(10.dp))
                                        Column(modifier = Modifier.weight(1f)) {
                                            Text(
                                                text = app.appName,
                                                color = MaterialTheme.colorScheme.onSurface,
                                                fontSize = 13.sp,
                                                fontWeight = FontWeight.SemiBold,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                            Text(
                                                text = app.packageName,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                                fontSize = 11.sp,
                                                fontFamily = FontFamily.Monospace,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                        }

                                        if (alreadyInList) {
                                            Text(
                                                text = "Terpilih",
                                                color = DashboardColors.Success,
                                                fontSize = 11.sp,
                                                fontWeight = FontWeight.SemiBold,
                                                modifier = Modifier.padding(horizontal = 8.dp)
                                            )
                                        } else if (isMulti) {
                                            Checkbox(
                                                checked = isChecked,
                                                onCheckedChange = { checked ->
                                                    if (checked) {
                                                        if (!pendingPackages.contains(app.packageName)) {
                                                            pendingPackages.add(app.packageName)
                                                        }
                                                    } else {
                                                        pendingPackages.remove(app.packageName)
                                                    }
                                                }
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                if (isMulti) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.End
                    ) {
                        OutlinedButton(
                            onClick = onDismiss,
                            shape = CyberButtonShape,
                            border = BorderStroke(1.dp, themePreset.border)
                        ) {
                            Text("Batal", color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        Spacer(modifier = Modifier.width(8.dp))
                        Button(
                            onClick = {
                                val selectedEntries = installedApps
                                    .filter { pendingPackages.contains(it.packageName) }
                                    .map { SelectedAppEntry(it.packageName, it.appName) }
                                onConfirmMultiple(selectedEntries)
                            },
                            enabled = pendingPackages.isNotEmpty(),
                            shape = CyberButtonShape,
                            colors = ButtonDefaults.buttonColors(
                                containerColor = themePreset.accent,
                                contentColor = Color.White
                            )
                        ) {
                            Text("Tambahkan (${pendingPackages.size})")
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ManualClearDataDialog(
    selectedApps: List<SelectedAppEntry>,
    themePreset: AnimeCharacterTheme,
    loadIcon: (String) -> Drawable?,
    onOpenAppDetails: (String) -> Unit,
    onDismiss: () -> Unit
) {
    val checkedPackages = remember { mutableStateListOf<String>() }
    val openedPackages = remember { mutableStateListOf<String>() }
    val batchQueue = remember { mutableStateListOf<SelectedAppEntry>() }
    var batchIndex by remember { mutableIntStateOf(0) }

    LaunchedEffect(selectedApps) {
        val validPackages = selectedApps.map { it.packageName }.toSet()
        checkedPackages.removeAll { !validPackages.contains(it) }
    }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 24.dp),
            shape = CyberCardShape,
            color = themePreset.card,
            border = BorderStroke(1.5.dp, themePreset.accent.copy(alpha = 0.75f))
        ) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = if (batchQueue.isEmpty()) "Hapus Data Manual" else "Antrean Hapus Data (${batchIndex + 1}/${batchQueue.size})",
                        color = MaterialTheme.colorScheme.onSurface,
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold
                    )
                    IconButton(onClick = onDismiss) {
                        Icon(
                            imageVector = Icons.Filled.Close,
                            contentDescription = "Tutup",
                            tint = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }

                if (batchQueue.isNotEmpty() && batchIndex in batchQueue.indices) {
                    val currentApp = batchQueue[batchIndex]
                    val nextApp = batchQueue.getOrNull(batchIndex + 1)
                    val queueProgress = ((batchIndex + 1).toFloat() / batchQueue.size.toFloat()).coerceIn(0f, 1f)
                    val iconBitmap = remember(currentApp.packageName) {
                        loadIcon(currentApp.packageName)?.toImageBitmapSafely()
                    }

                    LinearProgressIndicator(
                        progress = { queueProgress },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(4.dp),
                        color = themePreset.accent,
                        trackColor = themePreset.surfaceInner
                    )

                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(CyberButtonShape)
                            .background(themePreset.surfaceInner)
                            .border(1.dp, themePreset.border, CyberButtonShape)
                            .padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        AppIconThumbnail(
                            bitmap = iconBitmap,
                            label = currentApp.appName,
                            themePreset = themePreset
                        )
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = currentApp.appName,
                                color = MaterialTheme.colorScheme.onSurface,
                                fontSize = 14.sp,
                                fontWeight = FontWeight.Bold,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                            Text(
                                text = currentApp.packageName,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                fontSize = 11.sp,
                                fontFamily = FontFamily.Monospace,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }

                    Text(
                        text = "Info Aplikasi telah dibuka. Ketuk Penyimpanan → Hapus data di layar Android, lalu kembali ke sini untuk melanjutkan.",
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        fontSize = 12.sp
                    )

                    OutlinedButton(
                        onClick = { onOpenAppDetails(currentApp.packageName) },
                        shape = CyberButtonShape,
                        border = BorderStroke(1.dp, themePreset.border),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Text(
                            text = "Buka Ulang Info ${currentApp.appName}",
                            color = MaterialTheme.colorScheme.onSurface,
                            fontSize = 12.sp
                        )
                    }

                    if (nextApp != null) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            OutlinedButton(
                                onClick = {
                                    batchQueue.clear()
                                    batchIndex = 0
                                },
                                shape = CyberButtonShape,
                                border = BorderStroke(1.dp, themePreset.border),
                                modifier = Modifier.weight(1f)
                            ) {
                                Text("Selesai", color = MaterialTheme.colorScheme.onSurfaceVariant, fontSize = 12.sp)
                            }
                            Button(
                                onClick = {
                                    val nextIdx = batchIndex + 1
                                    batchIndex = nextIdx
                                    val target = batchQueue[nextIdx]
                                    if (!openedPackages.contains(target.packageName)) {
                                        openedPackages.add(target.packageName)
                                    }
                                    onOpenAppDetails(target.packageName)
                                },
                                shape = CyberButtonShape,
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = themePreset.accent,
                                    contentColor = Color.White
                                ),
                                modifier = Modifier.weight(1.5f)
                            ) {
                                Icon(
                                    imageVector = Icons.Filled.SkipNext,
                                    contentDescription = "Lanjut",
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(4.dp))
                                Text(
                                    text = "Lanjut: ${nextApp.appName}",
                                    fontSize = 12.sp,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }
                    } else {
                        Button(
                            onClick = {
                                batchQueue.clear()
                                batchIndex = 0
                                onDismiss()
                            },
                            shape = CyberButtonShape,
                            colors = ButtonDefaults.buttonColors(
                                containerColor = DashboardColors.Success,
                                contentColor = Color.White
                            ),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Icon(
                                imageVector = Icons.Filled.Check,
                                contentDescription = "Selesai",
                                modifier = Modifier.size(16.dp)
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Text("Selesai (${batchQueue.size} Aplikasi)", fontSize = 12.5.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                } else {
                    Text(
                        text = "Pilih beberapa aplikasi untuk antrean bersamaan, atau ketuk Buka Info pada satu aplikasi secara langsung.",
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        fontSize = 12.sp
                    )

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Dipilih ${checkedPackages.size}/${selectedApps.size}",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            fontSize = 12.sp
                        )
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            TextButton(
                                onClick = {
                                    selectedApps.forEach { entry ->
                                        if (!checkedPackages.contains(entry.packageName)) {
                                            checkedPackages.add(entry.packageName)
                                        }
                                    }
                                }
                            ) {
                                Text("Pilih semua", color = themePreset.accent, fontSize = 12.sp)
                            }
                            TextButton(
                                onClick = { checkedPackages.clear() }
                            ) {
                                Text("Batal pilih", color = MaterialTheme.colorScheme.onSurfaceVariant, fontSize = 12.sp)
                            }
                        }
                    }

                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(270.dp)
                            .clip(CyberButtonShape)
                            .background(themePreset.surfaceInner)
                            .border(1.dp, themePreset.border, CyberButtonShape)
                    ) {
                        if (selectedApps.isEmpty()) {
                            Text(
                                text = "Belum ada aplikasi di Daftar Aplikasi.",
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                fontSize = 12.5.sp,
                                modifier = Modifier.align(Alignment.Center)
                            )
                        } else {
                            LazyColumn(
                                modifier = Modifier.fillMaxSize(),
                                contentPadding = PaddingValues(8.dp),
                                verticalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                items(selectedApps, key = { it.packageName }) { app ->
                                    val isChecked = checkedPackages.contains(app.packageName)
                                    val wasOpened = openedPackages.contains(app.packageName)
                                    val iconBitmap = remember(app.packageName) {
                                        loadIcon(app.packageName)?.toImageBitmapSafely()
                                    }

                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .clip(CyberButtonShape)
                                            .background(themePreset.card)
                                            .clickable {
                                                if (isChecked) {
                                                    checkedPackages.remove(app.packageName)
                                                } else {
                                                    checkedPackages.add(app.packageName)
                                                }
                                            }
                                            .padding(horizontal = 8.dp, vertical = 7.dp),
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        Checkbox(
                                            checked = isChecked,
                                            onCheckedChange = { checked ->
                                                if (checked) {
                                                    if (!checkedPackages.contains(app.packageName)) {
                                                        checkedPackages.add(app.packageName)
                                                    }
                                                } else {
                                                    checkedPackages.remove(app.packageName)
                                                }
                                            }
                                        )
                                        AppIconThumbnail(
                                            bitmap = iconBitmap,
                                            label = app.appName,
                                            themePreset = themePreset
                                        )
                                        Spacer(modifier = Modifier.width(8.dp))
                                        Column(modifier = Modifier.weight(1f)) {
                                            Text(
                                                text = app.appName,
                                                color = MaterialTheme.colorScheme.onSurface,
                                                fontSize = 12.5.sp,
                                                fontWeight = FontWeight.SemiBold,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                            Text(
                                                text = if (wasOpened) "Info dibuka · ${app.packageName}" else app.packageName,
                                                color = if (wasOpened) DashboardColors.Success else MaterialTheme.colorScheme.onSurfaceVariant,
                                                fontSize = 10.5.sp,
                                                fontFamily = FontFamily.Monospace,
                                                maxLines = 1,
                                                overflow = TextOverflow.Ellipsis
                                            )
                                        }
                                        Spacer(modifier = Modifier.width(6.dp))
                                        OutlinedButton(
                                            onClick = {
                                                if (!openedPackages.contains(app.packageName)) {
                                                    openedPackages.add(app.packageName)
                                                }
                                                onOpenAppDetails(app.packageName)
                                            },
                                            shape = CyberButtonShape,
                                            border = BorderStroke(1.dp, themePreset.border),
                                            contentPadding = PaddingValues(horizontal = 8.dp, vertical = 4.dp)
                                        ) {
                                            Text(
                                                text = "Buka Info",
                                                color = themePreset.accent,
                                                fontSize = 11.sp,
                                                fontWeight = FontWeight.SemiBold
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.End
                    ) {
                        OutlinedButton(
                            onClick = onDismiss,
                            shape = CyberButtonShape,
                            border = BorderStroke(1.dp, themePreset.border)
                        ) {
                            Text("Tutup", color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        Spacer(modifier = Modifier.width(8.dp))
                        Button(
                            onClick = {
                                val targets = selectedApps.filter { checkedPackages.contains(it.packageName) }
                                if (targets.size == 1) {
                                    val single = targets.first()
                                    if (!openedPackages.contains(single.packageName)) {
                                        openedPackages.add(single.packageName)
                                    }
                                    onOpenAppDetails(single.packageName)
                                } else if (targets.size > 1) {
                                    batchQueue.clear()
                                    batchQueue.addAll(targets)
                                    batchIndex = 0
                                    val first = targets.first()
                                    if (!openedPackages.contains(first.packageName)) {
                                        openedPackages.add(first.packageName)
                                    }
                                    onOpenAppDetails(first.packageName)
                                }
                            },
                            enabled = checkedPackages.isNotEmpty(),
                            shape = CyberButtonShape,
                            colors = ButtonDefaults.buttonColors(
                                containerColor = themePreset.accent,
                                contentColor = Color.White
                            )
                        ) {
                            Text(
                                text = if (checkedPackages.size > 1) {
                                    "Mulai Antrean (${checkedPackages.size})"
                                } else {
                                    "Hapus Data (${checkedPackages.size})"
                                }
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun CyberpunkPermissionsPanel(
    permissions: BackgroundPermissionsState,
    themePreset: AnimeCharacterTheme,
    onOpenAccessibility: () -> Unit,
    onOpenOverlay: () -> Unit,
    onOpenBattery: () -> Unit,
    onRequestNotifications: () -> Unit
) {
    CyberpunkHudCard(themePreset = themePreset) {
        CyberpunkSectionHeader(
            title = "Izin Background",
            accent = themePreset.accent
        )
        Text(
            text = "Disarankan aktif agar UI mengambang permanen dan perpindahan aplikasi dari latar belakang Android 10+ berjalan mulus.",
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            fontSize = 11.5.sp
        )

        PermissionLineRow(
            title = "Accessibility (Master v1 Helper)",
            granted = permissions.isAccessibilityEnabled,
            themePreset = themePreset,
            onActionClick = onOpenAccessibility
        )
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        PermissionLineRow(
            title = "Tampil di atas aplikasi lain",
            granted = permissions.canDrawOverlays,
            themePreset = themePreset,
            onActionClick = onOpenOverlay
        )
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        PermissionLineRow(
            title = "Optimasi baterai",
            granted = permissions.isIgnoringBatteryOptimizations,
            themePreset = themePreset,
            onActionClick = onOpenBattery
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
            PermissionLineRow(
                title = "Izin notifikasi (Android 13+)",
                granted = permissions.hasNotificationPermission,
                themePreset = themePreset,
                onActionClick = onRequestNotifications
            )
        }
    }
}

@Composable
private fun PermissionLineRow(
    title: String,
    granted: Boolean,
    themePreset: AnimeCharacterTheme,
    onActionClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 2.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(
            modifier = Modifier
                .weight(1f)
                .padding(end = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Icon(
                imageVector = if (granted) Icons.Filled.CheckCircle else Icons.Filled.WarningAmber,
                contentDescription = if (granted) "Aktif" else "Belum Aktif",
                tint = if (granted) DashboardColors.Success else DashboardColors.Warning,
                modifier = Modifier.size(16.dp)
            )
            Column {
                Text(
                    text = title,
                    color = MaterialTheme.colorScheme.onSurface,
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.Medium
                )
                Text(
                    text = if (granted) "Aktif" else "Belum aktif",
                    color = if (granted) DashboardColors.Success else DashboardColors.Warning,
                    fontSize = 11.sp
                )
            }
        }

        OutlinedButton(
            onClick = onActionClick,
            shape = CyberButtonShape,
            border = BorderStroke(1.dp, themePreset.border),
            contentPadding = PaddingValues(horizontal = 10.dp, vertical = 4.dp)
        ) {
            Text(
                text = if (granted) "Setelan" else "Aktifkan",
                color = MaterialTheme.colorScheme.onSurface,
                fontSize = 11.5.sp
            )
        }
    }
}

@Composable
private fun CyberpunkDeviceInfoPanel(
    deviceInfo: DeviceInfoSnapshot,
    themePreset: AnimeCharacterTheme
) {
    CyberpunkHudCard(themePreset = themePreset) {
        CyberpunkSectionHeader(
            title = "Info Perangkat",
            accent = themePreset.accent
        )
        InfoKeyValueRow(label = "Perangkat", value = deviceInfo.deviceName)
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        InfoKeyValueRow(label = "Storage Terpakai / Total", value = deviceInfo.storageUsageText)
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        InfoKeyValueRow(label = "Suhu Baterai", value = deviceInfo.batteryTempText)
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        InfoKeyValueRow(label = "Kecepatan Jaringan", value = deviceInfo.networkSpeedText)
        HorizontalDivider(color = themePreset.border.copy(alpha = 0.6f), thickness = 1.dp)
        InfoKeyValueRow(label = "RAM Aplikasi Aktif", value = deviceInfo.activeAppRamText)
    }
}

@Composable
private fun AnimeCharacterThemePanel(
    selectedCharacter: AnimeCharacterTheme,
    onSelectCharacter: (AnimeCharacterTheme) -> Unit
) {
    CyberpunkHudCard(themePreset = selectedCharacter) {
        CyberpunkSectionHeader(
            title = "Tema Karakter",
            accent = selectedCharacter.accent,
            trailing = "${selectedCharacter.characterName} · ${selectedCharacter.title}"
        )

        LazyRow(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            items(
                items = AnimeThemeCatalog.characters,
                key = { it.id }
            ) { character ->
                val isSelected = character.id == selectedCharacter.id
                Column(
                    modifier = Modifier
                        .width(64.dp)
                        .clip(CyberButtonShape)
                        .background(
                            if (isSelected) character.accent.copy(alpha = 0.14f) else character.surfaceInner
                        )
                        .border(
                            width = if (isSelected) 1.5.dp else 1.dp,
                            color = if (isSelected) character.accent else character.border,
                            shape = CyberButtonShape
                        )
                        .clickable { onSelectCharacter(character) }
                        .padding(horizontal = 6.dp, vertical = 6.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Box {
                        Image(
                            painter = painterResource(id = character.avatarResId),
                            contentDescription = character.characterName,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier
                                .size(38.dp)
                                .clip(CyberButtonShape)
                                .border(1.dp, character.accent, CyberButtonShape)
                        )
                        if (isSelected) {
                            Box(
                                modifier = Modifier
                                    .align(Alignment.TopEnd)
                                    .size(14.dp)
                                    .clip(CircleShape)
                                    .background(character.accent),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Filled.Check,
                                    contentDescription = character.characterName,
                                    tint = Color.White,
                                    modifier = Modifier.size(9.dp)
                                )
                            }
                        }
                    }
                    Text(
                        text = character.characterName,
                        color = if (isSelected) character.textPrimary else character.textSecondary,
                        fontSize = 10.5.sp,
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                }
            }
        }
    }
}

@Composable
private fun CyberpunkRotationControlPanel(
    rotationState: RotationState,
    canStart: Boolean,
    themePreset: AnimeCharacterTheme,
    onStart: () -> Unit,
    onPauseResume: () -> Unit,
    onStop: () -> Unit,
    onToggleFloating: () -> Unit
) {
    val isActive = rotationState.status.isActive
    val isPaused = rotationState.status == RotationStatus.PAUSED
    val isFloatingHighlighted = rotationState.isFloatingOverlayVisible || rotationState.isFloatingPermanent

    CyberpunkHudCard(themePreset = themePreset) {
        CyberpunkSectionHeader(
            title = "Kontrol Rotasi",
            accent = themePreset.accent,
            trailing = "${rotationState.status.label} · P${rotationState.currentRound}/2"
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Button(
                onClick = onStart,
                enabled = canStart,
                shape = CyberButtonShape,
                border = BorderStroke(
                    width = 1.dp,
                    color = if (canStart) DashboardColors.Success else themePreset.border.copy(alpha = 0.7f)
                ),
                colors = ButtonDefaults.buttonColors(
                    containerColor = DashboardColors.Success,
                    contentColor = Color.White,
                    disabledContainerColor = themePreset.surfaceInner,
                    disabledContentColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)
                ),
                contentPadding = PaddingValues(horizontal = 6.dp, vertical = 0.dp),
                modifier = Modifier
                    .weight(1f)
                    .height(44.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.PlayArrow,
                    contentDescription = "START",
                    modifier = Modifier.size(15.dp)
                )
                Spacer(modifier = Modifier.width(4.dp))
                Text(
                    text = "START",
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Bold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Button(
                onClick = onPauseResume,
                enabled = isActive,
                shape = CyberButtonShape,
                border = BorderStroke(
                    width = 1.dp,
                    color = if (isActive) DashboardColors.Warning else themePreset.border.copy(alpha = 0.7f)
                ),
                colors = ButtonDefaults.buttonColors(
                    containerColor = DashboardColors.Warning,
                    contentColor = Color.White,
                    disabledContainerColor = themePreset.surfaceInner,
                    disabledContentColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)
                ),
                contentPadding = PaddingValues(horizontal = 6.dp, vertical = 0.dp),
                modifier = Modifier
                    .weight(1f)
                    .height(44.dp)
            ) {
                Icon(
                    imageVector = if (isPaused) Icons.Filled.PlayArrow else Icons.Filled.Pause,
                    contentDescription = if (isPaused) "RESUME" else "PAUSE",
                    modifier = Modifier.size(15.dp)
                )
                Spacer(modifier = Modifier.width(4.dp))
                Text(
                    text = if (isPaused) "RESUME" else "PAUSE",
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Bold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Button(
                onClick = onStop,
                enabled = isActive,
                shape = CyberButtonShape,
                border = BorderStroke(
                    width = 1.dp,
                    color = if (isActive) DashboardColors.Danger else themePreset.border.copy(alpha = 0.7f)
                ),
                colors = ButtonDefaults.buttonColors(
                    containerColor = DashboardColors.Danger,
                    contentColor = Color.White,
                    disabledContainerColor = themePreset.surfaceInner,
                    disabledContentColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)
                ),
                contentPadding = PaddingValues(horizontal = 6.dp, vertical = 0.dp),
                modifier = Modifier
                    .weight(1f)
                    .height(44.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.Stop,
                    contentDescription = "STOP",
                    modifier = Modifier.size(15.dp)
                )
                Spacer(modifier = Modifier.width(4.dp))
                Text(
                    text = "STOP",
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Bold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            OutlinedButton(
                onClick = onToggleFloating,
                shape = CyberButtonShape,
                border = BorderStroke(
                    width = if (isFloatingHighlighted) 1.5.dp else 1.dp,
                    color = if (isFloatingHighlighted) themePreset.accent else themePreset.border
                ),
                colors = ButtonDefaults.outlinedButtonColors(
                    containerColor = if (isFloatingHighlighted) {
                        themePreset.accent.copy(alpha = 0.16f)
                    } else {
                        themePreset.surfaceInner
                    },
                    contentColor = if (isFloatingHighlighted) {
                        themePreset.accent
                    } else {
                        MaterialTheme.colorScheme.onSurface
                    }
                ),
                contentPadding = PaddingValues(0.dp),
                modifier = Modifier
                    .width(46.dp)
                    .height(44.dp)
            ) {
                Icon(
                    imageVector = if (rotationState.isFloatingPermanent) {
                        Icons.Filled.PushPin
                    } else {
                        Icons.Filled.Layers
                    },
                    contentDescription = "UI Mengambang",
                    modifier = Modifier.size(18.dp)
                )
            }
        }
    }
}

@Composable
private fun SupportNemoskyDialog(
    themePreset: AnimeCharacterTheme,
    onDismiss: () -> Unit
) {
    var secondsLeft by remember { mutableIntStateOf(5) }

    LaunchedEffect(Unit) {
        while (secondsLeft > 0) {
            delay(1000L)
            secondsLeft -= 1
        }
        onDismiss()
    }

    Dialog(onDismissRequest = onDismiss) {
        Surface(
            shape = CyberCardShape,
            color = themePreset.card,
            border = BorderStroke(1.5.dp, themePreset.accent.copy(alpha = 0.75f))
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(20.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Image(
                    painter = painterResource(id = R.drawable.ic_support_nemosky),
                    contentDescription = "Suport Nemosky",
                    modifier = Modifier
                        .size(64.dp)
                        .clip(CyberButtonShape)
                )
                Text(
                    text = "Suport Nemosky",
                    color = MaterialTheme.colorScheme.onSurface,
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = "Terima kasih telah memakai Master v1! Terus dukung Nemosky untuk pengembangan tools Android tanpa root yang lebih ringan dan stabil.",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontSize = 12.5.sp
                )
                Text(
                    text = "Menutup otomatis dalam $secondsLeft detik",
                    color = themePreset.accent,
                    fontSize = 12.sp,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.SemiBold
                )
                Button(
                    onClick = onDismiss,
                    shape = CyberButtonShape,
                    colors = ButtonDefaults.buttonColors(
                        containerColor = themePreset.accent,
                        contentColor = Color.White
                    ),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Tutup")
                }
            }
        }
    }
}

private fun Drawable.toImageBitmapSafely(): ImageBitmap? {
    return runCatching {
        if (this is BitmapDrawable && bitmap != null) {
            return@runCatching bitmap.asImageBitmap()
        }
        val width = intrinsicWidth.takeIf { it > 0 } ?: 96
        val height = intrinsicHeight.takeIf { it > 0 } ?: 96
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        setBounds(0, 0, canvas.width, canvas.height)
        draw(canvas)
        bmp.asImageBitmap()
    }.getOrNull()
}

private fun openAccessibilitySettings(context: android.content.Context) {
    runCatching {
        context.startActivity(
            Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        )
    }
}

private fun openOverlaySettings(context: android.content.Context) {
    runCatching {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${context.packageName}")
        ).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    }
}

@SuppressLint("BatteryLife")
private fun openBatteryOptimizationSettings(context: android.content.Context) {
    val requestIntent = Intent(
        Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
        Uri.parse("package:${context.packageName}")
    ).apply {
        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
    val opened = runCatching {
        context.startActivity(requestIntent)
        true
    }.getOrDefault(false)
    if (!opened) {
        runCatching {
            context.startActivity(
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
            )
        }
    }
}

private fun openAppNotificationSettings(context: android.content.Context) {
    runCatching {
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    }
}

private fun openAppDetailsSettings(context: android.content.Context, packageName: String) {
    runCatching {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:$packageName")
        ).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/model"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/model/RotationModels.kt"
package com.advancelauncher.app.model

import androidx.compose.runtime.Immutable
import java.util.Locale

object RotationLimits {
    const val MIN_APPS = 1
    const val MIN_DURATION_SEC = 1
    const val MAX_DURATION_SEC = 3600
    const val DEFAULT_ROUND1_SEC = 18
    const val DEFAULT_ROUND2_SEC = 15
    const val MAX_ROUNDS = 2
}

enum class RotationStatus(val label: String) {
    READY("Siap"),
    RUNNING("Berjalan"),
    PAUSED("Dijeda"),
    COMPLETED("Selesai"),
    STOPPED("Dihentikan");

    val isActive: Boolean
        get() = this == RUNNING || this == PAUSED
}

@Immutable
data class InstalledAppInfo(
    val packageName: String,
    val appName: String,
    val isSystem: Boolean
)

@Immutable
data class SelectedAppEntry(
    val packageName: String,
    val appName: String
)

@Immutable
data class RotationConfig(
    val apps: List<SelectedAppEntry> = emptyList(),
    val round1DurationSec: Int = RotationLimits.DEFAULT_ROUND1_SEC,
    val round2DurationSec: Int = RotationLimits.DEFAULT_ROUND2_SEC,
    val isFloatingPermanent: Boolean = false
)

@Immutable
data class RotationState(
    val status: RotationStatus = RotationStatus.READY,
    val currentRound: Int = 1,
    val remainingSeconds: Int = 0,
    val elapsedSeconds: Int = 0,
    val totalSelectedApps: Int = 0,
    val currentAppInRound: Int = 0,
    val completedAppsInRound: Int = 0,
    val activeAppName: String = "-",
    val activePackageName: String? = null,
    val nextAppLabel: String = "-",
    val lastError: String? = null,
    val activeAppRamEstimate: String = "Menunggu buka",
    val isFloatingOverlayVisible: Boolean = false,
    val isFloatingPermanent: Boolean = false
)

@Immutable
data class BackgroundPermissionsState(
    val isAccessibilityEnabled: Boolean = false,
    val canDrawOverlays: Boolean = false,
    val isIgnoringBatteryOptimizations: Boolean = false,
    val hasNotificationPermission: Boolean = true
)

@Immutable
data class DeviceInfoSnapshot(
    val deviceName: String = "-",
    val storageUsageText: String = "-",
    val batteryTempText: String = "-",
    val networkSpeedText: String = "0 KB/s",
    val activeAppRamText: String = "Menunggu buka"
)

fun formatElapsedDuration(totalSeconds: Int): String {
    val safeSeconds = totalSeconds.coerceAtLeast(0)
    val hours = safeSeconds / 3600
    val minutes = (safeSeconds % 3600) / 60
    val seconds = safeSeconds % 60
    return if (hours > 0) {
        String.format(Locale.US, "%02d:%02d:%02d", hours, minutes, seconds)
    } else {
        String.format(Locale.US, "%02d:%02d", minutes, seconds)
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/AppSwitcher.kt"
package com.advancelauncher.app.service

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

class AppSwitcher(private val context: Context) {

    private val appContext = context.applicationContext

    fun openApp(packageName: String, appName: String): Result<Unit> {
        val launchIntent = buildLaunchIntent(packageName)
            ?: return Result.failure(IllegalStateException("Gagal membuka $appName: intent peluncur tidak ditemukan"))

        val accessibilityService = LauncherAccessibilityService.instance
        if (accessibilityService != null) {
            val viaAccessibility = runCatching {
                accessibilityService.startActivity(launchIntent)
            }
            if (viaAccessibility.isSuccess) {
                return Result.success(Unit)
            }
        }

        val viaContext = runCatching {
            appContext.startActivity(launchIntent)
        }
        return viaContext.fold(
            onSuccess = { Result.success(Unit) },
            onFailure = { err ->
                Result.failure(
                    IllegalStateException(
                        "Gagal membuka $appName: ${err.localizedMessage ?: "tidak dapat memulai aktivitas"}"
                    )
                )
            }
        )
    }

    private fun buildLaunchIntent(packageName: String): Intent? {
        val pm = appContext.packageManager
        val resolvedComponent = resolveLauncherComponent(pm, packageName)
        if (resolvedComponent != null) {
            return Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                component = resolvedComponent
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            }
        }

        val fallback = runCatching { pm.getLaunchIntentForPackage(packageName) }.getOrNull()
        return fallback?.apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
        }
    }

    private fun resolveLauncherComponent(pm: PackageManager, packageName: String): ComponentName? {
        return runCatching {
            val queryIntent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                setPackage(packageName)
            }
            val matches = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.queryIntentActivities(queryIntent, PackageManager.ResolveInfoFlags.of(0L))
            } else {
                @Suppress("DEPRECATION")
                pm.queryIntentActivities(queryIntent, 0)
            }
            val info = matches.firstOrNull()?.activityInfo ?: return@runCatching null
            ComponentName(info.packageName, info.name)
        }.getOrNull()
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/BootReceiver.kt"
package com.advancelauncher.app.service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.advancelauncher.app.data.RotationPreferences

class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_BOOT_COMPLETED) return

        runCatching {
            RotationPreferences(context).syncBootCountOnBootCompleted()
            RotationStateHolder.setFloatingPermanent(false)
            RotationStateHolder.setFloatingOverlayVisible(false)
        }
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/FloatingOverlayManager.kt"
package com.advancelauncher.app.service

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.provider.Settings
import android.text.TextUtils
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.Button
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.compose.ui.graphics.toArgb
import com.advancelauncher.app.data.RotationPreferences
import com.advancelauncher.app.model.RotationState
import com.advancelauncher.app.model.RotationStatus
import com.advancelauncher.app.model.formatElapsedDuration
import com.advancelauncher.app.ui.AnimeThemeStorage
import kotlin.math.abs

class FloatingOverlayManager(
    context: Context,
    private val preferences: RotationPreferences,
    private val onStartClick: () -> Unit,
    private val onPauseResumeClick: () -> Unit,
    private val onStopClick: () -> Unit,
    private val onCloseClick: () -> Unit
) {
    private val appContext = context.applicationContext
    private val windowManager =
        appContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    private var rootView: LinearLayout? = null
    private var layoutParams: WindowManager.LayoutParams? = null
    private var isAttached: Boolean = false
    private var isCollapsed: Boolean = preferences.isOverlayCollapsed()

    private var rootBackground: CyberChamferDrawable? = null
    private var metricsBackground: CyberChamferDrawable? = null
    private var accentTopBar: View? = null
    private var logoView: ImageView? = null
    private var brandTextView: TextView? = null
    private var permanentTextView: TextView? = null
    private var headerStatusView: TextView? = null
    private var collapseButtonView: TextView? = null
    private var closeButtonView: TextView? = null
    private var bodyContainer: LinearLayout? = null
    private var activeAppView: TextView? = null
    private var nextAppView: TextView? = null
    private var progressView: TextView? = null
    private var elapsedView: TextView? = null
    private var startButton: Button? = null
    private var pauseResumeButton: Button? = null
    private var stopButton: Button? = null

    fun showOrUpdate(state: RotationState) {
        if (!Settings.canDrawOverlays(appContext)) {
            hide()
            return
        }
        if (!isAttached || rootView == null) {
            createAndAttach()
        }
        renderState(state)
    }

    fun hide() {
        val view = rootView
        if (view != null && isAttached) {
            runCatching { windowManager.removeViewImmediate(view) }
        }
        rootView = null
        layoutParams = null
        isAttached = false
        RotationStateHolder.setFloatingOverlayVisible(false)
    }

    fun isShowing(): Boolean = isAttached && rootView != null

    @SuppressLint("ClickableViewAccessibility")
    private fun createAndAttach() {
        val theme = AnimeThemeStorage.loadTheme(appContext)
        val density = appContext.resources.displayMetrics.density
        val panelWidthPx = (272 * density).toInt()
        val defaultX = (16 * density).toInt()
        val defaultY = (110 * density).toInt()
        val (savedX, savedY) = preferences.loadOverlayPosition(defaultX, defaultY)

        val panelBg = CyberChamferDrawable(
            fillColor = theme.card.toArgb(),
            strokeColor = theme.accent.toArgb(),
            strokeWidthPx = (1.2f * density),
            chamferPx = 10f * density
        )
        rootBackground = panelBg

        val root = LinearLayout(appContext).apply {
            orientation = LinearLayout.VERTICAL
            background = panelBg
            elevation = 10 * density
            val padH = (10 * density).toInt()
            val padV = (9 * density).toInt()
            setPadding(padH, padV, padH, padV)
        }

        val topAccent = View(appContext).apply {
            setBackgroundColor(theme.accent.toArgb())
        }
        accentTopBar = topAccent
        root.addView(
            topAccent,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                (2 * density).toInt().coerceAtLeast(2)
            ).apply {
                bottomMargin = (7 * density).toInt()
            }
        )

        val headerRow = LinearLayout(appContext).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val avatarView = ImageView(appContext).apply {
            setImageResource(theme.avatarResId)
            scaleType = ImageView.ScaleType.CENTER_CROP
            background = CyberChamferDrawable(
                fillColor = theme.surfaceInner.toArgb(),
                strokeColor = theme.accent.toArgb(),
                strokeWidthPx = 1f * density,
                chamferPx = 5f * density
            )
            val pad = (1 * density).toInt()
            setPadding(pad, pad, pad, pad)
        }
        logoView = avatarView
        val logoSize = (26 * density).toInt()
        headerRow.addView(
            avatarView,
            LinearLayout.LayoutParams(logoSize, logoSize).apply {
                marginEnd = (8 * density).toInt()
            }
        )

        val titleColumn = LinearLayout(appContext).apply {
            orientation = LinearLayout.VERTICAL
        }

        val topTitleLine = LinearLayout(appContext).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val brandText = TextView(appContext).apply {
            text = "Master v1"
            setTextColor(theme.textPrimary.toArgb())
            textSize = 12.5f
            setTypeface(typeface, Typeface.BOLD)
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        brandTextView = brandText
        topTitleLine.addView(brandText)

        val permanentLabel = TextView(appContext).apply {
            text = "· Permanen"
            setTextColor(theme.accent.toArgb())
            textSize = 10.5f
            setTypeface(typeface, Typeface.BOLD)
            maxLines = 1
            visibility = View.GONE
        }
        permanentTextView = permanentLabel
        topTitleLine.addView(
            permanentLabel,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                marginStart = (5 * density).toInt()
            }
        )

        val statusSummary = TextView(appContext).apply {
            text = "Putaran 1/2 · Siap"
            setTextColor(Color.parseColor("#94A3B8"))
            textSize = 10.5f
            typeface = Typeface.MONOSPACE
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        headerStatusView = statusSummary

        titleColumn.addView(topTitleLine)
        titleColumn.addView(statusSummary)

        headerRow.addView(
            titleColumn,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        )

        val collapseBtn = TextView(appContext).apply {
            text = if (isCollapsed) "Buka" else "Lipat"
            setTextColor(Color.parseColor("#F1F5F9"))
            textSize = 10.5f
            setTypeface(typeface, Typeface.BOLD)
            gravity = Gravity.CENTER
            val pH = (8 * density).toInt()
            val pV = (4 * density).toInt()
            setPadding(pH, pV, pH, pV)
            background = CyberChamferDrawable(
                fillColor = theme.surfaceInner.toArgb(),
                strokeColor = theme.border.toArgb(),
                strokeWidthPx = 1f * density,
                chamferPx = 5f * density
            )
            setOnClickListener {
                isCollapsed = !isCollapsed
                preferences.setOverlayCollapsed(isCollapsed)
                updateCollapsedUi()
            }
        }
        collapseButtonView = collapseBtn
        headerRow.addView(
            collapseBtn,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                marginStart = (4 * density).toInt()
            }
        )

        val closeBtn = TextView(appContext).apply {
            text = "Tutup"
            setTextColor(Color.parseColor("#FCA5A5"))
            textSize = 10.5f
            setTypeface(typeface, Typeface.BOLD)
            gravity = Gravity.CENTER
            val pH = (8 * density).toInt()
            val pV = (4 * density).toInt()
            setPadding(pH, pV, pH, pV)
            background = CyberChamferDrawable(
                fillColor = Color.parseColor("#2A1215"),
                strokeColor = Color.parseColor("#7F1D1D"),
                strokeWidthPx = 1f * density,
                chamferPx = 5f * density
            )
            setOnClickListener { onCloseClick() }
        }
        closeButtonView = closeBtn
        headerRow.addView(
            closeBtn,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                marginStart = (4 * density).toInt()
            }
        )

        root.addView(headerRow)

        val body = LinearLayout(appContext).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(0, (8 * density).toInt(), 0, 0)
        }
        bodyContainer = body

        val metricsBg = CyberChamferDrawable(
            fillColor = theme.surfaceInner.toArgb(),
            strokeColor = theme.border.toArgb(),
            strokeWidthPx = 1f * density,
            chamferPx = 6f * density
        )
        metricsBackground = metricsBg

        val metricsBox = LinearLayout(appContext).apply {
            orientation = LinearLayout.VERTICAL
            background = metricsBg
            val padH = (8 * density).toInt()
            val padV = (6 * density).toInt()
            setPadding(padH, padV, padH, padV)
        }

        val rowApps = LinearLayout(appContext).apply {
            orientation = LinearLayout.HORIZONTAL
        }
        val activeLabel = buildMetricCell(isMono = false)
        val nextLabel = buildMetricCell(isMono = false)
        activeAppView = activeLabel
        nextAppView = nextLabel
        rowApps.addView(
            activeLabel,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginEnd = (6 * density).toInt()
            }
        )
        rowApps.addView(
            nextLabel,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        )

        val rowStats = LinearLayout(appContext).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, (3 * density).toInt(), 0, 0)
        }
        val progressLabel = buildMetricCell(isMono = true)
        val elapsedLabel = buildMetricCell(isMono = true)
        progressView = progressLabel
        elapsedView = elapsedLabel
        rowStats.addView(
            progressLabel,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginEnd = (6 * density).toInt()
            }
        )
        rowStats.addView(
            elapsedLabel,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        )

        metricsBox.addView(rowApps)
        metricsBox.addView(rowStats)
        body.addView(metricsBox)

        val controlsRow = LinearLayout(appContext).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, (7 * density).toInt(), 0, 0)
        }

        val btnStart = buildControlButton("START") { onStartClick() }
        val btnPause = buildControlButton("PAUSE") { onPauseResumeClick() }
        val btnStop = buildControlButton("STOP") { onStopClick() }

        startButton = btnStart
        pauseResumeButton = btnPause
        stopButton = btnStop

        val btnHeight = (36 * density).toInt()
        controlsRow.addView(
            btnStart,
            LinearLayout.LayoutParams(0, btnHeight, 1f).apply {
                marginEnd = (5 * density).toInt()
            }
        )
        controlsRow.addView(
            btnPause,
            LinearLayout.LayoutParams(0, btnHeight, 1f).apply {
                marginEnd = (5 * density).toInt()
            }
        )
        controlsRow.addView(
            btnStop,
            LinearLayout.LayoutParams(0, btnHeight, 1f)
        )

        body.addView(controlsRow)
        root.addView(body)

        val params = WindowManager.LayoutParams(
            panelWidthPx,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            val clamped = clampPosition(savedX, savedY, panelWidthPx, density)
            x = clamped.first
            y = clamped.second
        }

        val touchSlop = ViewConfiguration.get(appContext).scaledTouchSlop
        var initialX = 0
        var initialY = 0
        var initialTouchX = 0f
        var initialTouchY = 0f
        var dragging = false

        headerRow.setOnTouchListener { _, event ->
            val lp = layoutParams ?: return@setOnTouchListener false
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    initialX = lp.x
                    initialY = lp.y
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    dragging = false
                    false
                }

                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - initialTouchX).toInt()
                    val dy = (event.rawY - initialTouchY).toInt()
                    if (!dragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) {
                        dragging = true
                    }
                    if (dragging) {
                        val clamped = clampPosition(
                            initialX + dx,
                            initialY + dy,
                            panelWidthPx,
                            density
                        )
                        lp.x = clamped.first
                        lp.y = clamped.second
                        runCatching { windowManager.updateViewLayout(root, lp) }
                        true
                    } else {
                        false
                    }
                }

                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (dragging) {
                        preferences.saveOverlayPosition(lp.x, lp.y)
                        dragging = false
                        true
                    } else {
                        false
                    }
                }

                else -> false
            }
        }

        val attached = runCatching {
            windowManager.addView(root, params)
            true
        }.getOrDefault(false)

        if (attached) {
            rootView = root
            layoutParams = params
            isAttached = true
            updateCollapsedUi()
            RotationStateHolder.setFloatingOverlayVisible(true)
        }
    }

    private fun renderState(state: RotationState) {
        val theme = AnimeThemeStorage.loadTheme(appContext)
        val density = appContext.resources.displayMetrics.density
        val accentArgb = theme.accent.toArgb()
        val surfaceInnerArgb = theme.surfaceInner.toArgb()
        val borderArgb = theme.border.toArgb()
        val textPrimaryArgb = theme.textPrimary.toArgb()
        val textSecondaryArgb = theme.textSecondary.toArgb()

        rootBackground?.updateColors(theme.card.toArgb(), accentArgb)
        metricsBackground?.updateColors(surfaceInnerArgb, borderArgb)
        accentTopBar?.setBackgroundColor(accentArgb)
        logoView?.apply {
            setImageResource(theme.avatarResId)
            background = CyberChamferDrawable(
                fillColor = surfaceInnerArgb,
                strokeColor = accentArgb,
                strokeWidthPx = 1f * density,
                chamferPx = 5f * density
            )
        }
        brandTextView?.setTextColor(textPrimaryArgb)
        headerStatusView?.setTextColor(textSecondaryArgb)
        collapseButtonView?.apply {
            setTextColor(textPrimaryArgb)
            background = CyberChamferDrawable(
                fillColor = surfaceInnerArgb,
                strokeColor = borderArgb,
                strokeWidthPx = 1f * density,
                chamferPx = 5f * density
            )
        }
        closeButtonView?.apply {
            if (theme.isLight) {
                setTextColor(Color.parseColor("#DC2626"))
                background = CyberChamferDrawable(
                    fillColor = Color.parseColor("#FEE2E2"),
                    strokeColor = Color.parseColor("#FCA5A5"),
                    strokeWidthPx = 1f * density,
                    chamferPx = 5f * density
                )
            } else {
                setTextColor(Color.parseColor("#FCA5A5"))
                background = CyberChamferDrawable(
                    fillColor = Color.parseColor("#2A1215"),
                    strokeColor = Color.parseColor("#7F1D1D"),
                    strokeWidthPx = 1f * density,
                    chamferPx = 5f * density
                )
            }
        }

        permanentTextView?.apply {
            visibility = if (state.isFloatingPermanent) View.VISIBLE else View.GONE
            setTextColor(accentArgb)
        }

        closeButtonView?.visibility = if (state.isFloatingPermanent) View.GONE else View.VISIBLE

        val statusTail = if (state.status.isActive) {
            "${state.remainingSeconds} dtk"
        } else {
            state.status.label
        }
        headerStatusView?.text = "Putaran ${state.currentRound}/2 · $statusTail"

        activeAppView?.apply {
            text = "Aktif: ${state.activeAppName}"
            setTextColor(textPrimaryArgb)
        }
        nextAppView?.apply {
            text = "Lanjut: ${state.nextAppLabel}"
            setTextColor(textPrimaryArgb)
        }
        progressView?.apply {
            text = "Progres: ${state.completedAppsInRound}/${state.totalSelectedApps}"
            setTextColor(textSecondaryArgb)
        }
        elapsedView?.apply {
            text = "Durasi: ${formatElapsedDuration(state.elapsedSeconds)}"
            setTextColor(textSecondaryArgb)
        }

        val isRunning = state.status == RotationStatus.RUNNING
        val isPaused = state.status == RotationStatus.PAUSED
        val isActive = state.status.isActive

        val startEnabled = !isActive && state.totalSelectedApps > 0
        applyControlStyle(
            button = startButton,
            enabled = startEnabled,
            activeFill = Color.parseColor("#16A34A"),
            activeBorder = Color.parseColor("#22C55E"),
            disabledFill = surfaceInnerArgb,
            disabledBorder = borderArgb,
            disabledText = textSecondaryArgb,
            density = density
        )

        val pauseEnabled = isRunning || isPaused
        pauseResumeButton?.text = if (isPaused) "RESUME" else "PAUSE"
        applyControlStyle(
            button = pauseResumeButton,
            enabled = pauseEnabled,
            activeFill = Color.parseColor("#D97706"),
            activeBorder = Color.parseColor("#F59E0B"),
            disabledFill = surfaceInnerArgb,
            disabledBorder = borderArgb,
            disabledText = textSecondaryArgb,
            density = density
        )

        applyControlStyle(
            button = stopButton,
            enabled = isActive,
            activeFill = Color.parseColor("#DC2626"),
            activeBorder = Color.parseColor("#EF4444"),
            disabledFill = surfaceInnerArgb,
            disabledBorder = borderArgb,
            disabledText = textSecondaryArgb,
            density = density
        )

        updateCollapsedUi()
    }

    private fun applyControlStyle(
        button: Button?,
        enabled: Boolean,
        activeFill: Int,
        activeBorder: Int,
        disabledFill: Int,
        disabledBorder: Int,
        disabledText: Int,
        density: Float
    ) {
        button?.apply {
            isEnabled = enabled
            setTextColor(if (enabled) Color.WHITE else disabledText)
            background = CyberChamferDrawable(
                fillColor = if (enabled) activeFill else disabledFill,
                strokeColor = if (enabled) activeBorder else disabledBorder,
                strokeWidthPx = 1f * density,
                chamferPx = 6f * density
            )
        }
    }

    private fun updateCollapsedUi() {
        bodyContainer?.visibility = if (isCollapsed) View.GONE else View.VISIBLE
        collapseButtonView?.text = if (isCollapsed) "Buka" else "Lipat"
    }

    private fun clampPosition(
        rawX: Int,
        rawY: Int,
        panelWidthPx: Int,
        density: Float
    ): Pair<Int, Int> {
        val metrics = appContext.resources.displayMetrics
        val minVisiblePx = (56 * density).toInt()
        val minX = -(panelWidthPx - minVisiblePx)
        val maxX = (metrics.widthPixels - minVisiblePx).coerceAtLeast(minX)
        val minY = (24 * density).toInt()
        val maxY = (metrics.heightPixels - minVisiblePx).coerceAtLeast(minY)
        return rawX.coerceIn(minX, maxX) to rawY.coerceIn(minY, maxY)
    }

    private fun buildMetricCell(isMono: Boolean): TextView {
        return TextView(appContext).apply {
            setTextColor(Color.parseColor("#CBD5E1"))
            textSize = 10.5f
            if (isMono) {
                typeface = Typeface.MONOSPACE
            }
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
    }

    private fun buildControlButton(
        label: String,
        onClick: () -> Unit
    ): Button {
        return Button(appContext).apply {
            text = label
            setTextColor(Color.WHITE)
            textSize = 10.5f
            isAllCaps = false
            setTypeface(typeface, Typeface.BOLD)
            setPadding(0, 0, 0, 0)
            minHeight = 0
            minimumHeight = 0
            setOnClickListener { onClick() }
        }
    }

    private class CyberChamferDrawable(
        private var fillColor: Int,
        private var strokeColor: Int,
        private val strokeWidthPx: Float,
        private val chamferPx: Float
    ) : Drawable() {

        private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = fillColor
        }
        private val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = strokeWidthPx
            color = strokeColor
        }
        private val path = Path()

        fun updateColors(newFill: Int, newStroke: Int) {
            fillColor = newFill
            strokeColor = newStroke
            fillPaint.color = newFill
            strokePaint.color = newStroke
            invalidateSelf()
        }

        override fun draw(canvas: Canvas) {
            val b = bounds
            val inset = strokeWidthPx / 2f
            val left = b.left + inset
            val top = b.top + inset
            val right = b.right - inset
            val bottom = b.bottom - inset
            val cut = chamferPx.coerceAtMost(((right - left).coerceAtMost(bottom - top)) / 3f)

            path.reset()
            path.moveTo(left + cut, top)
            path.lineTo(right, top)
            path.lineTo(right, bottom - cut)
            path.lineTo(right - cut, bottom)
            path.lineTo(left, bottom)
            path.lineTo(left, top + cut)
            path.close()

            canvas.drawPath(path, fillPaint)
            canvas.drawPath(path, strokePaint)
        }

        override fun setAlpha(alpha: Int) {
            fillPaint.alpha = alpha
            strokePaint.alpha = alpha
        }

        override fun setColorFilter(colorFilter: ColorFilter?) {
            fillPaint.colorFilter = colorFilter
            strokePaint.colorFilter = colorFilter
        }

        @Deprecated("Deprecated in Java")
        override fun getOpacity(): Int = PixelFormat.TRANSLUCENT
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/LauncherAccessibilityService.kt"
package com.advancelauncher.app.service

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent

class LauncherAccessibilityService : AccessibilityService() {

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Sengaja dikosongkan: layanan ini tidak membaca isi layar.
    }

    override fun onInterrupt() {
        // Tidak ada aksi interupsi khusus.
    }

    override fun onUnbind(intent: Intent?): Boolean {
        instance = null
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }

    companion object {
        @Volatile
        var instance: LauncherAccessibilityService? = null
            private set
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/RotationForegroundService.kt"
package com.advancelauncher.app.service

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.advancelauncher.app.MainActivity
import com.advancelauncher.app.R
import com.advancelauncher.app.data.DeviceInfoRepository
import com.advancelauncher.app.data.RotationPreferences
import com.advancelauncher.app.model.RotationLimits
import com.advancelauncher.app.model.RotationState
import com.advancelauncher.app.model.RotationStatus
import com.advancelauncher.app.model.formatElapsedDuration
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

class RotationForegroundService : Service() {

    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    private lateinit var preferences: RotationPreferences
    private lateinit var appSwitcher: AppSwitcher
    private lateinit var deviceInfoRepository: DeviceInfoRepository
    private lateinit var overlayManager: FloatingOverlayManager

    private var rotationJob: Job? = null
    private var wakeLock: PowerManager.WakeLock? = null

    @Volatile
    private var isPaused: Boolean = false

    override fun onCreate() {
        super.onCreate()
        preferences = RotationPreferences(this)
        appSwitcher = AppSwitcher(this)
        deviceInfoRepository = DeviceInfoRepository(this)
        overlayManager = FloatingOverlayManager(
            context = this,
            preferences = preferences,
            onStartClick = { start(this) },
            onPauseResumeClick = { pauseOrResume(this) },
            onStopClick = { stop(this) },
            onCloseClick = { hideOverlay(this) }
        )
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action ?: ACTION_REFRESH_OVERLAY_MODE
        when (action) {
            ACTION_START -> handleStart()
            ACTION_PAUSE_RESUME -> handlePauseResume()
            ACTION_STOP -> handleStopByUser()
            ACTION_SHOW_OVERLAY -> handleShowOverlay()
            ACTION_HIDE_OVERLAY -> handleHideOverlay()
            ACTION_ENSURE_PERMANENT_UI -> handleEnsurePermanentUi()
            ACTION_REFRESH_OVERLAY_MODE -> handleRefreshOverlayMode()
        }
        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        val config = preferences.loadConfig()
        if (config.isFloatingPermanent && Settings.canDrawOverlays(this)) {
            ensurePermanentUi(this)
        }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        rotationJob?.cancel()
        releaseWakeLock()
        overlayManager.hide()
        serviceScope.cancel()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun handleStart() {
        if (rotationJob?.isActive == true) return

        val config = preferences.loadConfig()
        RotationStateHolder.syncConfigSummary(config.apps.size, config.isFloatingPermanent)

        if (config.apps.isEmpty()) {
            RotationStateHolder.markStopped(
                errorMessage = "Pilih minimal 1 aplikasi sebelum memulai.",
                totalSelectedApps = 0
            )
            syncOverlayAndNotification(config.isFloatingPermanent)
            if (!config.isFloatingPermanent && !overlayManager.isShowing()) {
                stopForegroundCompat()
                stopSelf()
            }
            return
        }

        isPaused = false
        acquireWakeLock()
        promoteToForeground(RotationStateHolder.state.value)

        val shouldShowOverlay = Settings.canDrawOverlays(this) &&
            (config.isFloatingPermanent || RotationStateHolder.state.value.isFloatingOverlayVisible || overlayManager.isShowing())
        if (shouldShowOverlay) {
            overlayManager.showOrUpdate(RotationStateHolder.state.value)
        }

        rotationJob = serviceScope.launch {
            var elapsedSeconds = 0
            try {
                val totalApps = config.apps.size
                for (round in 1..RotationLimits.MAX_ROUNDS) {
                    val roundDuration = if (round == 1) {
                        config.round1DurationSec
                    } else {
                        config.round2DurationSec
                    }.coerceIn(RotationLimits.MIN_DURATION_SEC, RotationLimits.MAX_DURATION_SEC)

                    var completedInRound = 0
                    RotationStateHolder.updateCompletedInRound(completedInRound)

                    for ((index, entry) in config.apps.withIndex()) {
                        val nextLabel = when {
                            index + 1 < totalApps -> config.apps[index + 1].appName
                            round == 1 -> "${config.apps.first().appName} (Putaran 2)"
                            else -> "Selesai (Akhir Putaran 2)"
                        }

                        val availBefore = deviceInfoRepository.readAvailableMemoryBytes()
                        val launchResult = appSwitcher.openApp(entry.packageName, entry.appName)

                        val initialRamText = deviceInfoRepository.readActiveAppRam(
                            entry.packageName,
                            RotationStateHolder.ramEstimatesBytes.value
                        )

                        RotationStateHolder.setRunningApp(
                            round = round,
                            remainingSeconds = roundDuration,
                            elapsedSeconds = elapsedSeconds,
                            totalSelectedApps = totalApps,
                            currentAppInRound = index + 1,
                            completedAppsInRound = completedInRound,
                            activeAppName = entry.appName,
                            activePackageName = entry.packageName,
                            nextAppLabel = nextLabel,
                            activeAppRamEstimate = initialRamText
                        )

                        launchResult.onFailure { err ->
                            RotationStateHolder.setError(err.message)
                        }

                        var remaining = roundDuration
                        var ramSampledForApp = false
                        updatePersistentNotificationAndOverlay()

                        while (remaining > 0 && isActive) {
                            if (isPaused) {
                                RotationStateHolder.updateCountdown(
                                    status = RotationStatus.PAUSED,
                                    remainingSeconds = remaining,
                                    elapsedSeconds = elapsedSeconds
                                )
                                updatePersistentNotificationAndOverlay()
                                delay(250L)
                                continue
                            }

                            delay(1000L)
                            if (isPaused) continue

                            remaining -= 1
                            elapsedSeconds += 1

                            if (!ramSampledForApp) {
                                ramSampledForApp = true
                                val availAfter = deviceInfoRepository.readAvailableMemoryBytes()
                                if (availBefore > availAfter && availAfter > 0L) {
                                    RotationStateHolder.recordRamEstimate(
                                        entry.packageName,
                                        availBefore - availAfter
                                    )
                                }
                            }

                            val ramText = deviceInfoRepository.readActiveAppRam(
                                entry.packageName,
                                RotationStateHolder.ramEstimatesBytes.value
                            )

                            RotationStateHolder.updateCountdown(
                                status = RotationStatus.RUNNING,
                                remainingSeconds = remaining,
                                elapsedSeconds = elapsedSeconds,
                                activeAppRamEstimate = ramText
                            )
                            updatePersistentNotificationAndOverlay()
                        }

                        completedInRound = index + 1
                        RotationStateHolder.updateCompletedInRound(completedInRound)
                        updatePersistentNotificationAndOverlay()
                    }
                }

                RotationStateHolder.markCompleted(
                    elapsedSeconds = elapsedSeconds,
                    totalSelectedApps = config.apps.size
                )
                postSummaryNotification(
                    title = "Master v1 · Selesai",
                    body = "Putaran 1 & 2 selesai dalam ${formatElapsedDuration(elapsedSeconds)}."
                )
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (err: Throwable) {
                val message = "Kesalahan rotasi: ${err.localizedMessage ?: "tidak diketahui"}"
                RotationStateHolder.markStopped(
                    errorMessage = message,
                    totalSelectedApps = config.apps.size
                )
                postSummaryNotification(
                    title = "Master v1 · Dihentikan",
                    body = message
                )
            } finally {
                isPaused = false
                releaseWakeLock()
                val latestConfig = preferences.loadConfig()
                syncOverlayAndNotification(latestConfig.isFloatingPermanent)
                if (!latestConfig.isFloatingPermanent && !overlayManager.isShowing()) {
                    stopForegroundCompat()
                }
            }
        }
    }

    private fun handlePauseResume() {
        val currentStatus = RotationStateHolder.state.value.status
        if (!currentStatus.isActive) return
        isPaused = !isPaused
        val targetStatus = if (isPaused) RotationStatus.PAUSED else RotationStatus.RUNNING
        val currentState = RotationStateHolder.state.value
        RotationStateHolder.updateCountdown(
            status = targetStatus,
            remainingSeconds = currentState.remainingSeconds,
            elapsedSeconds = currentState.elapsedSeconds
        )
        updatePersistentNotificationAndOverlay()
    }

    private fun handleStopByUser() {
        isPaused = false
        rotationJob?.cancel()
        rotationJob = null
        releaseWakeLock()
        val config = preferences.loadConfig()
        RotationStateHolder.markStopped(
            errorMessage = null,
            totalSelectedApps = config.apps.size
        )
        syncOverlayAndNotification(config.isFloatingPermanent)
        if (!config.isFloatingPermanent && !overlayManager.isShowing()) {
            stopForegroundCompat()
            stopSelf()
        }
    }

    private fun handleShowOverlay() {
        val config = preferences.loadConfig()
        RotationStateHolder.syncConfigSummary(config.apps.size, config.isFloatingPermanent)
        if (!Settings.canDrawOverlays(this)) {
            RotationStateHolder.setError("Izin Tampil di atas aplikasi lain belum diaktifkan.")
            if (rotationJob?.isActive != true) {
                stopForegroundCompat()
                stopSelf()
            }
            return
        }
        promoteToForeground(RotationStateHolder.state.value)
        overlayManager.showOrUpdate(RotationStateHolder.state.value)
        updatePersistentNotification()
    }

    private fun handleHideOverlay() {
        val config = preferences.loadConfig()
        if (config.isFloatingPermanent) {
            handleRefreshOverlayMode()
            return
        }
        overlayManager.hide()
        if (rotationJob?.isActive != true) {
            stopForegroundCompat()
            stopSelf()
        } else {
            updatePersistentNotification()
        }
    }

    private fun handleEnsurePermanentUi() {
        val config = preferences.loadConfig()
        RotationStateHolder.syncConfigSummary(config.apps.size, config.isFloatingPermanent)
        if (config.isFloatingPermanent && Settings.canDrawOverlays(this)) {
            promoteToForeground(RotationStateHolder.state.value)
            overlayManager.showOrUpdate(RotationStateHolder.state.value)
            updatePersistentNotification()
        } else if (rotationJob?.isActive != true) {
            overlayManager.hide()
            stopForegroundCompat()
            stopSelf()
        }
    }

    private fun handleRefreshOverlayMode() {
        val config = preferences.loadConfig()
        RotationStateHolder.syncConfigSummary(config.apps.size, config.isFloatingPermanent)
        if (config.isFloatingPermanent && Settings.canDrawOverlays(this)) {
            promoteToForeground(RotationStateHolder.state.value)
            overlayManager.showOrUpdate(RotationStateHolder.state.value)
            updatePersistentNotification()
        } else {
            if (overlayManager.isShowing()) {
                overlayManager.showOrUpdate(RotationStateHolder.state.value)
                updatePersistentNotification()
            } else if (rotationJob?.isActive != true) {
                stopForegroundCompat()
                stopSelf()
            }
        }
    }

    private fun syncOverlayAndNotification(isPermanent: Boolean) {
        val state = RotationStateHolder.state.value
        if (Settings.canDrawOverlays(this) && (isPermanent || overlayManager.isShowing())) {
            overlayManager.showOrUpdate(state)
            updatePersistentNotification()
        } else {
            overlayManager.hide()
            if (state.status.isActive) {
                updatePersistentNotification()
            }
        }
    }

    private fun updatePersistentNotificationAndOverlay() {
        val state = RotationStateHolder.state.value
        if (overlayManager.isShowing() || (state.isFloatingPermanent && Settings.canDrawOverlays(this))) {
            overlayManager.showOrUpdate(state)
        }
        updatePersistentNotification()
    }

    private fun promoteToForeground(state: RotationState) {
        val notification = buildPersistentNotification(state)
        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        }
    }

    private fun updatePersistentNotification() {
        if (!hasNotificationPermission()) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        runCatching {
            manager.notify(NOTIFICATION_ID, buildPersistentNotification(RotationStateHolder.state.value))
        }
    }

    private fun postSummaryNotification(title: String, body: String) {
        if (!hasNotificationPermission()) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val openAppIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setSilent(true)
            .setContentIntent(openAppIntent)
            .build()
        runCatching { manager.notify(SUMMARY_NOTIFICATION_ID, notification) }
    }

    private fun buildPersistentNotification(state: RotationState): Notification {
        val openAppIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val title =
            "Putaran ${state.currentRound}/2 · ${state.status.label} · ${state.remainingSeconds} dtk · Total ${formatElapsedDuration(state.elapsedSeconds)}"

        val line1 = "Aktif: ${state.activeAppName}"
        val line2 = "Berikutnya: ${state.nextAppLabel}"
        val permanentSuffix = if (state.isFloatingPermanent) " · UI Permanen" else ""
        val line3 = "Selesai Putaran: ${state.completedAppsInRound}/${state.totalSelectedApps}$permanentSuffix"

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText("$line1 · $line2")
            .setStyle(
                NotificationCompat.InboxStyle()
                    .addLine(line1)
                    .addLine(line2)
                    .addLine(line3)
            )
            .setOngoing(true)
            .setSilent(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openAppIntent)

        if (state.status.isActive) {
            val pauseLabel = if (state.status == RotationStatus.PAUSED) "RESUME" else "PAUSE"
            builder.addAction(0, pauseLabel, buildServicePendingIntent(ACTION_PAUSE_RESUME, 11))
            builder.addAction(0, "STOP", buildServicePendingIntent(ACTION_STOP, 12))
        } else {
            builder.addAction(0, "START", buildServicePendingIntent(ACTION_START, 13))
            if (!state.isFloatingPermanent) {
                builder.addAction(0, "TUTUP", buildServicePendingIntent(ACTION_HIDE_OVERLAY, 14))
            }
        }

        return builder.build()
    }

    private fun buildServicePendingIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, RotationForegroundService::class.java).apply {
            this.action = action
        }
        return PendingIntent.getService(
            this,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun createNotificationChannel() {
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Rotasi Master v1",
            NotificationManager.IMPORTANCE_LOW
        ).apply {
            description = "Status rotasi 2 putaran dan kontrol cepat Master v1"
            setSound(null, null)
            enableVibration(false)
        }
        runCatching { manager.createNotificationChannel(channel) }
    }

    private fun hasNotificationPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    private fun acquireWakeLock() {
        if (wakeLock?.isHeld == true) return
        runCatching {
            val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return
            wakeLock = powerManager.newWakeLock(
                PowerManager.PARTIAL_WAKE_LOCK,
                "MasterV1::RotationWakeLock"
            ).apply {
                setReferenceCounted(false)
                acquire(2 * 60 * 60 * 1000L)
            }
        }
    }

    private fun releaseWakeLock() {
        runCatching {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        }
        wakeLock = null
    }

    private fun stopForegroundCompat() {
        runCatching {
            stopForeground(STOP_FOREGROUND_REMOVE)
        }
    }

    companion object {
        const val CHANNEL_ID = "joestar_rotation_channel"
        const val NOTIFICATION_ID = 1001
        const val SUMMARY_NOTIFICATION_ID = 1002

        const val ACTION_START = "com.advancelauncher.app.action.START"
        const val ACTION_PAUSE_RESUME = "com.advancelauncher.app.action.PAUSE_RESUME"
        const val ACTION_STOP = "com.advancelauncher.app.action.STOP"
        const val ACTION_SHOW_OVERLAY = "com.advancelauncher.app.action.SHOW_OVERLAY"
        const val ACTION_HIDE_OVERLAY = "com.advancelauncher.app.action.HIDE_OVERLAY"
        const val ACTION_ENSURE_PERMANENT_UI = "com.advancelauncher.app.action.ENSURE_PERMANENT_UI"
        const val ACTION_REFRESH_OVERLAY_MODE = "com.advancelauncher.app.action.REFRESH_OVERLAY_MODE"

        fun start(context: Context) = sendAction(context, ACTION_START)
        fun pauseOrResume(context: Context) = sendAction(context, ACTION_PAUSE_RESUME)
        fun stop(context: Context) = sendAction(context, ACTION_STOP)
        fun showOverlay(context: Context) = sendAction(context, ACTION_SHOW_OVERLAY)
        fun hideOverlay(context: Context) = sendAction(context, ACTION_HIDE_OVERLAY)
        fun ensurePermanentUi(context: Context) = sendAction(context, ACTION_ENSURE_PERMANENT_UI)
        fun refreshOverlayMode(context: Context) = sendAction(context, ACTION_REFRESH_OVERLAY_MODE)

        private fun sendAction(context: Context, action: String) {
            runCatching {
                val intent = Intent(context.applicationContext, RotationForegroundService::class.java).apply {
                    this.action = action
                }
                ContextCompat.startForegroundService(context.applicationContext, intent)
            }
        }
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/service"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/service/RotationStateHolder.kt"
package com.advancelauncher.app.service

import com.advancelauncher.app.model.RotationState
import com.advancelauncher.app.model.RotationStatus
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

object RotationStateHolder {

    private val _state = MutableStateFlow(RotationState())
    val state: StateFlow<RotationState> = _state.asStateFlow()

    private val _ramEstimatesBytes = MutableStateFlow<Map<String, Long>>(emptyMap())
    val ramEstimatesBytes: StateFlow<Map<String, Long>> = _ramEstimatesBytes.asStateFlow()

    fun setRunningApp(
        round: Int,
        remainingSeconds: Int,
        elapsedSeconds: Int,
        totalSelectedApps: Int,
        currentAppInRound: Int,
        completedAppsInRound: Int,
        activeAppName: String,
        activePackageName: String,
        nextAppLabel: String,
        activeAppRamEstimate: String
    ) {
        _state.update { current ->
            current.copy(
                status = RotationStatus.RUNNING,
                currentRound = round,
                remainingSeconds = remainingSeconds,
                elapsedSeconds = elapsedSeconds,
                totalSelectedApps = totalSelectedApps,
                currentAppInRound = currentAppInRound,
                completedAppsInRound = completedAppsInRound,
                activeAppName = activeAppName,
                activePackageName = activePackageName,
                nextAppLabel = nextAppLabel,
                lastError = null,
                activeAppRamEstimate = activeAppRamEstimate
            )
        }
    }

    fun updateCountdown(
        status: RotationStatus,
        remainingSeconds: Int,
        elapsedSeconds: Int,
        activeAppRamEstimate: String? = null
    ) {
        _state.update { current ->
            current.copy(
                status = status,
                remainingSeconds = remainingSeconds,
                elapsedSeconds = elapsedSeconds,
                activeAppRamEstimate = activeAppRamEstimate ?: current.activeAppRamEstimate
            )
        }
    }

    fun updateCompletedInRound(completedAppsInRound: Int) {
        _state.update { current ->
            current.copy(completedAppsInRound = completedAppsInRound)
        }
    }

    fun markCompleted(elapsedSeconds: Int, totalSelectedApps: Int) {
        _state.update { current ->
            current.copy(
                status = RotationStatus.COMPLETED,
                currentRound = 2,
                remainingSeconds = 0,
                elapsedSeconds = elapsedSeconds,
                totalSelectedApps = totalSelectedApps,
                completedAppsInRound = totalSelectedApps,
                activeAppName = "-",
                activePackageName = null,
                nextAppLabel = "Selesai (Akhir Putaran 2)",
                lastError = null,
                activeAppRamEstimate = "Menunggu buka"
            )
        }
    }

    fun markStopped(
        errorMessage: String? = null,
        totalSelectedApps: Int? = null
    ) {
        _state.update { current ->
            current.copy(
                status = RotationStatus.STOPPED,
                remainingSeconds = 0,
                totalSelectedApps = totalSelectedApps ?: current.totalSelectedApps,
                currentAppInRound = 0,
                completedAppsInRound = 0,
                activeAppName = "-",
                activePackageName = null,
                nextAppLabel = "-",
                lastError = errorMessage,
                activeAppRamEstimate = "Menunggu buka"
            )
        }
    }

    fun setError(errorMessage: String?) {
        _state.update { current ->
            current.copy(lastError = errorMessage)
        }
    }

    fun syncConfigSummary(totalSelectedApps: Int, isFloatingPermanent: Boolean) {
        _state.update { current ->
            current.copy(
                totalSelectedApps = totalSelectedApps,
                isFloatingPermanent = isFloatingPermanent,
                status = if (current.status == RotationStatus.COMPLETED || current.status == RotationStatus.STOPPED) {
                    if (totalSelectedApps == 0) RotationStatus.READY else current.status
                } else {
                    current.status
                }
            )
        }
    }

    fun setFloatingPermanent(enabled: Boolean) {
        _state.update { current ->
            current.copy(isFloatingPermanent = enabled)
        }
    }

    fun setFloatingOverlayVisible(visible: Boolean) {
        _state.update { current ->
            current.copy(isFloatingOverlayVisible = visible)
        }
    }

    fun recordRamEstimate(packageName: String, bytes: Long) {
        if (bytes <= 0L || packageName.isBlank()) return
        _ramEstimatesBytes.update { current ->
            current + (packageName to bytes)
        }
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/ui"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/ui/AdvanceLauncherViewModel.kt"
package com.advancelauncher.app.ui

import android.Manifest
import android.app.Application
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.advancelauncher.app.data.DeviceInfoRepository
import com.advancelauncher.app.data.InstalledAppsRepository
import com.advancelauncher.app.data.RotationPreferences
import com.advancelauncher.app.model.BackgroundPermissionsState
import com.advancelauncher.app.model.DeviceInfoSnapshot
import com.advancelauncher.app.model.InstalledAppInfo
import com.advancelauncher.app.model.RotationConfig
import com.advancelauncher.app.model.RotationLimits
import com.advancelauncher.app.model.RotationState
import com.advancelauncher.app.model.SelectedAppEntry
import com.advancelauncher.app.service.LauncherAccessibilityService
import com.advancelauncher.app.service.RotationForegroundService
import com.advancelauncher.app.service.RotationStateHolder
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

class AdvanceLauncherViewModel(application: Application) : AndroidViewModel(application) {

    private val appContext = application.applicationContext
    private val preferences = RotationPreferences(appContext)
    private val installedAppsRepository = InstalledAppsRepository(appContext)
    private val deviceInfoRepository = DeviceInfoRepository(appContext)

    private val _config = MutableStateFlow(RotationConfig())
    val config: StateFlow<RotationConfig> = _config.asStateFlow()

    private val _round1Input = MutableStateFlow(RotationLimits.DEFAULT_ROUND1_SEC.toString())
    val round1Input: StateFlow<String> = _round1Input.asStateFlow()

    private val _round2Input = MutableStateFlow(RotationLimits.DEFAULT_ROUND2_SEC.toString())
    val round2Input: StateFlow<String> = _round2Input.asStateFlow()

    val rotationState: StateFlow<RotationState> = RotationStateHolder.state

    private val _installedApps = MutableStateFlow<List<InstalledAppInfo>>(emptyList())
    val installedApps: StateFlow<List<InstalledAppInfo>> = _installedApps.asStateFlow()

    private val _isLoadingApps = MutableStateFlow(false)
    val isLoadingApps: StateFlow<Boolean> = _isLoadingApps.asStateFlow()

    private val _permissions = MutableStateFlow(BackgroundPermissionsState())
    val permissions: StateFlow<BackgroundPermissionsState> = _permissions.asStateFlow()

    private val _deviceInfo = MutableStateFlow(DeviceInfoSnapshot())
    val deviceInfo: StateFlow<DeviceInfoSnapshot> = _deviceInfo.asStateFlow()

    private val _selectedTheme = MutableStateFlow(AnimeThemeStorage.loadTheme(appContext))
    val selectedTheme: StateFlow<AnimeCharacterTheme> = _selectedTheme.asStateFlow()

    private var pollingJob: Job? = null

    init {
        preferences.resetFloatingPermanentIfDeviceRebooted()
        val loadedConfig = preferences.loadConfig()
        _config.value = loadedConfig
        _round1Input.value = loadedConfig.round1DurationSec.toString()
        _round2Input.value = loadedConfig.round2DurationSec.toString()

        RotationStateHolder.syncConfigSummary(
            totalSelectedApps = loadedConfig.apps.size,
            isFloatingPermanent = loadedConfig.isFloatingPermanent
        )

        refreshPermissions()
        refreshInstalledApps()

        if (loadedConfig.isFloatingPermanent && Settings.canDrawOverlays(appContext)) {
            RotationForegroundService.ensurePermanentUi(appContext)
        }
    }

    fun setUiInForeground(inForeground: Boolean) {
        if (inForeground) {
            refreshPermissions()
            if (_config.value.isFloatingPermanent && Settings.canDrawOverlays(appContext)) {
                RotationForegroundService.ensurePermanentUi(appContext)
            }
            if (pollingJob?.isActive == true) return
            pollingJob = viewModelScope.launch {
                while (isActive) {
                    val activePkg = rotationState.value.activePackageName
                    val ramMap = RotationStateHolder.ramEstimatesBytes.value
                    _deviceInfo.value = deviceInfoRepository.readSnapshot(activePkg, ramMap)
                    delay(1500L)
                }
            }
        } else {
            pollingJob?.cancel()
            pollingJob = null
        }
    }

    fun refreshInstalledApps() {
        viewModelScope.launch {
            _isLoadingApps.value = true
            _installedApps.value = installedAppsRepository.loadLaunchableApps()
            _isLoadingApps.value = false
        }
    }

    fun loadAppIcon(packageName: String): Drawable? {
        return installedAppsRepository.loadAppIcon(packageName)
    }

    fun refreshPermissions() {
        val accessibilityEnabled = isAccessibilityServiceEnabled()
        val canDrawOverlays = runCatching { Settings.canDrawOverlays(appContext) }.getOrDefault(false)
        val powerManager = appContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
        val ignoringBattery = runCatching {
            powerManager?.isIgnoringBatteryOptimizations(appContext.packageName) ?: false
        }.getOrDefault(false)
        val hasNotification = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                appContext,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }

        _permissions.value = BackgroundPermissionsState(
            isAccessibilityEnabled = accessibilityEnabled,
            canDrawOverlays = canDrawOverlays,
            isIgnoringBatteryOptimizations = ignoringBattery,
            hasNotificationPermission = hasNotification
        )
    }

    fun onRound1InputChanged(value: String) {
        if (rotationState.value.status.isActive) return
        val filtered = value.filter { it.isDigit() }.take(4)
        _round1Input.value = filtered
        val parsed = filtered.toIntOrNull()
        if (parsed != null && parsed in RotationLimits.MIN_DURATION_SEC..RotationLimits.MAX_DURATION_SEC) {
            updateConfig(_config.value.copy(round1DurationSec = parsed))
        }
    }

    fun onRound2InputChanged(value: String) {
        if (rotationState.value.status.isActive) return
        val filtered = value.filter { it.isDigit() }.take(4)
        _round2Input.value = filtered
        val parsed = filtered.toIntOrNull()
        if (parsed != null && parsed in RotationLimits.MIN_DURATION_SEC..RotationLimits.MAX_DURATION_SEC) {
            updateConfig(_config.value.copy(round2DurationSec = parsed))
        }
    }

    fun isDurationValid(raw: String): Boolean {
        val parsed = raw.toIntOrNull() ?: return false
        return parsed in RotationLimits.MIN_DURATION_SEC..RotationLimits.MAX_DURATION_SEC
    }

    fun setFloatingPermanent(enabled: Boolean) {
        if (enabled && !Settings.canDrawOverlays(appContext)) {
            RotationStateHolder.setError("Aktifkan izin Tampil di atas aplikasi lain terlebih dahulu.")
            return
        }
        val updated = _config.value.copy(isFloatingPermanent = enabled)
        updateConfig(updated)
        RotationStateHolder.setFloatingPermanent(enabled)
        if (enabled) {
            RotationForegroundService.ensurePermanentUi(appContext)
        } else {
            RotationForegroundService.refreshOverlayMode(appContext)
        }
    }

    fun addSelectedApps(entries: List<SelectedAppEntry>) {
        if (rotationState.value.status.isActive || entries.isEmpty()) return
        val existingPackages = _config.value.apps.map { it.packageName }.toHashSet()
        val additions = entries.filter { existingPackages.add(it.packageName) }
        if (additions.isEmpty()) return
        updateConfig(_config.value.copy(apps = _config.value.apps + additions))
    }

    fun replaceAppAt(index: Int, entry: SelectedAppEntry) {
        if (rotationState.value.status.isActive) return
        val list = _config.value.apps.toMutableList()
        if (index !in list.indices) return
        val duplicateIndex = list.indexOfFirst { it.packageName == entry.packageName }
        if (duplicateIndex >= 0 && duplicateIndex != index) {
            val previous = list[index]
            list[index] = entry
            list[duplicateIndex] = previous
        } else {
            list[index] = entry
        }
        updateConfig(_config.value.copy(apps = list))
    }

    fun moveAppUp(index: Int) {
        if (rotationState.value.status.isActive) return
        val list = _config.value.apps.toMutableList()
        if (index <= 0 || index >= list.size) return
        val item = list.removeAt(index)
        list.add(index - 1, item)
        updateConfig(_config.value.copy(apps = list))
    }

    fun moveAppDown(index: Int) {
        if (rotationState.value.status.isActive) return
        val list = _config.value.apps.toMutableList()
        if (index < 0 || index >= list.lastIndex) return
        val item = list.removeAt(index)
        list.add(index + 1, item)
        updateConfig(_config.value.copy(apps = list))
    }

    fun removeAppAt(index: Int) {
        if (rotationState.value.status.isActive) return
        val list = _config.value.apps.toMutableList()
        if (index !in list.indices) return
        list.removeAt(index)
        updateConfig(_config.value.copy(apps = list))
    }

    fun selectCharacterTheme(character: AnimeCharacterTheme) {
        AnimeThemeStorage.saveTheme(appContext, character.id)
        _selectedTheme.value = character
        if (rotationState.value.isFloatingOverlayVisible || _config.value.isFloatingPermanent) {
            RotationForegroundService.refreshOverlayMode(appContext)
        }
    }

    fun startRotation() {
        if (_config.value.apps.isEmpty()) {
            RotationStateHolder.setError("Pilih minimal 1 aplikasi sebelum memulai.")
            return
        }
        if (!isDurationValid(_round1Input.value)) {
            _round1Input.value = _config.value.round1DurationSec.toString()
        }
        if (!isDurationValid(_round2Input.value)) {
            _round2Input.value = _config.value.round2DurationSec.toString()
        }
        RotationForegroundService.start(appContext)
    }

    fun pauseOrResumeRotation() {
        RotationForegroundService.pauseOrResume(appContext)
    }

    fun stopRotation() {
        RotationForegroundService.stop(appContext)
    }

    fun toggleFloatingOverlay() {
        if (!Settings.canDrawOverlays(appContext)) {
            RotationStateHolder.setError("Aktifkan izin Tampil di atas aplikasi lain untuk membuka UI mengambang.")
            return
        }
        if (rotationState.value.isFloatingOverlayVisible && !_config.value.isFloatingPermanent) {
            RotationForegroundService.hideOverlay(appContext)
        } else {
            RotationForegroundService.showOverlay(appContext)
        }
    }

    private fun updateConfig(updated: RotationConfig) {
        _config.value = updated
        preferences.saveConfig(updated)
        RotationStateHolder.syncConfigSummary(
            totalSelectedApps = updated.apps.size,
            isFloatingPermanent = updated.isFloatingPermanent
        )
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        if (LauncherAccessibilityService.instance != null) return true
        return runCatching {
            val enabledServices = Settings.Secure.getString(
                appContext.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            ).orEmpty()
            val pkg = appContext.packageName
            enabledServices.contains("$pkg/${LauncherAccessibilityService::class.java.name}") ||
                enabledServices.contains("$pkg/.service.LauncherAccessibilityService")
        }.getOrDefault(false)
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/java/com/advancelauncher/app/ui"
cat <<'__MASTER_V1_EOF__' > "app/src/main/java/com/advancelauncher/app/ui/DashboardTheme.kt"
package com.advancelauncher.app.ui

import android.content.Context
import androidx.annotation.DrawableRes
import androidx.compose.material3.ColorScheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import com.advancelauncher.app.R

object DashboardColors {
    val Success = Color(0xFF22C55E)
    val Warning = Color(0xFFF59E0B)
    val Danger = Color(0xFFEF4444)
}

@Immutable
data class AnimeCharacterTheme(
    val id: String,
    val characterName: String,
    val title: String,
    val tagline: String,
    @DrawableRes val avatarResId: Int,
    val accent: Color,
    val background: Color,
    val card: Color,
    val surfaceInner: Color,
    val border: Color,
    val textPrimary: Color = Color(0xFFF1F5F9),
    val textSecondary: Color = Color(0xFF94A3B8),
    val isLight: Boolean = false
) {
    fun toColorScheme(): ColorScheme {
        return if (isLight) {
            lightColorScheme(
                primary = accent,
                onPrimary = Color.White,
                background = background,
                onBackground = textPrimary,
                surface = card,
                onSurface = textPrimary,
                surfaceVariant = surfaceInner,
                onSurfaceVariant = textSecondary,
                outline = border,
                error = DashboardColors.Danger,
                onError = Color.White
            )
        } else {
            darkColorScheme(
                primary = accent,
                onPrimary = Color.White,
                background = background,
                onBackground = textPrimary,
                surface = card,
                onSurface = textPrimary,
                surfaceVariant = surfaceInner,
                onSurfaceVariant = textSecondary,
                outline = border,
                error = DashboardColors.Danger,
                onError = Color.White
            )
        }
    }
}

object AnimeThemeCatalog {
    val characters: List<AnimeCharacterTheme> = listOf(
        AnimeCharacterTheme(
            id = "reze",
            characterName = "Reze",
            title = "Kelopak Ungu",
            tagline = "Nuansa ungu gelap dan pendar fuchsia tajam",
            avatarResId = R.drawable.ic_char_reze,
            accent = Color(0xFFA855F7),
            background = Color(0xFF0B0714),
            card = Color(0xFF130D21),
            surfaceInner = Color(0xFF1D1432),
            border = Color(0xFF322254)
        ),
        AnimeCharacterTheme(
            id = "rem",
            characterName = "Rem",
            title = "Biru Langit",
            tagline = "Kilau biru es lembut dengan aksen perak bersih",
            avatarResId = R.drawable.ic_char_rem,
            accent = Color(0xFF38BDF8),
            background = Color(0xFF060D17),
            card = Color(0xFF0B1526),
            surfaceInner = Color(0xFF12213A),
            border = Color(0xFF1E3A5F)
        ),
        AnimeCharacterTheme(
            id = "zero_two",
            characterName = "Zero Two",
            title = "Merah Sakura",
            tagline = "Aksen neon merah muda dan gelap crimson elegan",
            avatarResId = R.drawable.ic_char_zero_two,
            accent = Color(0xFFF43F5E),
            background = Color(0xFF14070D),
            card = Color(0xFF200C16),
            surfaceInner = Color(0xFF2E1321),
            border = Color(0xFF54213B)
        ),
        AnimeCharacterTheme(
            id = "kyouka_uzen",
            characterName = "Kyouka Uzen",
            title = "Putih Monokrom",
            tagline = "Kanvas putih bersih bergaya manga monokrom",
            avatarResId = R.drawable.ic_char_kyouka_uzen,
            accent = Color(0xFF1E293B),
            background = Color(0xFFF4F6FA),
            card = Color(0xFFFFFFFF),
            surfaceInner = Color(0xFFEFF3F8),
            border = Color(0xFFCBD5E1),
            textPrimary = Color(0xFF0F172A),
            textSecondary = Color(0xFF475569),
            isLight = true
        ),
        AnimeCharacterTheme(
            id = "yoruichi",
            characterName = "Yoruichi",
            title = "Kilat Emas",
            tagline = "Energi petir kuning keemasan di atas obsidian gelap",
            avatarResId = R.drawable.ic_char_yoruichi,
            accent = Color(0xFFF59E0B),
            background = Color(0xFF110C04),
            card = Color(0xFF1B1408),
            surfaceInner = Color(0xFF291F0D),
            border = Color(0xFF4C3917)
        ),
        AnimeCharacterTheme(
            id = "haimiya",
            characterName = "Haimiya",
            title = "Kaca Perak",
            tagline = "Dominasi abu gelap gotik dan biru perak dingin",
            avatarResId = R.drawable.ic_char_haimiya,
            accent = Color(0xFF3B82F6),
            background = Color(0xFF0A0C12),
            card = Color(0xFF121621),
            surfaceInner = Color(0xFF1B2130),
            border = Color(0xFF2E3952)
        )
    )

    val defaultCharacter: AnimeCharacterTheme =
        characters.firstOrNull { it.id == "haimiya" } ?: characters.first()

    fun findById(id: String?): AnimeCharacterTheme {
        return characters.firstOrNull { it.id == id } ?: defaultCharacter
    }
}

object AnimeThemeStorage {
    private const val PREFS_NAME = "anime_character_theme"
    private const val KEY_CHARACTER_ID = "character_id"

    fun loadTheme(context: Context): AnimeCharacterTheme {
        val id = runCatching {
            context.applicationContext
                .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getString(KEY_CHARACTER_ID, AnimeThemeCatalog.defaultCharacter.id)
        }.getOrNull()
        return AnimeThemeCatalog.findById(id)
    }

    fun saveTheme(context: Context, characterId: String) {
        runCatching {
            context.applicationContext
                .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_CHARACTER_ID, characterId)
                .commit()
        }
    }
}
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/drawable"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/drawable/ic_floating_logo.xml"
<?xml version="1.0" encoding="utf-8"?>
<!-- Placeholder vector drawable — ganti dengan logo asli (.webp) bila diperlukan -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="32dp"
    android:height="32dp"
    android:viewportWidth="32"
    android:viewportHeight="32">
    <path
        android:fillColor="#6366F1"
        android:pathData="M8,0L24,0A8,8 0 0,1 32,8L32,24A8,8 0 0,1 24,32L8,32A8,8 0 0,1 0,24L0,8A8,8 0 0,1 8,0z" />
    <path
        android:fillColor="#F1F5F9"
        android:pathData="M11,9l12,7l-12,7z" />
</vector>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/drawable"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/drawable/ic_launcher_artwork.xml"
<?xml version="1.0" encoding="utf-8"?>
<!-- Placeholder vector drawable bertema anime klasik — ganti dengan logo asli (.webp) bila diperlukan -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="96dp"
    android:height="96dp"
    android:viewportWidth="96"
    android:viewportHeight="96">
    <path
        android:fillColor="#0F1522"
        android:pathData="M16,0L80,0A16,16 0 0,1 96,16L96,80A16,16 0 0,1 80,96L16,96A16,16 0 0,1 0,80L0,16A16,16 0 0,1 16,0z" />
    <path
        android:fillColor="#6366F1"
        android:pathData="M48,14L55.5,36.5L78,44L55.5,51.5L48,74L40.5,51.5L18,44L40.5,36.5Z" />
    <path
        android:fillColor="#F1F5F9"
        android:pathData="M48,26L52,40L66,44L52,48L48,62L44,48L30,44L44,40Z" />
</vector>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/drawable"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/drawable/ic_launcher_foreground.xml"
<?xml version="1.0" encoding="utf-8"?>
<!-- Placeholder vector drawable — ganti dengan logo asli (.webp) bila diperlukan -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#6366F1"
        android:pathData="M54,26C38.54,26 26,38.54 26,54c0,15.46 12.54,28 28,28c15.46,0 28,-12.54 28,-28C82,38.54 69.46,26 54,26zM54,74c-11.05,0 -20,-8.95 -20,-20c0,-11.05 8.95,-20 20,-20s20,8.95 20,20C74,65.05 65.05,74 54,74z" />
    <path
        android:fillColor="#F1F5F9"
        android:pathData="M46,42l20,12l-20,12z" />
</vector>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/drawable"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/drawable/ic_notification.xml"
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,4V1L8,5l4,4V6c3.31,0 6,2.69 6,6c0,1.01 -0.25,1.97 -0.7,2.8l1.46,1.46C19.54,15.03 20,13.57 20,12c0,-4.42 -3.58,-8 -8,-8zM12,18c-3.31,0 -6,-2.69 -6,-6c0,-1.01 0.25,-1.97 0.7,-2.8L5.24,7.74C4.46,8.97 4,10.43 4,12c0,4.42 3.58,8 8,8v3l4,-4l-4,-4v3z" />
</vector>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/drawable"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/drawable/ic_support_nemosky.xml"
<?xml version="1.0" encoding="utf-8"?>
<!-- Placeholder vector drawable — ganti dengan logo asli (.webp) bila diperlukan -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="64dp"
    android:height="64dp"
    android:viewportWidth="64"
    android:viewportHeight="64">
    <path
        android:fillColor="#161E2E"
        android:pathData="M16,0L48,0A16,16 0 0,1 64,16L64,48A16,16 0 0,1 48,64L16,64A16,16 0 0,1 0,48L0,16A16,16 0 0,1 16,0z" />
    <path
        android:fillColor="#6366F1"
        android:pathData="M32,16c-8.84,0 -16,7.16 -16,16s7.16,16 16,16s16,-7.16 16,-16S40.84,16 32,16zM38.5,35.2l-9.2,5.3c-1.4,0.8 -3.1,-0.2 -3.1,-1.8V28.1c0,-1.6 1.7,-2.6 3.1,-1.8l9.2,5.3C39.9,32.4 39.9,34.4 38.5,35.2z" />
</vector>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/mipmap-anydpi-v26"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml"
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launcher_icon_bg" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/mipmap-anydpi-v26"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml"
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launcher_icon_bg" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/values"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/values/colors.xml"
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="dashboard_bg">#0A0C12</color>
    <color name="dashboard_card">#121621</color>
    <color name="dashboard_accent">#3B82F6</color>
    <color name="launcher_icon_bg">#121621</color>
</resources>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/values"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/values/strings.xml"
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Master v1</string>
    <string name="accessibility_service_label">Master v1 Helper</string>
    <string name="accessibility_service_description">Membantu membuka aplikasi terpilih dari latar belakang. Layanan ini tidak membaca isi layar.</string>
</resources>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/values"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/values/themes.xml"
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.JoestarLauncher" parent="android:Theme.Material.NoActionBar">
        <item name="android:windowBackground">@color/dashboard_bg</item>
        <item name="android:statusBarColor">@color/dashboard_bg</item>
        <item name="android:navigationBarColor">@color/dashboard_bg</item>
    </style>
</resources>
__MASTER_V1_EOF__

mkdir -p "app/src/main/res/xml"
cat <<'__MASTER_V1_EOF__' > "app/src/main/res/xml/accessibility_service_config.xml"
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault"
    android:canRetrieveWindowContent="false"
    android:description="@string/accessibility_service_description"
    android:notificationTimeout="100" />
__MASTER_V1_EOF__

cat <<'__MASTER_V1_EOF__' > "build.gradle.kts"
plugins {
    id("com.android.application") version "8.3.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
__MASTER_V1_EOF__

cat <<'__MASTER_V1_EOF__' > "gradle.properties"
org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=1g -Dfile.encoding=UTF-8
kotlin.daemon.jvmargs=-Xmx3g
org.gradle.workers.max=2
android.useAndroidX=true
android.nonTransitiveRClass=true
org.gradle.caching=true
org.gradle.parallel=true
android.enableR8.fullMode=true
android.defaults.buildfeatures.buildconfig=false
android.defaults.buildfeatures.aidl=false
android.defaults.buildfeatures.renderscript=false
android.defaults.buildfeatures.shaders=false
__MASTER_V1_EOF__

mkdir -p "gradle/wrapper"
cat <<'__MASTER_V1_EOF__' > "gradle/wrapper/gradle-wrapper.properties"
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.5-bin.zip
networkTimeout=10000
validateDistributionUrl=true
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
__MASTER_V1_EOF__

cat <<'__MASTER_V1_EOF__' > "README.md"
# Master v1 — Auto App Switcher Android (Tanpa Root)

**Master v1** adalah aplikasi Android *Auto App Switcher* tanpa root yang memutar (membuka secara bergantian) daftar aplikasi terinstal pilihan pengguna selama **tepat 2 putaran penuh**: **Putaran 1 → Putaran 2 → Selesai**.

## Fitur Utama

- **Rotasi Otomatis 2 Putaran Penuh**: Berjalan dari Putaran 1 ke Putaran 2 lalu berhenti otomatis di status **Selesai** (tidak pernah ada Putaran 3 dan tidak mengulang ke Putaran 1).
- **Durasi Terpisah per Putaran**: Putaran 1 default `18` detik dan Putaran 2 default `15` detik per aplikasi.
- **Tanpa Root & Hapus Data Manual Aman**: Aplikasi tidak memakai root, Shizuku, ADB, maupun penghapusan data diam-diam; tersedia fitur **Hapus Data Manual** untuk memilih satu aplikasi atau antrean beberapa aplikasi sekaligus dan membukakan layar resmi *Info Aplikasi* Android.
- **UI Mengambang Native (`WindowManager`)**: Panel mengambang 284dp yang dapat digeser, dilipat/ciutkan, menyimpan posisi, dan mendukung mode **UI Mengambang Permanen** (otomatis mati setelah perangkat restart).
- **Dukungan Background Android 10+**: Menggunakan `LauncherAccessibilityService` (`canRetrieveWindowContent="false"`) sebagai pembantu pembukaan aplikasi dari latar belakang tanpa membaca isi layar.
- **Notifikasi Persisten**: Menampilkan Putaran, status, sisa detik, total durasi, aplikasi aktif, berikutnya, progres putaran, serta tombol kontrol langsung (`PAUSE`/`RESUME`, `STOP`, `START`, `TUTUP`).
- **Tema Karakter Anime (6 Pilihan)**: Tema dashboard cyberpunk modern dengan pilihan karakter **Reze**, **Rem**, **Zero Two**, **Kyouka Uzen**, **Yoruichi**, dan **Haimiya** lengkap dengan ikon karakter tersimpan permanen.
- **Info Perangkat Real-time**: Menampilkan nama perangkat, storage terpakai/total, suhu baterai, kecepatan jaringan, dan estimasi RAM aplikasi aktif saat UI berada di foreground.

## Cara Upload ke GitHub & Build APK Otomatis

1. Buat repositori baru di GitHub (misalnya `master-v1-android`).
2. Unggah seluruh isi proyek ini ke branch utama (`main`):
   ```bash
   git init
   git add .
   git commit -m "Initial commit Master v1"
   git branch -M main
   git remote add origin https://github.com/<username>/master-v1-android.git
   git push -u origin main
   ```
3. Buka tab **Actions** pada repositori GitHub Anda.
4. Workflow **Build Master v1 APK** akan berjalan otomatis setiap kali ada `push` (atau dapat dijalankan manual melalui tombol **Run workflow**).
5. Setelah workflow selesai berstatus hijau (*Success*), buka hasil run tersebut dan gulir ke bagian **Artifacts**.
6. Unduh artifact **`Master-v1-apk`** (berisi file `Master-v1.apk` yang sudah ditandatangani *debug signing* agar bisa langsung dipasang di perangkat Android) atau **`Master-v1-build-zip`**.

## Catatan Aset Logo

File vektor di `app/src/main/res/drawable/ic_launcher_foreground.xml`, `ic_launcher_artwork.xml`, `ic_floating_logo.xml`, dan `ic_support_nemosky.xml` adalah placeholder vektor sederhana; ganti dengan logo `.webp` asli di `drawable-nodpi` bila diperlukan.
__MASTER_V1_EOF__

cat <<'__MASTER_V1_EOF__' > "settings.gradle.kts"
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "Master-v1"
include(":app")
__MASTER_V1_EOF__

echo "Selesai! Semua file proyek Master v1 berhasil dibuat."