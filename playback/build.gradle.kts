plugins {
  id("com.android.library")
  id("com.google.devtools.ksp")
  id("com.google.dagger.hilt.android")
  alias(libs.plugins.kotlin.serialization)
}

android {
  namespace = "com.music.echo.playback"
  compileSdk = 37
  defaultConfig {
    minSdk = 26
    consumerProguardFiles("consumer-rules.pro")
  }
  compileOptions {
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
  }
  flavorDimensions += "variant"
  productFlavors {
    create("gms") { dimension = "variant" }
    create("foss") { dimension = "variant" }
    create("lite") { dimension = "variant" }
  }
  sourceSets {
    // Neural models are present only in full FOSS/GMS APKs. Lite receives no model assets.
    getByName("main").assets.setSrcDirs(emptyList<String>())
    getByName("foss").assets.srcDir("src/main/assets")
    getByName("gms").assets.srcDir("src/main/assets")
    getByName("lite").assets.setSrcDirs(emptyList<String>())
    // ONNX-backed implementations are compiled only into full FOSS/GMS variants.
    getByName("foss").java.srcDir("src/full/kotlin")
    getByName("gms").java.srcDir("src/full/kotlin")
  }
  testOptions {
    unitTests.isReturnDefaultValues = true
  }
}

kotlin { jvmToolchain(21) }

dependencies {
  implementation(project(":core"))
  api(project(":audio-dsp"))
  api(project(":dsp-core"))
  api(project(":usbaudio"))
  "gmsImplementation"(libs.cast.framework)
  api(libs.media3)
  api(libs.media3.session)
  api(libs.media3.hls)

  implementation(libs.hilt)
  ksp(libs.hilt.compiler)

  testImplementation(libs.junit)
  testImplementation(libs.kotlinx.coroutines.test)
  // Full FOSS/GMS variants alone compile and package ONNX-backed neural analysis.
  "fossImplementation"("com.microsoft.onnxruntime:onnxruntime-android:1.28.0")
  "gmsImplementation"("com.microsoft.onnxruntime:onnxruntime-android:1.28.0")
  // On the PC (unit tests, the mix bench) the desktop build of the same API.
  testImplementation("com.microsoft.onnxruntime:onnxruntime:1.28.0")
}

// The Android build has no PC native library: tests use the desktop one instead.
configurations.matching { it.name.endsWith("UnitTestRuntimeClasspath") }.configureEach {
  exclude(group = "com.microsoft.onnxruntime", module = "onnxruntime-android")
}

// PC test bench for the mix engine (MixBench): -Pmix.a=<song> -Pmix.b=<song> [-Pmix.out=<wav>]
// renders the transition between two audio files to a WAV, without building the app.
tasks.withType<Test>().configureEach {
  val bench = listOf("mix.a", "mix.b", "mix.out", "mix.shift", "mix.scan", "mix.tracker", "mix.max", "mix.structure", "mix.timing", "mix.style", "mix.stems", "mix.flavour", "mix.length", "mix.dir", "mix.pairs", "mix.wav", "mix.chain", "mix.force", "mix.pair", "mix.classify", "mix.sweep", "mix.ramp", "mix.style").mapNotNull { key ->
    providers.gradleProperty(key).orNull?.let { key to it }
  }
  bench.forEach { (key, value) -> systemProperty(key, value) }
  // Long techno tracks decoded whole (twice: 48 and 44.1 kHz) for the bench.
  maxHeapSize = "4g"
  if (bench.isNotEmpty()) outputs.upToDateWhen { false }
}
